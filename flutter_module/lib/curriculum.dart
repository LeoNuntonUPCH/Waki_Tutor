import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

/// Clave con la que se guarda el avance a medias de una parada.
String routeNodeKey(RouteNode node) =>
    node.isBonus ? '${node.grade}:bonus' : '${node.grade}:${node.index}';

const routeAreas = ['Matemática', 'Ciencia', 'Comunicación', 'Personal Social'];

class RouteNode {
  const RouteNode({
    required this.index,
    required this.grade,
    required this.area,
    required this.title,
    required this.tier,
    required this.isFinal,
    this.isBonus = false,
    this.sourceGrade,
  });

  final int index;
  final int grade;
  final String area;
  final String title;
  final int tier;
  final bool isFinal;
  final bool isBonus;
  final int? sourceGrade;

  static RouteNode bonusFor(int grade, int completed) {
    final anchor = forGrade(grade)[completed.clamp(0, 12)];
    if (!anchor.isFinal && anchor.tier < 3) {
      return RouteNode(
        index: -1,
        grade: grade,
        area: anchor.area,
        title: 'Nuevo reto · ${anchor.area} ($grade°)',
        tier: anchor.tier + 1,
        isFinal: false,
        isBonus: true,
      );
    }
    final nextGrade = grade < 6 ? grade + 1 : 6;
    final area = anchor.isFinal || grade == 6 ? 'Todas las áreas' : anchor.area;
    return RouteNode(
      index: -1,
      grade: grade,
      area: area,
      title: grade == 6
          ? 'Nuevo reto maestro (6°)'
          : 'Nuevo reto · $area ($nextGrade°)',
      tier: 3,
      isFinal: false,
      isBonus: true,
      sourceGrade: nextGrade,
    );
  }

  static List<RouteNode> forGrade(int grade) => [
    for (var areaIndex = 0; areaIndex < routeAreas.length; areaIndex++)
      for (var slot = 0; slot < 3; slot++)
        RouteNode(
          index: areaIndex * 3 + slot,
          grade: grade,
          area: routeAreas[areaIndex],
          title: '${routeAreas[areaIndex]} ${['I', 'II', 'III'][slot]}',
          tier: slot + 1,
          isFinal: false,
        ),
    RouteNode(
      index: 12,
      grade: grade,
      area: 'Todas las áreas',
      title: 'Desafío final de $grade°',
      tier: 3,
      isFinal: true,
    ),
  ];
}

class RouteQuestion {
  const RouteQuestion({
    required this.area,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
  });

  final String area;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final int difficulty;

  factory RouteQuestion.fromJson(String area, Map<String, dynamic> data) =>
      RouteQuestion(
        area: area,
        prompt: data['p'] as String,
        options: (data['o'] as List<dynamic>).cast<String>(),
        correctIndex: data['r'] as int,
        explanation: data['e'] as String,
        difficulty: data['d'] as int? ?? 1,
      );
}

class CurriculumBank {
  const CurriculumBank(this.byGrade);

  final Map<int, Map<String, List<RouteQuestion>>> byGrade;

  static Future<CurriculumBank> load() async {
    final source = await rootBundle.loadString('assets/ruta_primaria.json');
    final document = jsonDecode(source) as Map<String, dynamic>;
    final grades = <int, Map<String, List<RouteQuestion>>>{};
    for (final entry in document['grados'] as List<dynamic>) {
      final grade = entry as Map<String, dynamic>;
      final areas = <String, List<RouteQuestion>>{};
      for (final areaEntry
          in (grade['preguntas'] as Map<String, dynamic>).entries) {
        areas[areaEntry.key] = (areaEntry.value as List<dynamic>)
            .map(
              (question) => RouteQuestion.fromJson(
                areaEntry.key,
                question as Map<String, dynamic>,
              ),
            )
            .toList(growable: false);
      }
      grades[grade['grado'] as int] = areas;
    }
    return CurriculumBank(grades);
  }

  List<RouteQuestion> questionsFor(RouteNode node) {
    final grade =
        byGrade[node.sourceGrade ?? node.grade] ?? byGrade[node.grade];
    if (grade == null) return const [];
    if (node.isBonus) {
      if (node.area == 'Todas las áreas') {
        return <RouteQuestion>[
          for (final area in routeAreas)
            ...(grade[area] ?? const <RouteQuestion>[])
                .where((question) => question.difficulty >= 3)
                .take(2),
        ].take(5).toList(growable: false);
      }
      final pool = grade[node.area] ?? const <RouteQuestion>[];
      final primary = pool.where(
        (question) => question.difficulty == node.tier,
      );
      final harder = pool.where((question) => question.difficulty > node.tier);
      final chosen = <RouteQuestion>[
        ...primary.take(node.tier < 3 ? 4 : 5),
        if (node.tier < 3) ...harder.take(1),
      ];
      final prompts = chosen.map((question) => question.prompt).toSet();
      for (final candidate in pool.where(
        (question) => question.difficulty >= node.tier,
      )) {
        if (chosen.length >= 5) break;
        if (prompts.add(candidate.prompt)) chosen.add(candidate);
      }
      return chosen.take(5).toList(growable: false);
    }
    if (node.isFinal) {
      return [
        for (final area in routeAreas)
          ...((grade[area] ?? const <RouteQuestion>[])
              .where((question) => question.difficulty >= 2)
              .take(2)),
      ];
    }
    final pool = grade[node.area] ?? const <RouteQuestion>[];
    final tier = pool
        .where((question) => question.difficulty == node.tier)
        .take(5)
        .toList();
    if (tier.length >= 5) return tier;
    final ordered = [...pool]
      ..sort((a, b) => a.difficulty.compareTo(b.difficulty));
    final start = (node.index % 3 * 5).clamp(
      0,
      (ordered.length - 5).clamp(0, 9999),
    );
    return ordered.skip(start).take(5).toList();
  }

  /// Todas las preguntas del filtro, en orden de dificultad creciente.
  ///
  /// Antes devolvia cinco preguntas en ciclo infinito, asi que el estudiante
  /// no podia terminar una seleccion ni saber cuantas le faltaban. A partir
  /// de [round] > 0 el mismo conjunto se baraja para repasar sin repetir orden.
  List<RouteQuestion> practiceQuestions({
    required int grade,
    required String area,
    int? difficulty,
    int round = 0,
  }) {
    final pool = byGrade[grade]?[area] ?? const <RouteQuestion>[];
    final filtered = difficulty == null
        ? [...pool]
        : pool.where((question) => question.difficulty == difficulty).toList();
    if (filtered.isEmpty) return const [];
    filtered.sort((a, b) => a.difficulty.compareTo(b.difficulty));
    if (round <= 0) return List.unmodifiable(filtered);
    return List.unmodifiable(
      [...filtered]..shuffle(Random(grade * 97 + area.length * 13 + round)),
    );
  }
}
