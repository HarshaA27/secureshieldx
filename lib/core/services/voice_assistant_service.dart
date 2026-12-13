import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class VoiceAssistantService extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('com.secureshieldx.app/voice');

  static final VoiceAssistantService _instance = VoiceAssistantService._internal();
  factory VoiceAssistantService() => _instance;
  VoiceAssistantService._internal();

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _voiceReplyEnabled = true;
  double _speechRate = 1.0;
  String _selectedPersonality = 'Cyber Guardian';
  String _selectedVoiceLabel = 'English Neural (En-US)';
  String? _lastError;

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get voiceReplyEnabled => _voiceReplyEnabled;
  double get speechRate => _speechRate;
  String get selectedPersonality => _selectedPersonality;
  String get selectedVoiceLabel => _selectedVoiceLabel;
  String? get lastError => _lastError;

  void setVoiceReplyEnabled(bool value) {
    _voiceReplyEnabled = value;
    notifyListeners();
  }

  void setPersonality(String personality) {
    _selectedPersonality = personality;
    notifyListeners();
  }

  void setVoiceProfile(String label) {
    _selectedVoiceLabel = label;
    notifyListeners();
  }

  void setSpeechRate(double rate) {
    _speechRate = rate.clamp(0.6, 1.5);
    notifyListeners();
  }

  Future<bool> isNativeVoiceAvailable() async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) return false;
    try {
      final available = await _channel.invokeMethod<bool>('isVoiceAvailable');
      return available ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String?> listenOnce({String locale = 'en-US'}) async {
    _lastError = null;
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
      _lastError = 'Native microphone speech recognition requires Android device runtime.';
      notifyListeners();
      return null;
    }

    _isListening = true;
    notifyListeners();
    try {
      final result = await _channel.invokeMethod<String>('startListening', {'locale': locale});
      _isListening = false;
      notifyListeners();
      if (result == null || result.trim().isEmpty) return null;
      return result.trim();
    } on PlatformException catch (e) {
      _isListening = false;
      _lastError = e.message ?? e.code;
      notifyListeners();
      return null;
    } catch (e) {
      _isListening = false;
      _lastError = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    notifyListeners();
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        await _channel.invokeMethod('stopListening');
      } catch (_) {}
    }
  }

  Future<bool> speak(String text) async {
    if (!_voiceReplyEnabled || text.trim().isEmpty) return false;
    final cleanText = _stripMarkdownForSpeech(text);
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
      return false;
    }
    _isSpeaking = true;
    notifyListeners();
    try {
      final ok = await _channel.invokeMethod<bool>('speak', {
        'text': cleanText,
        'rate': _speechRate,
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (_isSpeaking) {
          _isSpeaking = false;
          notifyListeners();
        }
      });
      return ok ?? false;
    } catch (_) {
      _isSpeaking = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    notifyListeners();
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        await _channel.invokeMethod('stopSpeaking');
      } catch (_) {}
    }
  }

  String _stripMarkdownForSpeech(String raw) {
    var cleaned = raw
        .replaceAll(RegExp(r'\*\*|\*|`'), '')
        .replaceAll(RegExp(r'#{1,6}\s*'), '')
        .replaceAll('\n', '. ');
    if (cleaned.length > 320) {
      cleaned = '${cleaned.substring(0, 320)}.';
    }
    return cleaned;
  }
}
