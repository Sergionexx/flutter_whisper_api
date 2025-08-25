/// Base exception class for Whisper API related errors
class WhisperException implements Exception {
  /// The error message
  final String message;

  /// Additional error details
  final Map<String, dynamic>? details;

  /// The underlying cause of the error
  final dynamic cause;

  const WhisperException(this.message, {this.details, this.cause});

  @override
  String toString() {
    if (details != null) {
      return 'WhisperException: $message\nDetails: $details';
    }
    return 'WhisperException: $message';
  }
}

/// Exception thrown when there's an API authentication error
class WhisperAuthenticationException extends WhisperException {
  const WhisperAuthenticationException(
    super.message, {
    super.details,
    super.cause,
  });
}

/// Exception thrown when there's a network error
class WhisperNetworkException extends WhisperException {
  const WhisperNetworkException(super.message, {super.details, super.cause});
}

/// Exception thrown when the audio file is invalid
class WhisperAudioException extends WhisperException {
  const WhisperAudioException(super.message, {super.details, super.cause});
}

/// Exception thrown when there's a recording error
class WhisperRecordingException extends WhisperException {
  const WhisperRecordingException(super.message, {super.details, super.cause});
}

/// Exception thrown when the API rate limit is exceeded
class WhisperRateLimitException extends WhisperException {
  const WhisperRateLimitException(super.message, {super.details, super.cause});
}
