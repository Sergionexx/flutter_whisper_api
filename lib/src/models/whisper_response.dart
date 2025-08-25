/// Response model for OpenAI Whisper API
class WhisperResponse {
  /// The transcribed text from the audio
  final String text;

  /// The language detected in the audio (if language detection was used)
  final String? language;

  /// The duration of the audio in seconds
  final double? duration;

  /// Additional segments information (if available)
  final List<WhisperSegment>? segments;

  const WhisperResponse({
    required this.text,
    this.language,
    this.duration,
    this.segments,
  });

  /// Creates a WhisperResponse from JSON
  factory WhisperResponse.fromJson(Map<String, dynamic> json) {
    return WhisperResponse(
      text: json['text'] as String,
      language: json['language'] as String?,
      duration: (json['duration'] as num?)?.toDouble(),
      segments: (json['segments'] as List?)
          ?.map((e) => WhisperSegment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Converts the response to JSON
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      if (language != null) 'language': language,
      if (duration != null) 'duration': duration,
      if (segments != null)
        'segments': segments?.map((e) => e.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'WhisperResponse{text: $text, language: $language, duration: $duration}';
  }
}

/// Represents a segment of transcribed audio
class WhisperSegment {
  /// The start time of the segment in seconds
  final double start;

  /// The end time of the segment in seconds
  final double end;

  /// The transcribed text for this segment
  final String text;

  const WhisperSegment({
    required this.start,
    required this.end,
    required this.text,
  });

  /// Creates a WhisperSegment from JSON
  factory WhisperSegment.fromJson(Map<String, dynamic> json) {
    return WhisperSegment(
      start: (json['start'] as num).toDouble(),
      end: (json['end'] as num).toDouble(),
      text: json['text'] as String,
    );
  }

  /// Converts the segment to JSON
  Map<String, dynamic> toJson() {
    return {'start': start, 'end': end, 'text': text};
  }

  @override
  String toString() {
    return 'WhisperSegment{start: $start, end: $end, text: $text}';
  }
}
