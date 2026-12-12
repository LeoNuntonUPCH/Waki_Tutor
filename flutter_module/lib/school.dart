import 'dart:convert';

import 'package:flutter/services.dart';

class School {
  const School({
    required this.code,
    required this.name,
    required this.ugel,
    required this.department,
    required this.district,
    required this.language,
    required this.connectivity,
    required this.students,
  });

  final String code;
  final String name;
  final String ugel;
  final String department;
  final String district;
  final String language;
  final String connectivity;
  final int students;

  factory School.fromJson(Map<String, dynamic> data) => School(
    code: data['codigoModular'] as String,
    name: data['nombreIE'] as String,
    ugel: data['ugel'] as String,
    department: data['departamento'] as String,
    district: data['distrito'] as String,
    language: data['lenguaOriginaria'] as String,
    connectivity: data['estadoConectividad'] as String,
    students: data['estudiantes'] as int,
  );

  static Future<List<School>> loadDemoSchools() async {
    final source = await rootBundle.loadString('assets/schools_demo.json');
    final records = jsonDecode(source) as List<dynamic>;
    return records
        .map((record) => School.fromJson(record as Map<String, dynamic>))
        .toList(growable: false);
  }
}
