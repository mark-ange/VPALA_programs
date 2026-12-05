import 'package:flutter_test/flutter_test.dart';

import 'package:classroom_monitor/models/classroom_report.dart';

void main() {
  group('ClassroomReport', () {
    test('round-trips saved fields and checklist notes through JSON', () {
      final report = ClassroomReport(
        id: 'report-1',
        date: '2026-12-03',
        time: '13:45',
        campus: 'Main',
        room: '115',
        answers: List<String>.filled(checklistItems.length, 'yes'),
        itemComments: List<String>.filled(checklistItems.length, ''),
        comment: 'Follow up tomorrow.',
        inspector: 'A. Inspector',
        createdAt: '2026-12-03T13:45:00.000',
      );
      final restored = ClassroomReport.fromJson(report.toJson());

      expect(restored.id, report.id);
      expect(restored.answers, report.answers);
      expect(restored.comment, report.comment);
      expect(restored.yesCount, checklistItems.length);
      expect(restored.noCount, 0);
    });

    test('rejects a backup report with an incomplete checklist', () {
      final json = ClassroomReport(
        id: 'report-2',
        date: '2026-12-03',
        time: '13:45',
        campus: 'Main',
        room: '115',
        answers: List<String>.filled(checklistItems.length, 'yes'),
        itemComments: List<String>.filled(checklistItems.length, ''),
        comment: '',
        inspector: 'A. Inspector',
        createdAt: '2026-12-03T13:45:00.000',
      ).toJson()
        ..['answers'] = ['yes'];

      expect(() => ClassroomReport.fromJson(json), throwsFormatException);
    });

    test('fills blank notes when importing an older report backup', () {
      final json = ClassroomReport(
        id: 'legacy-report',
        date: '2026-12-03',
        time: '13:45',
        campus: 'Main',
        room: '115',
        answers: List<String>.filled(checklistItems.length, 'no'),
        itemComments: List<String>.filled(checklistItems.length, ''),
        comment: '',
        inspector: 'A. Inspector',
        createdAt: '2026-12-03T13:45:00.000',
      ).toJson()
        ..remove('itemComments');

      final restored = ClassroomReport.fromJson(json);

      expect(
        restored.itemComments,
        List<String>.filled(checklistItems.length, ''),
      );
      expect(restored.noCount, checklistItems.length);
    });
  });
}
