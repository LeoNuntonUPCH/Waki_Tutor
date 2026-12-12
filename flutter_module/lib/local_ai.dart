import 'package:flutter/services.dart';

import 'school.dart';

class LocalAi {
  const LocalAi();

  static const _channel = MethodChannel('wasitutor/edge');

  Future<void> setAppLanguage(String language) async =>
      _channel.invokeMethod('setAppLanguage', language);

  Future<void> notifyFirstScreenReady() async =>
      _channel.invokeMethod('firstScreenReady');

  Future<Map<String, dynamic>> modelStatus() async =>
      Map<String, dynamic>.from(await _channel.invokeMethod('modelStatus'));

  Future<Map<String, dynamic>> askTutor({
    required School school,
    required String subject,
    required String question,
    required String conversationId,
  }) async => Map<String, dynamic>.from(
    await _channel.invokeMethod('askTutor', {
      'schoolCode': school.code,
      'department': school.department,
      'subject': subject,
      'question': question,
      'conversationId': conversationId,
    }),
  );

  Future<Map<String, dynamic>> summarizeReading({
    required School school,
    required String title,
    required String text,
  }) async => Map<String, dynamic>.from(
    await _channel.invokeMethod('summarizeReading', {
      'schoolCode': school.code,
      'department': school.department,
      'title': title,
      'text': text,
    }),
  );

  Future<Map<String, dynamic>?> importModel() async {
    final result = await _channel.invokeMethod('importModel');
    return result == null ? null : Map<String, dynamic>.from(result);
  }

  Future<void> speak(String text) => _channel.invokeMethod('speakText', text);
  Future<void> stopSpeech() => _channel.invokeMethod('stopSpeech');
}
