import 'package:sofey/services/llm/llama_ffi.dart';
import 'package:sofey/services/llm/llm_service.dart';

/// Must stay top-level: this function is sent to the inference isolate.
/// A closure cannot cross isolates and would make `Isolate.spawn` throw.
LlamaBinding createSofeyLlamaBinding() => SofeyLlamaBinding();

LlmService createSofeyLlmService() => LlmService(createSofeyLlamaBinding);
