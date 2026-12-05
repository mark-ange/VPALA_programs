import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/classroom_report.dart';

class ReportRepository {
  static const _reportsKey = 'room-check-reports-v1';
  static const _inspectorKey = 'liceo-classroom-monitor-inspector-v1';
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  Future<void> submitReport(ClassroomReport report) async {
    if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
      throw StateError(
        'Supabase is not configured. Add SUPABASE_URL and '
        'SUPABASE_ANON_KEY when building the app.',
      );
    }

    final response = await http.post(
      Uri.parse('$_supabaseUrl/rest/v1/classroom_reports'),
      headers: {
        'apikey': _supabaseAnonKey,
        'Authorization': 'Bearer $_supabaseAnonKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal',
      },
      body: jsonEncode({
        'id': report.id,
        'date': report.date,
        'time': report.time,
        'campus': report.campus,
        'room': report.room,
        'answers': report.answers,
        'item_comments': report.itemComments,
        'comment': report.comment,
        'inspector': report.inspector,
        'created_at': report.createdAt,
        'status': 'submitted',
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = response.body.isEmpty
          ? 'Supabase returned status ${response.statusCode}.'
          : response.body;
      throw StateError('The report could not be submitted: $message');
    }
  }

  Future<String> loadInspector() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_inspectorKey) ?? '';
  }

  Future<void> saveInspector(String name) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_inspectorKey, name);
    if (!saved) throw StateError('The inspector name could not be saved.');
  }

  Future<void> clearInspector() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_inspectorKey);
  }

  Future<List<ClassroomReport>> loadReports() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_reportsKey);
    if (encoded == null || encoded.isEmpty) return [];
    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Saved reports are not a valid list.');
    }
    return decoded.map(ClassroomReport.fromJson).toList();
  }

  Future<void> saveReports(List<ClassroomReport> reports) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      reports.map((report) => report.toJson()).toList(),
    );
    final saved = await preferences.setString(_reportsKey, encoded);
    if (!saved) throw StateError('Reports could not be saved on this device.');
  }

  Future<String?> exportBackup(List<ClassroomReport> reports) async {
    if (reports.isEmpty) return null;
    final content = const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'reports': reports.map((report) => report.toJson()).toList(),
    });
    final bytes = Uint8List.fromList(utf8.encode(content));
    return FilePicker.platform.saveFile(
      dialogTitle: 'Save Classroom Monitor backup',
      fileName: 'classroom-monitor-backup.json',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      bytes: bytes,
    );
  }

  Future<List<ClassroomReport>?> importBackup(
    List<ClassroomReport> currentReports,
  ) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final bytes = result.files.single.bytes;
    if (bytes == null) {
      throw const FormatException('The selected backup is empty.');
    }
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['version'] != 1 ||
        decoded['reports'] is! List) {
      throw const FormatException(
        'This file is not a Classroom Monitor backup.',
      );
    }

    final imported =
        (decoded['reports'] as List).map(ClassroomReport.fromJson).toList();
    final knownIds = currentReports.map((report) => report.id).toSet();
    final newReports = imported.where((report) => knownIds.add(report.id));
    return [...newReports, ...currentReports];
  }
}
