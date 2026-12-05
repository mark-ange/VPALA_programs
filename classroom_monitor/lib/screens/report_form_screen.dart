import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../constants/liceo_info.dart';
import '../constants/theme.dart';
import '../models/classroom_report.dart';
import '../widgets/liceo_logo.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({
    super.key,
    required this.inspector,
    required this.onSave,
  });

  final String inspector;
  final Future<void> Function(ClassroomReport report) onSave;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _campusController = TextEditingController();
  final _roomController = TextEditingController();
  final _inspectorController = TextEditingController();
  final _commentController = TextEditingController();
  final _itemCommentControllers = List.generate(
    checklistItems.length,
    (_) => TextEditingController(),
  );
  final _answers = List<String?>.filled(checklistItems.length, null);
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _inspectorController.text = widget.inspector;
  }

  @override
  void dispose() {
    _campusController.dispose();
    _roomController.dispose();
    _inspectorController.dispose();
    _commentController.dispose();
    for (final controller in _itemCommentControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted) return;
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(context: context, initialTime: _time);
    if (!mounted) return;
    if (selected != null) setState(() => _time = selected);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_answers.any((answer) => answer == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all eight checklist items.'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Submit report to admin?'),
        content: const Text(
          'Confirm that this classroom report is complete and ready to send.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Review'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    final report = ClassroomReport(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      date: DateFormat('yyyy-MM-dd').format(_date),
      time:
          '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
      campus: _campusController.text.trim(),
      room: _roomController.text.trim(),
      answers: _answers.map((answer) => answer!).toList(),
      itemComments: _itemCommentControllers
          .map((controller) => controller.text.trim())
          .toList(),
      comment: _commentController.text.trim(),
      inspector: _inspectorController.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    try {
      await widget.onSave(report);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _clearForm() {
    _campusController.clear();
    _roomController.clear();
    _inspectorController.text = widget.inspector;
    _commentController.clear();
    for (final controller in _itemCommentControllers) {
      controller.clear();
    }
    setState(() {
      _date = DateTime.now();
      _time = TimeOfDay.now();
      for (var index = 0; index < _answers.length; index++) {
        _answers[index] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final answeredCount = _answers.where((answer) => answer != null).length;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _Letterhead(),
          const SizedBox(height: 18),
          Text(
            'CLASSROOM REPORT',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.brandDark,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 5, bottom: 17),
            child: Text(
              'A quick check-in before the day is done.',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Visit details',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _PickerField(
                          label: 'Date',
                          value: DateFormat.yMMMd().format(_date),
                          icon: Icons.calendar_today_outlined,
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PickerField(
                          label: 'Time',
                          value: _time.format(context),
                          icon: Icons.schedule_outlined,
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  TextFormField(
                    controller: _campusController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Campus',
                      hintText: 'e.g. Main Campus',
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 13),
                  TextFormField(
                    controller: _roomController,
                    decoration: const InputDecoration(
                      labelText: 'Room',
                      hintText: 'e.g. 115',
                    ),
                    validator: _required,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Classroom checklist',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '$answeredCount of ${checklistItems.length}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: LinearProgressIndicator(
                      value: answeredCount / checklistItems.length,
                      minHeight: 5,
                      color: AppColors.gold,
                      backgroundColor: AppColors.line,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(checklistItems.length, _buildQuestion),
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
                  const SizedBox(height: 13),
                  TextFormField(
                    controller: _commentController,
                    maxLength: 1000,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Overall comment',
                      hintText:
                          'Add follow-up details, observations or actions…',
                      alignLabelWithHint: true,
                    ),
                  ),
                  TextFormField(
                    controller: _inspectorController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Inspector'),
                    validator: _required,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton.icon(
                onPressed: _clearForm,
                icon: const Icon(Icons.refresh),
                label: const Text('Clear form'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(_saving ? 'Submitting…' : 'Submit to admin'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(int index) {
    final answer = _answers[index];
    final itemComment = _itemCommentControllers[index];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${index + 1}'.padLeft(2, '0'),
                  style: const TextStyle(
                    color: AppColors.brandDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    checklistItems[index],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 38, top: 8),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                _AnswerChoice(
                  label: 'Yes',
                  selected: answer == 'yes',
                  selectedColor: AppColors.yes,
                  onPressed: () => setState(
                    () => _answers[index] = answer == 'yes' ? null : 'yes',
                  ),
                ),
                _AnswerChoice(
                  label: 'No',
                  selected: answer == 'no',
                  selectedColor: AppColors.no,
                  onPressed: () => setState(
                    () => _answers[index] = answer == 'no' ? null : 'no',
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showNoteDialog(index),
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: Text(
                    itemComment.text.isEmpty ? 'Add note' : 'Edit note',
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (itemComment.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 38, top: 4),
              child: Text(
                itemComment.text,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
          const Divider(height: 15),
        ],
      ),
    );
  }

  Future<void> _showNoteDialog(int index) async {
    final controller = _itemCommentControllers[index];
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _NoteDialog(initialText: controller.text),
    );
    if (result != null && mounted) {
      setState(() => controller.text = result.trim());
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: Icon(icon, size: 19),
          ),
          child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );
}

class _AnswerChoice extends StatelessWidget {
  const _AnswerChoice({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          foregroundColor: selected ? AppColors.surface : AppColors.muted,
          backgroundColor: selected ? selectedColor : AppColors.surface,
          side: BorderSide(color: selected ? selectedColor : AppColors.line),
          minimumSize: const Size(64, 36),
        ),
        child: Text(label),
      );
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initialText});

  final String initialText;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Checklist note'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          maxLength: 300,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Add a note about this item…',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Remove'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('Save'),
          ),
        ],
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
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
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
                  fontSize: 12,
                  letterSpacing: 0.25,
                ),
              ),
            ],
          ),
        ),
      );
}
