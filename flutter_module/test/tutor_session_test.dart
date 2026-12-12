import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/main.dart';
import 'package:wasi_tutor_flutter/local_ai.dart';
import 'package:wasi_tutor_flutter/school.dart';

void main() {
  testWidgets(
    'conversation is reused, cleared, and isolated after profile switch',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const channel = MethodChannel('wasitutor/edge');
      final requests = <Map<dynamic, dynamic>>[];
      Completer<Map<String, dynamic>>? pending;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'modelStatus') return {'present': false};
        if (call.method == 'askTutor') {
          requests.add(call.arguments as Map<dynamic, dynamic>);
          return pending == null
              ? {'text': 'Respuesta', 'modelUsed': false}
              : pending.future;
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      const school = School(
        code: '0409821',
        name: 'Colegio',
        ugel: 'UGEL',
        department: 'Cusco',
        district: 'Ocongate',
        language: 'Quechua',
        connectivity: 'Offline',
        students: 64,
      );
      var profile = 'ana';
      final messages = <String, List<(String, String)>>{
        'ana': [],
        'carlos': [],
      };
      late StateSetter update;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return TutorPage(
                  key: ValueKey(profile),
                  profileId: profile,
                  text: (es, qu) => es,
                  localAi: const LocalAi(),
                  school: school,
                  messages: messages[profile]!,
                  voiceEnabled: false,
                  onMessage: (message) =>
                      setState(() => messages[profile]!.add(message)),
                  onClearChat: () => setState(() => messages[profile]!.clear()),
                  openModelSetup: () {},
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> send(String value, {bool settle = true}) async {
        await tester.enterText(find.byType(TextField), value);
        await tester.tap(find.byIcon(Icons.send));
        if (settle) {
          await tester.pumpAndSettle();
        } else {
          await tester.pump();
        }
      }

      await send('Primera pregunta');
      expect(find.text('Respuesta básica sin IA.'), findsOneWidget);
      final first = requests.last['conversationId'];
      expect(first, startsWith('ana:'));
      await send('Otra pregunta');
      expect(requests.last['conversationId'], first);
      await tester.tap(find.byIcon(Icons.delete_sweep_outlined));
      await tester.pumpAndSettle();
      await send('Después de borrar');
      expect(requests.last['conversationId'], isNot(first));
      pending = Completer<Map<String, dynamic>>();
      await send('Respuesta pendiente de Ana', settle: false);
      update(() => profile = 'carlos');
      await tester.pump();
      pending.complete({'text': 'Solo para Ana', 'modelUsed': true});
      await tester.pumpAndSettle();
      expect(messages['carlos'], isEmpty);
      expect(find.text('Solo para Ana'), findsNothing);
      pending = null;
      await send('Pregunta de Carlos');
      expect(requests.last['conversationId'], startsWith('carlos:'));
      expect(requests.last['conversationId'], isNot(first));
      expect(tester.takeException(), isNull);
    },
  );
}
