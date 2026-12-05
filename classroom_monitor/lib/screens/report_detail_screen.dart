import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../constants/liceo_info.dart';
import '../constants/theme.dart';
import '../models/classroom_report.dart';
import '../widgets/liceo_logo.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    required this.report,
    required this.onBack,
  });

  final ClassroomReport report;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        TextButton.icon(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          label: const Text('Back to history'),
          style: TextButton.styleFrom(alignment: Alignment.centerLeft),
        ),
        _Letterhead(),
        const SizedBox(height: 18),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Room ${report.room}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.brandDark,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              '${report.campus} · ${_formatDate(report.date)} · ${_formatTime(context, report.time)}',
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Classroom checklist',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...List.generate(
                  checklistItems.length,
                  (index) => _AnswerRow(
                    index: index,
                    label: checklistItems[index],
                    answer: report.answers[index],
                    note: report.itemComments[index],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Closing notes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  report.comment.isEmpty
                      ? 'No additional comments.'
                      : report.comment,
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'Inspector: ${report.inspector}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : DateFormat.yMMMd().format(date);
  }

  String _formatTime(BuildContext context, String value) {
    final parts = value.split(':');
    if (parts.length != 2) return value;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return value;
    return TimeOfDay(hour: hour, minute: minute).format(context);
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.index,
    required this.label,
    required this.answer,
    required this.note,
  });

  final int index;
  final String label;
  final String answer;
  final String note;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '${index + 1}'.padLeft(2, '0'),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(child: Text(label)),
                Text(
                  answer.toUpperCase(),
                  style: TextStyle(
                    color: answer == 'yes' ? AppColors.yes : AppColors.no,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 4),
                child: Text(
                  note,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
          ],
        ),
      );
}

class _Letterhead extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  const LiceoLogo(size: LiceoLogoSize.medium),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          universityName.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.brandDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          address,
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(height: 3, color: AppColors.brand),
              const SizedBox(height: 2),
              Container(height: 1, color: AppColors.gold),
              const SizedBox(height: 10),
              const Text(
                'CLASSROOM MONITORING SHEET (After Class)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.brandDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      );
}
