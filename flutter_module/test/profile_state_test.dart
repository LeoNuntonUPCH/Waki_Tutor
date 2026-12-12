import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:wasi_tutor_flutter/local_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an installed v1 preference is copied to v2 without deleting v1', () async {
    final previous = jsonEncode({
      'studentName': 'Ana',
      'completed': {'1': 3},
      'quizPoints': 20,
    });
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      'wasitutor.flutter.state.v1': previous,
    });

    final migrated = await const LocalStateStore().load();
    expect(migrated.studentName, 'Ana');
    expect(migrated.profiles.single.completed[1], 3);
    expect(migrated.quizPoints, 20);
    final preferences = SharedPreferencesAsync();
    expect(await preferences.getString('wasitutor.flutter.state.v1'), previous);
    expect(await preferences.getString('wasitutor.flutter.state.v2'), isNotNull);
  });

  test(
    'legacy progress becomes the first profile without changing its values',
    () {
      final migrated = LocalState.fromJson({
        'studentName': 'Ana',
        'schoolCode': '0409821',
        'grade': 2,
        'quechua': true,
        'completed': {'1': 3},
        'earnedStars': {'1:0': 2},
        'answered': 8,
        'correct': 6,
        'quizPoints': 20,
      });

      expect(migrated.activeProfileId, 'legacy');
      expect(migrated.profiles, hasLength(1));
      expect(migrated.profiles.single.name, 'Ana');
      expect(migrated.profiles.single.schoolCode, '0409821');
      expect(migrated.profiles.single.grade, 2);
      expect(migrated.profiles.single.completed[1], 3);
      expect(migrated.profiles.single.earnedStars['1:0'], 2);
      expect(migrated.profiles.single.quizPoints, 20);

      final reopened = LocalState.fromJson(migrated.toJson());
      expect(reopened.studentName, 'Ana');
      expect(reopened.completed[1], 3);
      expect(reopened.correct, 6);
      expect(reopened.quechua, isTrue);
    },
  );

  test('the selected profile alone supplies progress after reopening', () {
    final reopened = LocalState.fromJson({
      'version': 2,
      'activeProfileId': 'luis',
      'profiles': [
        const StudentProfile(
          id: 'ana',
          name: 'Ana',
          completed: {1: 4},
          quizPoints: 30,
          tutorMessages: [('student', 'Hola')],
        ).toJson(),
        const StudentProfile(id: 'luis', name: 'Luis').toJson(),
      ],
    });
    expect(reopened.studentName, 'Luis');
    expect(reopened.completed, isEmpty);
    expect(reopened.quizPoints, 0);
    expect(reopened.tutorMessages, isEmpty);
    expect(reopened.profiles.first.completed[1], 4);
  });
}
