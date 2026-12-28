// Sofey native inference bridge.
//
// One shared library that statically links llama.cpp + ggml and exposes a very
// small C ABI to Dart (see lib/services/llm/llama_ffi.dart). Keeping the ABI
// tiny means a llama.cpp upgrade only ever touches this file.
//
// Built against a pinned llama.cpp tag (see .github/workflows/main.yml). The
// batch helpers used here (llama_batch_get_one / llama_decode) are marked
// deprecated in favour of llama_batch_ext in that tag, but they are still
// present and are the stable, documented path. Compile with
// -Wno-deprecated-declarations.

#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "llama.h"

#ifdef __ANDROID__
#include <android/log.h>
#define SOFEY_LOG(...) __android_log_print(ANDROID_LOG_INFO, "SofeyLlama", __VA_ARGS__)
#else
#define SOFEY_LOG(...) fprintf(stderr, "[SofeyLlama] " __VA_ARGS__)
#endif

#define SOFEY_ABI_VERSION 1
#define SOFEY_UTF8_HOLD 8

typedef void (*sofey_token_cb)(const char * piece, int32_t len, void * user_data);

typedef struct sofey_handle {
    struct llama_model *model;
    struct llama_context *ctx;
    const struct llama_vocab *vocab;
    int32_t n_ctx;
    int32_t n_batch;
    int32_t n_vocab;
    atomic_int cancelled;
} sofey_handle;

// llama.cpp is chatty on stderr (graph dumps, buffer sizes). On a phone that
// is pure logcat noise, so keep warnings and errors only.
static void sofey_log_cb(enum ggml_log_level level, const char *text, void *user_data) {
    (void) user_data;
    if (level == GGML_LOG_LEVEL_ERROR || level == GGML_LOG_LEVEL_WARN) {
        SOFEY_LOG("%s", text);
    }
}

static void set_error(char *err, int32_t cap, const char *msg) {
    if (err == NULL || cap <= 0) {
        return;
    }
    snprintf(err, (size_t) cap, "%s", msg == NULL ? "" : msg);
}

int32_t sofey_llm_abi_version(void) { return SOFEY_ABI_VERSION; }

// Returns the length of the UTF-8 sequence starting at c, or 0 when the byte
// cannot start a sequence (a continuation byte or an invalid lead).
static int utf8_seq_len(unsigned char c) {
    if (c < 0x80) return 1;
    if ((c & 0xE0) == 0xC0) return 2;
    if ((c & 0xF0) == 0xE0) return 3;
    if ((c & 0xF8) == 0xF0) return 4;
    return 0;
}

// Token pieces can split a multi-byte character, which matters for Arabic.
// Hold back an incomplete tail and only hand complete sequences to the caller.
typedef struct utf8_emitter {
    char pending[SOFEY_UTF8_HOLD];
    int32_t pending_len;
    sofey_token_cb cb;
    void *user;
} utf8_emitter;

static void emit_raw(utf8_emitter *em, const char *bytes, int32_t len) {
    if (len > 0 && em->cb != NULL) {
        em->cb(bytes, len, em->user);
    }
}

static void emit_bytes(utf8_emitter *em, const char *bytes, int32_t len) {
    if (len <= 0) return;

    if (em->pending_len > 0) {
        // Finish whatever was held back first.
        int32_t need = SOFEY_UTF8_HOLD - em->pending_len;
        if (need > len) need = len;
        memcpy(em->pending + em->pending_len, bytes, (size_t) need);
        em->pending_len += need;
        bytes += need;
        len -= need;

        int32_t i = 0;
        while (i < em->pending_len) {
            int n = utf8_seq_len((unsigned char) em->pending[i]);
            if (n == 0) { i += 1; continue; }
            if (i + n > em->pending_len) break;
            i += n;
        }
        if (i > 0) {
            emit_raw(em, em->pending, i);
            memmove(em->pending, em->pending + i, (size_t) (em->pending_len - i));
            em->pending_len -= i;
        }
        if (len <= 0) return;
        if (em->pending_len > 0) {
            // Still incomplete after a whole piece: flush as-is rather than stall.
            emit_raw(em, em->pending, em->pending_len);
            em->pending_len = 0;
        }
    }

    // Emit the complete prefix of the rest, hold back an incomplete tail.
    int32_t i = 0;
    while (i < len) {
        int n = utf8_seq_len((unsigned char) bytes[i]);
        if (n == 0) { i += 1; continue; }
        if (i + n > len) break;
        i += n;
    }
    if (i > 0) emit_raw(em, bytes, i);
    if (i < len) {
        int32_t tail = len - i;
        if (tail > SOFEY_UTF8_HOLD) tail = SOFEY_UTF8_HOLD;
        memcpy(em->pending, bytes + i, (size_t) tail);
        em->pending_len = tail;
    }
}

static void emit_flush(utf8_emitter *em) {
    if (em->pending_len > 0) {
        emit_raw(em, em->pending, em->pending_len);
        em->pending_len = 0;
    }
}

void *sofey_llm_load(const char *path, int32_t n_ctx, int32_t n_threads, char *err, int32_t err_cap) {
    if (path == NULL) {
        set_error(err, err_cap, "model path is null");
        return NULL;
    }
    FILE *probe = fopen(path, "rb");
    if (probe == NULL) {
        set_error(err, err_cap, "model file not found or unreadable");
        return NULL;
    }
    fclose(probe);

    llama_log_set(sofey_log_cb, NULL);
    llama_backend_init();

    struct llama_model_params mparams = llama_model_default_params();
    mparams.n_gpu_layers = 0;      // CPU only: this is the offline mobile path
    mparams.use_extra_bufts = true;

    SOFEY_LOG("loading model %s (ctx=%d threads=%d)", path, n_ctx, n_threads);
    struct llama_model *model = llama_model_load_from_file(path, mparams);
    if (model == NULL) {
        set_error(err, err_cap, "llama_model_load_from_file failed (corrupt or unsupported GGUF)");
        return NULL;
    }

    struct llama_context_params cparams = llama_context_default_params();
    cparams.n_ctx = (uint32_t) (n_ctx > 0 ? n_ctx : 2048);
    cparams.n_batch = 512;
    cparams.n_ubatch = 512;
    cparams.n_threads = n_threads > 0 ? n_threads : 4;
    cparams.n_threads_batch = cparams.n_threads;
    cparams.no_perf = true;

    struct llama_context *ctx = llama_init_from_model(model, cparams);
    if (ctx == NULL) {
        llama_model_free(model);
        set_error(err, err_cap, "llama_init_from_model failed (out of memory for this context size)");
        return NULL;
    }

    sofey_handle *h = (sofey_handle *) calloc(1, sizeof(sofey_handle));
    if (h == NULL) {
        llama_free(ctx);
        llama_model_free(model);
        set_error(err, err_cap, "out of memory allocating engine handle");
        return NULL;
    }
    h->model = model;
    h->ctx = ctx;
    h->vocab = llama_model_get_vocab(model);
    h->n_ctx = (int32_t) llama_n_ctx(ctx);
    h->n_batch = (int32_t) cparams.n_batch;
    h->n_vocab = llama_vocab_n_tokens(h->vocab);
    atomic_init(&h->cancelled, 0);

    SOFEY_LOG("model ready: n_ctx=%d n_vocab=%d", h->n_ctx, h->n_vocab);
    return h;
}

void sofey_llm_free(void *handle) {
    sofey_handle *h = (sofey_handle *) handle;
    if (h == NULL) return;
    if (h->ctx != NULL) llama_free(h->ctx);
    if (h->model != NULL) llama_model_free(h->model);
    free(h);
}

int32_t sofey_llm_n_ctx(void *handle) {
    sofey_handle *h = (sofey_handle *) handle;
    return h == NULL ? 0 : h->n_ctx;
}

int32_t sofey_llm_n_vocab(void *handle) {
    sofey_handle *h = (sofey_handle *) handle;
    return h == NULL ? 0 : h->n_vocab;
}

void sofey_llm_cancel(void *handle) {
    sofey_handle *h = (sofey_handle *) handle;
    if (h == NULL) return;
    atomic_store(&h->cancelled, 1);
}

int32_t sofey_llm_generate(void *handle, const char *prompt, int32_t max_tokens,
                           float temp, int32_t top_k, float top_p, float repeat_penalty,
                           sofey_token_cb cb, void *user, char *err, int32_t err_cap) {
    sofey_handle *h = (sofey_handle *) handle;
    if (h == NULL) {
        set_error(err, err_cap, "engine is not loaded");
        return -1;
    }
    if (prompt == NULL) {
        set_error(err, err_cap, "prompt is null");
        return -1;
    }
    if (max_tokens <= 0) max_tokens = 128;

    atomic_store(&h->cancelled, 0);

    const int32_t prompt_len = (int32_t) strlen(prompt);
    int32_t n_tokens = -llama_tokenize(h->vocab, prompt, prompt_len, NULL, 0, true, true);
    if (n_tokens <= 0) {
        set_error(err, err_cap, "tokenizer returned no tokens");
        return -1;
    }

    llama_token *tokens = (llama_token *) malloc(sizeof(llama_token) * (size_t) n_tokens);
    if (tokens == NULL) {
        set_error(err, err_cap, "out of memory allocating prompt tokens");
        return -1;
    }
    int32_t got = llama_tokenize(h->vocab, prompt, prompt_len, tokens, n_tokens, true, true);
    if (got < 0) {
        free(tokens);
        set_error(err, err_cap, "tokenization failed");
        return -1;
    }
    n_tokens = got;

    if (n_tokens + max_tokens > h->n_ctx) {
        char msg[160];
        snprintf(msg, sizeof(msg),
                 "prompt is %d tokens, which does not fit the %d-token context",
                 n_tokens, h->n_ctx);
        free(tokens);
        set_error(err, err_cap, msg);
        return -1;
    }

    llama_memory_clear(llama_get_memory(h->ctx), true);

    // Prompt pass, chunked to the batch size.
    int32_t processed = 0;
    while (processed < n_tokens) {
        if (atomic_load(&h->cancelled)) {
            free(tokens);
            return 0;
        }
        int32_t chunk = n_tokens - processed;
        if (chunk > h->n_batch) chunk = h->n_batch;
        struct llama_batch batch = llama_batch_get_one(tokens + processed, chunk);
        int32_t rc = llama_decode(h->ctx, batch);
        if (rc != 0) {
            char msg[160];
            snprintf(msg, sizeof(msg), "prompt decode failed (code %d)", rc);
            free(tokens);
            set_error(err, err_cap, msg);
            return -1;
        }
        processed += chunk;
    }
    free(tokens);

    struct llama_sampler *sampler = llama_sampler_chain_init(llama_sampler_chain_default_params());
    llama_sampler_chain_add(sampler,
        llama_sampler_init_penalties(h->n_vocab, 64, repeat_penalty > 0.f ? repeat_penalty : 1.0f, 0.0f, 0.0f));
    llama_sampler_chain_add(sampler, llama_sampler_init_top_k(top_k > 0 ? top_k : 40));
    llama_sampler_chain_add(sampler, llama_sampler_init_top_p(top_p > 0.f ? top_p : 0.9f, 1));
    llama_sampler_chain_add(sampler, llama_sampler_init_temp(temp > 0.f ? temp : 0.7f));
    llama_sampler_chain_add(sampler, llama_sampler_init_dist(LLAMA_DEFAULT_SEED));

    utf8_emitter em;
    memset(&em, 0, sizeof(em));
    em.cb = cb;
    em.user = user;

    int32_t produced = 0;
    char piece[512];
    while (produced < max_tokens) {
        if (atomic_load(&h->cancelled)) break;

        llama_token id = llama_sampler_sample(sampler, h->ctx, -1);
        if (llama_vocab_is_eog(h->vocab, id)) break;
        llama_sampler_accept(sampler, id);

        int32_t plen = llama_token_to_piece(h->vocab, id, piece, (int32_t) sizeof(piece), 0, false);
        if (plen < 0) {
            char msg[160];
            snprintf(msg, sizeof(msg), "token_to_piece failed (code %d)", plen);
            llama_sampler_free(sampler);
            set_error(err, err_cap, msg);
            return -1;
        }
        emit_bytes(&em, piece, plen);
        produced += 1;

        struct llama_batch batch = llama_batch_get_one(&id, 1);
        int32_t rc = llama_decode(h->ctx, batch);
        if (rc != 0) break;  // out of context or aborted: return what we have
    }
    emit_flush(&em);
    llama_sampler_free(sampler);

    SOFEY_LOG("generated %d tokens", produced);
    return produced;
}
