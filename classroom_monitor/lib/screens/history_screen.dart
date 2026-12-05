import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../constants/theme.dart';
import '../models/classroom_report.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.reports,
    required this.onOpen,
    required this.onExport,
    required this.onImport,
    required this.onNewReport,
  });

  final List<ClassroomReport> reports;
  final ValueChanged<ClassroomReport> onOpen;
  final VoidCallback onExport;
  final VoidCallback onImport;
  final VoidCallback onNewReport;

  @override
  Widget build(BuildContext context) {
    final totalYes = reports.fold<int>(
      0,
      (total, report) => total + report.yesCount,
    );
    final totalNo = reports.fold<int>(
      0,
      (total, report) => total + report.noCount,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Text(
          'Report history',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.brandDark,
                fontWeight: FontWeight.w700,
              ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 5, bottom: 17),
          child: Text(
            'A record of the rooms you’ve checked.',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Reports saved',
                value: '${reports.length}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(label: 'Marked yes', value: '$totalYes'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(label: 'Follow up', value: '$totalNo'),
            ),
          ],
        ),
        const SizedBox(height: 17),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Import'),
            ),
            OutlinedButton.icon(
              onPressed: reports.isEmpty ? null : onExport,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Export backup'),
            ),
            FilledButton.icon(
              onPressed: onNewReport,
              icon: const Icon(Icons.add),
              label: const Text('New report'),
            ),
          ],
        ),
        const SizedBox(height: 23),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent reports',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              reports.isEmpty
                  ? 'Stored on this device'
                  : '${reports.length} saved',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (reports.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 36, horizontal: 18),
              child: Column(
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    size: 38,
                    color: AppColors.muted,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No reports yet.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Your saved classroom checks will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          )
        else
          ...reports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Card(
                child: ListTile(
                  onTap: () => onOpen(report),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: AppColors.brand,
                    ),
                  ),
                  title: Text(
                    '${report.campus} · Room ${report.room}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${_formatDate(report.date)} · ${_formatTime(report.time, context)} · ${report.inspector}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    '${report.yesCount} yes\n${report.noCount} no',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.brandDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          totalNo > 0
              ? '$totalNo checklist ${totalNo == 1 ? 'item needs' : 'items need'} follow-up.'
              : 'Reports are stored privately on this device.',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : DateFormat.yMMMd().format(date);
  }

  String _formatTime(String value, BuildContext context) {
    final parts = value.split(':');
    if (parts.length != 2) return value;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return value;
    return TimeOfDay(hour: hour, minute: minute).format(context);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.brandDark,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
}
