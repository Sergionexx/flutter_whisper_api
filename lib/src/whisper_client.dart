import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models/whisper_request.dart';
import 'models/whisper_response.dart';
import 'exceptions/whisper_exception.dart';

/// Client for interacting with OpenAI's Whisper API
class WhisperClient {
  /// The OpenAI API key
  final String apiKey;

  /// The base URL for the OpenAI API
  final String baseUrl;

  /// HTTP client for making requests
  final http.Client _httpClient;

  /// Creates a new WhisperClient instance
  WhisperClient({
    required this.apiKey,
    this.baseUrl = 'https://api.openai.com/v1',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client() {
    if (apiKey.isEmpty) {
      throw ArgumentError('API key cannot be empty');
    }
  }

  /// Transcribes audio using the Whisper API
  ///
  /// Takes a [WhisperRequest] and returns a [WhisperResponse] with the transcribed text.
  ///
  /// Example:
  /// ```dart
  /// final client = WhisperClient(apiKey: 'your-api-key');
  /// final request = WhisperRequest(audioFile: File('audio.mp3'));
  /// final response = await client.transcribe(request);
  /// print(response.text);
  /// ```
  Future<WhisperResponse> transcribe(WhisperRequest request) async {
    try {
      // Validate the request
      request.validate();

      // Prepare the multipart request
      final uri = Uri.parse('$baseUrl/audio/transcriptions');
      final multipartRequest = http.MultipartRequest('POST', uri);

      // Add headers
      multipartRequest.headers.addAll({
        'Authorization': 'Bearer $apiKey',
        'User-Agent': 'flutter-whisper-api/1.0.0',
      });

      // Add form fields
      final formData = request.toFormData();
      formData.forEach((key, value) {
        multipartRequest.fields[key] = value.toString();
      });

      // Add the audio file
      final audioFile = await http.MultipartFile.fromPath(
        'file',
        request.audioFile.path,
      );
      multipartRequest.files.add(audioFile);

      // Send the request
      final streamedResponse = await _httpClient.send(multipartRequest);
      final response = await http.Response.fromStream(streamedResponse);

      // Handle the response
      return _handleResponse(response);
    } on WhisperException {
      rethrow;
    } catch (e) {
      throw WhisperException('Failed to transcribe audio: $e', cause: e);
    }
  }

  /// Handles the HTTP response and converts it to a WhisperResponse
  WhisperResponse _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body;

    if (statusCode == 200) {
      try {
        final json = jsonDecode(body) as Map<String, dynamic>;
        return WhisperResponse.fromJson(json);
      } catch (e) {
        throw WhisperException(
          'Failed to parse response: $e',
          details: {'response_body': body},
          cause: e,
        );
      }
    }

    // Handle error responses
    Map<String, dynamic>? errorDetails;
    try {
      errorDetails = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      // If we can't parse the error body, just use the raw body
      errorDetails = {'raw_response': body};
    }

    switch (statusCode) {
      case 401:
        throw WhisperAuthenticationException(
          'Invalid API key or authentication failed',
          details: errorDetails,
        );
      case 429:
        throw WhisperRateLimitException(
          'Rate limit exceeded',
          details: errorDetails,
        );
      case 400:
        throw WhisperAudioException(
          'Invalid audio file or request parameters',
          details: errorDetails,
        );
      case 413:
        throw WhisperAudioException(
          'Audio file too large (maximum 25MB)',
          details: errorDetails,
        );
      case >= 500:
        throw WhisperNetworkException(
          'Server error occurred',
          details: errorDetails,
        );
      default:
        throw WhisperException(
          'Unexpected error (HTTP $statusCode)',
          details: errorDetails,
        );
    }
  }

  /// Disposes of the HTTP client
  void dispose() {
    _httpClient.close();
  }
}

/// Simple factory for creating WhisperClient instances
class WhisperClientFactory {
  /// Creates a WhisperClient with the provided API key
  static WhisperClient create(String apiKey) {
    return WhisperClient(apiKey: apiKey);
  }
}
