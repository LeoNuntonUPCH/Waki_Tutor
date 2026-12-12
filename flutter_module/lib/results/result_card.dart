import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../kawsay_mascot.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bgColor, fgColor, accentColor) = switch (attempt.level) {
      'AD' => isDark
          ? (const Color(0xFF3A2A0E), const Color(0xFFFEF3C7), const Color(0xFFF59E0B))
          : (const Color(0xFFFFFBEB), const Color(0xFF78350F), const Color(0xFFD97706)),
      'A' => isDark
          ? (const Color(0xFF103323), const Color(0xFFD8F3DC), const Color(0xFF10B981))
          : (const Color(0xFFECFDF5), const Color(0xFF14532D), const Color(0xFF16864B)),
      'B' => isDark
          ? (const Color(0xFF332612), const Color(0xFFFEF3C7), const Color(0xFFF59E0B))
          : (const Color(0xFFFFF7ED), const Color(0xFF7C2D12), const Color(0xFFD97706)),
      _ => isDark
          ? (const Color(0xFF2D1E18), const Color(0xFFFFEDD5), const Color(0xFFEA580C))
          : (const Color(0xFFFAF5F0), const Color(0xFF7C2D12), const Color(0xFFB45309)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          key: boundary,
          child: ColoredBox(
            color: colors.surface,
            child: Card(
              elevation: 0,
              clipBehavior: Clip.antiAlias,
              color: bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: accentColor.withValues(alpha: 0.45), width: 1.4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 5,
                    child: Row(
                      children: const [
                        Expanded(child: ColoredBox(color: Color(0xFFDC2626))),
                        Expanded(child: ColoredBox(color: Color(0xFFF59E0B))),
                        Expanded(child: ColoredBox(color: Color(0xFF10B981))),
                        Expanded(child: ColoredBox(color: Color(0xFF2563EB))),
                        Expanded(child: ColoredBox(color: Color(0xFF7C3AED))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: DefaultTextStyle(
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: fgColor,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'WasiTutor · ${t("Último intento", "Qhipa kutichiy")}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${attempt.correct}/10 · ${attempt.level}',
                                      key: const ValueKey('practice-result'),
                                      style: TextStyle(
                                        fontSize: 34,
                                        fontWeight: FontWeight.bold,
                                        color: accentColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              KawsayLlamaMascot(
                                size: 56,
                                framing: MascotFraming.bust,
                                animate: false,
                                mood: attempt.correct >= 6
                                    ? KawsayMood.celebrating
                                    : KawsayMood.idle,
                              ),
                            ],
                          ),
                          Text(
                            t(
                              'Aciertos · Nivel de práctica',
                              'Allin kutichiykuna · Yachay patan',
                            ),
                          ),
                          Divider(color: accentColor.withValues(alpha: 0.28)),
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
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: sharing ? null : share,
          icon: const Icon(Icons.share_outlined),
          label: Text(t('Compartir imagen', 'Rikch’ayta rakiy')),
        ),
      ],
    );
  }
}
