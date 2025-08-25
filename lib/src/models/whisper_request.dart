import 'dart:io';

/// Request configuration for OpenAI Whisper API
class WhisperRequest {
  /// The audio file to transcribe
  final File audioFile;

  /// The model to use for transcription (default: whisper-1)
  final String model;

  /// An optional text to guide the model's style or continue a previous audio segment
  final String? prompt;

  /// The format of the transcript output (json, text, srt, verbose_json, or vtt)
  final WhisperResponseFormat responseFormat;

  /// The sampling temperature, between 0 and 1
  final double? temperature;

  /// The language of the input audio (ISO-639-1 format)
  final String? language;

  const WhisperRequest({
    required this.audioFile,
    this.model = 'whisper-1',
    this.prompt,
    this.responseFormat = WhisperResponseFormat.json,
    this.temperature,
    this.language,
  });

  /// Validates the request parameters
  void validate() {
    if (!audioFile.existsSync()) {
      throw ArgumentError('Audio file does not exist: ${audioFile.path}');
    }

    if (temperature != null && (temperature! < 0 || temperature! > 1)) {
      throw ArgumentError('Temperature must be between 0 and 1');
    }

    // Check file size (OpenAI limit is 25MB)
    final fileSizeInBytes = audioFile.lengthSync();
    const maxSizeInBytes = 25 * 1024 * 1024; // 25MB
    if (fileSizeInBytes > maxSizeInBytes) {
      throw ArgumentError('Audio file size exceeds 25MB limit');
    }
  }

  /// Converts the request to a map for multipart form data
  Map<String, dynamic> toFormData() {
    final formData = <String, dynamic>{
      'model': model,
      'response_format': responseFormat.value,
    };

    if (prompt != null) formData['prompt'] = prompt;
    if (temperature != null) formData['temperature'] = temperature.toString();
    if (language != null) formData['language'] = language;

    return formData;
  }

  @override
  String toString() {
    return 'WhisperRequest{audioFile: ${audioFile.path}, model: $model, responseFormat: ${responseFormat.value}}';
  }
}

/// Supported response formats for Whisper API
enum WhisperResponseFormat {
  json('json'),
  text('text'),
  srt('srt'),
  verboseJson('verbose_json'),
  vtt('vtt');

  const WhisperResponseFormat(this.value);

  final String value;
}
