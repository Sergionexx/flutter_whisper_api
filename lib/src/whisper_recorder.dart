import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'exceptions/whisper_exception.dart';

/// Audio recorder with built-in permission handling for Whisper API integration
class WhisperRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _currentRecordingPath;

  /// Whether the recorder is currently recording
  bool get isRecording => _isRecording;

  /// The path of the current recording (null if not recording)
  String? get currentRecordingPath => _currentRecordingPath;

  /// Requests microphone permission
  ///
  /// Returns true if permission is granted, false otherwise.
  Future<bool> requestPermission() async {
    try {
      final status = await Permission.microphone.request();
      return status == PermissionStatus.granted;
    } catch (e) {
      throw WhisperRecordingException(
        'Failed to request microphone permission: $e',
        cause: e,
      );
    }
  }

  /// Checks if microphone permission is granted
  Future<bool> hasPermission() async {
    try {
      final status = await Permission.microphone.status;
      return status == PermissionStatus.granted;
    } catch (e) {
      throw WhisperRecordingException(
        'Failed to check microphone permission: $e',
        cause: e,
      );
    }
  }

  /// Starts recording audio
  ///
  /// [fileName] - Optional custom filename (without extension)
  /// [quality] - Audio quality settings
  ///
  /// Returns the path where the recording is being saved.
  Future<String> startRecording({
    String? fileName,
    WhisperAudioQuality quality = WhisperAudioQuality.medium,
  }) async {
    if (_isRecording) {
      throw WhisperRecordingException('Already recording');
    }

    // Check permission
    if (!await hasPermission()) {
      final granted = await requestPermission();
      if (!granted) {
        throw WhisperRecordingException(
          'Microphone permission is required for recording',
        );
      }
    }

    try {
      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final recordingFileName = fileName ?? 'whisper_recording_$timestamp';
      final path = '${tempDir.path}/$recordingFileName.m4a';

      // Configure recording settings
      final config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: quality.bitRate,
        sampleRate: quality.sampleRate,
      );

      // Start recording
      await _recorder.start(config, path: path);

      _isRecording = true;
      _currentRecordingPath = path;

      return path;
    } catch (e) {
      throw WhisperRecordingException(
        'Failed to start recording: $e',
        cause: e,
      );
    }
  }

  /// Stops the current recording
  ///
  /// Returns the File object of the recorded audio, or null if no recording was in progress.
  Future<File?> stopRecording() async {
    if (!_isRecording) {
      return null;
    }

    try {
      final path = await _recorder.stop();
      _isRecording = false;

      if (path != null && await File(path).exists()) {
        final file = File(path);
        _currentRecordingPath = null;
        return file;
      }

      _currentRecordingPath = null;
      return null;
    } catch (e) {
      _isRecording = false;
      _currentRecordingPath = null;
      throw WhisperRecordingException('Failed to stop recording: $e', cause: e);
    }
  }

  /// Cancels the current recording and deletes the file
  Future<void> cancelRecording() async {
    if (!_isRecording) {
      return;
    }

    try {
      await _recorder.stop();
      _isRecording = false;

      // Delete the file if it exists
      if (_currentRecordingPath != null) {
        final file = File(_currentRecordingPath!);
        if (await file.exists()) {
          await file.delete();
        }
      }

      _currentRecordingPath = null;
    } catch (e) {
      _isRecording = false;
      _currentRecordingPath = null;
      throw WhisperRecordingException(
        'Failed to cancel recording: $e',
        cause: e,
      );
    }
  }

  /// Pauses the current recording (if supported by the platform)
  Future<void> pauseRecording() async {
    if (!_isRecording) {
      throw WhisperRecordingException('No active recording to pause');
    }

    try {
      await _recorder.pause();
    } catch (e) {
      throw WhisperRecordingException(
        'Failed to pause recording: $e',
        cause: e,
      );
    }
  }

  /// Resumes a paused recording (if supported by the platform)
  Future<void> resumeRecording() async {
    if (!_isRecording) {
      throw WhisperRecordingException('No active recording to resume');
    }

    try {
      await _recorder.resume();
    } catch (e) {
      throw WhisperRecordingException(
        'Failed to resume recording: $e',
        cause: e,
      );
    }
  }

  /// Gets the current amplitude of the recording (0.0 to 1.0)
  Future<double?> getAmplitude() async {
    if (!_isRecording) {
      return null;
    }

    try {
      final amplitude = await _recorder.getAmplitude();
      return amplitude.current;
    } catch (e) {
      debugPrint('Failed to get amplitude: $e');
      return null;
    }
  }

  /// Disposes of the recorder and cleans up resources
  Future<void> dispose() async {
    if (_isRecording) {
      await cancelRecording();
    }
    _recorder.dispose();
  }
}

/// Audio quality presets for recording
enum WhisperAudioQuality {
  low(bitRate: 64000, sampleRate: 16000),
  medium(bitRate: 128000, sampleRate: 44100),
  high(bitRate: 256000, sampleRate: 44100);

  const WhisperAudioQuality({required this.bitRate, required this.sampleRate});

  final int bitRate;
  final int sampleRate;
}
