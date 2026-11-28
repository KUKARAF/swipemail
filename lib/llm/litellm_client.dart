import 'package:dio/dio.dart';

import '../core/secure_storage/secrets_store.dart';

/// Thrown when the LiteLLM gateway returns a non-200 response or an
/// unexpected payload shape.
class LiteLlmException implements Exception {
  final String message;

  LiteLlmException(this.message);

  @override
  String toString() => 'LiteLlmException: $message';
}

/// Dio-based client for the OpenAI-compatible chat completions endpoint
/// exposed by the LiteLLM gateway at https://litellm.osmosis.page.
class LiteLlmClient {
  static const String baseUrl = 'https://litellm.osmosis.page/v1';
  static const String chatCompletionsPath = '/chat/completions';
  static const String decisionsPath = '/systemone';

  final Dio _dio;
  final SecretsStore _secretsStore;

  LiteLlmClient({Dio? dio, SecretsStore? secretsStore})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: baseUrl)),
        _secretsStore = secretsStore ?? SecretsStore();

  /// Sends a chat completion request and returns the assistant's text
  /// content from the first choice.
  Future<String> chatCompletion({
    required String model,
    required List<Map<String, String>> messages,
    double temperature = 0.3,
  }) async {
    final response = await chatCompletionRaw(
      model: model,
      messages: messages,
      temperature: temperature,
    );

    final choices = response['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw LiteLlmException('LiteLLM response had no choices: $response');
    }

    final message = choices.first['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    if (content == null) {
      throw LiteLlmException('LiteLLM response had no message content: $response');
    }

    return content;
  }

  /// Sends a chat completion request with optional OpenAI-style `tools`
  /// passthrough and returns the raw parsed JSON response body, so callers
  /// (e.g. the agentic reply drafting flow) can inspect `tool_calls`.
  Future<Map<String, dynamic>> chatCompletionRaw({
    required String model,
    required List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
    double temperature = 0.3,
  }) async {
    final apiKey = await _secretsStore.readLiteLlmApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw LiteLlmException('No LiteLLM API key configured');
    }

    final body = <String, dynamic>{
      'model': model,
      'messages': messages,
      'temperature': temperature,
      if (tools != null && tools.isNotEmpty) 'tools': tools,
    };

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        chatCompletionsPath,
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode != 200) {
        throw LiteLlmException(
          'LiteLLM request failed with status ${response.statusCode}: ${response.data}',
        );
      }

      final data = response.data;
      if (data == null) {
        throw LiteLlmException('LiteLLM response body was empty');
      }

      return data;
    } on DioException catch (e) {
      throw LiteLlmException('LiteLLM request failed: ${e.message}');
    }
  }

  /// Sends a request to the Decisions API (`POST /v1/systemone`), used by
  /// calibrated classifier models such as `mammoth-1` that are not reachable
  /// via the chat completions endpoint. Returns the raw parsed JSON response
  /// body (e.g. `response['answers']['<questionName>']['choice']`).
  Future<Map<String, dynamic>> decisionRequest({
    required String model,
    required Map<String, dynamic> state,
    required Map<String, dynamic> questions,
  }) async {
    final apiKey = await _secretsStore.readLiteLlmApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw LiteLlmException('No LiteLLM API key configured');
    }

    final body = <String, dynamic>{
      'model': model,
      'state': state,
      'questions': questions,
    };

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        decisionsPath,
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode != 200) {
        throw LiteLlmException(
          'LiteLLM request failed with status ${response.statusCode}: ${response.data}',
        );
      }

      final data = response.data;
      if (data == null) {
        throw LiteLlmException('LiteLLM response body was empty');
      }

      return data;
    } on DioException catch (e) {
      throw LiteLlmException('LiteLLM request failed: ${e.message}');
    }
  }
}
