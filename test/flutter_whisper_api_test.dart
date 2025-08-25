import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_whisper_api/flutter_whisper_api.dart';
import 'dart:io';

void main() {
  group('WhisperClient Tests', () {
    test('should create client with API key', () {
      const apiKey = 'test-api-key';
      final client = WhisperClient(apiKey: apiKey);

      expect(client.apiKey, equals(apiKey));
      expect(client.baseUrl, equals('https://api.openai.com/v1'));
    });

    test('should throw error for empty API key', () {
      expect(() => WhisperClient(apiKey: ''), throwsArgumentError);
    });
  });

  group('WhisperRequest Tests', () {
    test('should create valid request', () {
      final tempFile = File('test_audio.m4a');
      final request = WhisperRequest(audioFile: tempFile);

      expect(request.audioFile, equals(tempFile));
      expect(request.model, equals('whisper-1'));
      expect(request.responseFormat, equals(WhisperResponseFormat.json));
    });

    test('should validate temperature range', () {
      final tempFile = File('test_audio.m4a');

      expect(() {
        final request = WhisperRequest(audioFile: tempFile, temperature: 1.5);
        request.validate();
      }, throwsArgumentError);
    });
  });

  group('WhisperResponse Tests', () {
    test('should create response from JSON', () {
      final json = {'text': 'Hello world', 'language': 'en', 'duration': 2.5};

      final response = WhisperResponse.fromJson(json);

      expect(response.text, equals('Hello world'));
      expect(response.language, equals('en'));
      expect(response.duration, equals(2.5));
    });

    test('should convert response to JSON', () {
      const response = WhisperResponse(
        text: 'Test text',
        language: 'en',
        duration: 1.0,
      );

      final json = response.toJson();

      expect(json['text'], equals('Test text'));
      expect(json['language'], equals('en'));
      expect(json['duration'], equals(1.0));
    });
  });

  group('WhisperException Tests', () {
    test('should create exception with message', () {
      const exception = WhisperException('Test error');

      expect(exception.message, equals('Test error'));
      expect(exception.toString(), contains('Test error'));
    });

    test('should create specific exception types', () {
      const authException = WhisperAuthenticationException('Auth failed');
      const networkException = WhisperNetworkException('Network error');
      const audioException = WhisperAudioException('Audio error');

      expect(authException, isA<WhisperAuthenticationException>());
      expect(networkException, isA<WhisperNetworkException>());
      expect(audioException, isA<WhisperAudioException>());
    });
  });

  group('WhisperRecorder Tests', () {
    late WhisperRecorder recorder;

    setUp(() {
      recorder = WhisperRecorder();
    });

    tearDown(() async {
      await recorder.dispose();
    });

    test('should initialize with correct defaults', () {
      expect(recorder.isRecording, isFalse);
      expect(recorder.currentRecordingPath, isNull);
    });

    test('should have audio quality presets', () {
      expect(WhisperAudioQuality.low.bitRate, equals(64000));
      expect(WhisperAudioQuality.medium.bitRate, equals(128000));
      expect(WhisperAudioQuality.high.bitRate, equals(256000));
    });
  });
}
