import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../learning_catalog.dart';
import '../learning_content.dart';

class ResultCard extends StatefulWidget {
  const ResultCard({
    super.key,
    required this.attempt,
    required this.slot,
    required this.title,
    required this.studentName,
    required this.text,
  });
  final LearningAttempt attempt;
  final LessonSlot slot;
  final String title, studentName;
  final LearningText text;

  @override
  State<ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<ResultCard> {
  final boundary = GlobalKey();
  bool sharing = false;

  Future<void> share() async {
    if (sharing) return;
    setState(() => sharing = true);
    try {
      final card =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await card.toImage(pixelRatio: 2);
      late final ByteData? bytes;
      try {
        bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      await const MethodChannel('wasitutor/edge').invokeMethod<void>(
        'shareResult',
        bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.text(
                'No se pudo compartir. Inténtalo otra vez.',
                'Mana rakiyta atikunchu. Hukmanta ruray.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text;
    final name = widget.studentName.trim().isEmpty
        ? t('Sin nombre', 'Mana sutiyuq')
        : widget.studentName;
    final slot = widget.slot;
    final attempt = widget.attempt;
    final date = attempt.finishedAt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          key: boundary,
          child: ColoredBox(
            color: colors.surface,
            child: Card(
              elevation: 0,
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: DefaultTextStyle(
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WasiTutor · ${t("Último intento", "Qhipa kutichiy")}',
                      ),
                      Text(
                        '${attempt.correct}/10 · ${attempt.level}',
                        key: const ValueKey('practice-result'),
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        t(
                          'Aciertos · Nivel de práctica',
                          'Allin kutichiykuna · Yachay patan',
                        ),
                      ),
                      const Divider(),
                      Text(
                        '${t("Nombre", "Suti")}: $name',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('${t("Grado", "Ñiqi")}: ${slot.grade}.º'),
                      Text(
                        '${t("Curso", "Yachay")}: ${courseTitle(slot.competency.course, t)}',
                      ),
                      Text(
                        '${t("Competencia", "Yachay atiy")}: ${competencyTitle(slot.competency, t)}',
                      ),
                      Text(
                        '${t("Clase", "Yachana")}: ${slot.number}. ${widget.title}',
                      ),
                      Text(
                        '${t("Fecha", "P’unchay")}: ${two(date.day)}/${two(date.month)}/${date.year}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: sharing ? null : share,
          icon: const Icon(Icons.share_outlined),
          label: Text(t('Compartir imagen', 'Rikch’ayta rakiy')),
        ),
      ],
    );
  }
}
