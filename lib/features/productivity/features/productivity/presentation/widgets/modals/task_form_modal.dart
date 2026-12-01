import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/task_category_tokens.dart';
import '../../../../../core/utils/date_helpers.dart';
import '../../../../../core/widgets/custom_date_time_input.dart';
import '../../../../../core/widgets/custom_text_input.dart';
import '../../../../../core/widgets/keyboard_safe_dialog.dart';
import '../../../data/models/productivity_project.dart';
import '../../../data/models/productivity_task.dart';

class TaskFormModal extends StatefulWidget {
  final ProductivityTask? task;
  final List<ProductivityProject> projects;
  final String? defaultProjectId;
  final String? defaultDate;
  final Future<void> Function({
    required String title,
    required String projectId,
    String? description,
    required String category,
    String? dueDate,
    String recurrence,
    String? reminderOption,
    String? status,
  }) onSubmit;

  const TaskFormModal({
    super.key,
    this.task,
    required this.projects,
    this.defaultProjectId,
    this.defaultDate,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    ProductivityTask? task,
    required List<ProductivityProject> projects,
    String? defaultProjectId,
    String? defaultDate,
    required Future<void> Function({
      required String title,
      required String projectId,
      String? description,
      required String category,
      String? dueDate,
      String recurrence,
      String? reminderOption,
      String? status,
    }) onSubmit,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (ctx) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 370),
          child: TaskFormModal(
            task: task,
            projects: projects,
            defaultProjectId: defaultProjectId,
            defaultDate: defaultDate,
            onSubmit: onSubmit,
          ),
        ),
      ),
    );
  }

  @override
  State<TaskFormModal> createState() => _TaskFormModalState();
}

class _TaskFormModalState extends State<TaskFormModal> {
  late String _title;
  late String _description;
  late String _projectId;
  late String _category;
  late String _status;
  DateTime? _dueDate;
  TimeOfDay _dueTime = const TimeOfDay(hour: 9, minute: 0);
  String _recurrence = 'None';
  String _reminder = '';
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = t?.title ?? '';
    _description = t?.description ?? '';
    _projectId = t?.projectId ?? widget.defaultProjectId ?? (widget.projects.isNotEmpty ? widget.projects.first.id : '');
    _category = t?.category ?? 'General';
    _status = t?.status ?? 'Todo';

    if (t?.dueDate != null) {
      final parsed = DateHelpers.parseApiDate(t!.dueDate);
      if (parsed != null) {
        _dueDate = parsed;
        _dueTime = TimeOfDay(hour: parsed.hour, minute: parsed.minute);
      }
    } else if (widget.defaultDate != null) {
      _dueDate = DateHelpers.parseApiDate('${widget.defaultDate} 09:00:00');
    }
  }

  Future<void> _handleSave() async {
    if (_title.trim().isEmpty) {
      setState(() => _errorMessage = 'Title is required');
      return;
    }
    if (_projectId.isEmpty) {
      setState(() => _errorMessage = 'Pick a project — create one first if list is empty');
      return;
    }
    if (_reminder.isNotEmpty && _dueDate == null) {
      setState(() => _errorMessage = 'A reminder needs a due date');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      String? formattedDue;
      if (_dueDate != null) {
        final timeStr = '${_dueTime.hour.toString().padLeft(2, '0')}:${_dueTime.minute.toString().padLeft(2, '0')}';
        formattedDue = DateHelpers.combineDateTime(DateHelpers.toDateInputValue(_dueDate!), timeStr);
      }

      await widget.onSubmit(
        title: _title.trim(),
        projectId: _projectId,
        description: _description.trim().isEmpty ? null : _description.trim(),
        category: _category,
        dueDate: formattedDue,
        recurrence: _recurrence,
        reminderOption: _reminder.isEmpty ? null : _reminder,
        status: _status,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not save — is the backend running on port 8001?';
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;

    return Dialog(
      backgroundColor: AppColors.deepSurface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: KeyboardSafeDialog(
        maxWidth: 370,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Task' : 'New Task',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textMuted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CustomTextInput(
                label: 'Title',
                placeholder: 'e.g. Draft the quarterly report',
                value: _title,
                autoFocus: true,
                onChanged: (val) => _title = val,
              ),
              const SizedBox(height: 12),
              CustomTextInput(
                label: 'Description (optional)',
                placeholder: 'Any detail worth remembering…',
                value: _description,
                maxLines: 2,
                onChanged: (val) => _description = val,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Project', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardFill,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: widget.projects.any((p) => p.id == _projectId) ? _projectId : null,
                              isExpanded: true,
                              dropdownColor: AppColors.deepSurface,
                              hint: const Text('Select project', style: TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                              items: widget.projects.map((p) {
                                return DropdownMenuItem(
                                  value: p.id,
                                  child: Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textWhite),
                                  ),
                                );
                              }).toList(),
                              onChanged: isEdit ? null : (val) => setState(() => _projectId = val ?? ''),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Category', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardFill,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _category,
                              isExpanded: true,
                              dropdownColor: AppColors.deepSurface,
                              items: TaskCategoryTokens.categories.map((c) {
                                return DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    c,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textWhite),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _category = val ?? 'General'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomDateInput(
                      label: 'Due date',
                      selectedDate: _dueDate,
                      onDateSelected: (date) => setState(() => _dueDate = date),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Due time', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 5),
                        InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _dueTime,
                              builder: (context, child) => Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 360),
                                  child: child,
                                ),
                              ),
                            );
                            if (picked != null) setState(() => _dueTime = picked);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8.5),
                            decoration: BoxDecoration(
                              color: AppColors.cardFill,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: AppColors.border, width: 1.2),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_dueTime.hour.toString().padLeft(2, '0')}:${_dueTime.minute.toString().padLeft(2, '0')}',
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.textWhite),
                                ),
                                const Icon(LucideIcons.clock, size: 14, color: AppColors.textMuted),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isEdit) ...[
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Status', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.cardFill,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border, width: 1.2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _status,
                          isExpanded: true,
                          dropdownColor: AppColors.deepSurface,
                          items: const [
                            DropdownMenuItem(value: 'Todo', child: Text('Todo', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                            DropdownMenuItem(value: 'Doing', child: Text('Doing', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                            DropdownMenuItem(value: 'Done', child: Text('Done', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                          ],
                          onChanged: (val) => setState(() => _status = val ?? 'Todo'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(LucideIcons.repeat, size: 11, color: AppColors.textMuted),
                            SizedBox(width: 4),
                            Text('Repeat', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardFill,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _recurrence,
                              isExpanded: true,
                              dropdownColor: AppColors.deepSurface,
                              items: const [
                                DropdownMenuItem(value: 'None', child: Text('Does not repeat', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                                DropdownMenuItem(value: 'Daily', child: Text('Daily (7 tasks)', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                                DropdownMenuItem(value: 'Weekly', child: Text('Weekly (4 tasks)', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                              ],
                              onChanged: (val) => setState(() => _recurrence = val ?? 'None'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Remind me', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardFill,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _reminder,
                              isExpanded: true,
                              dropdownColor: AppColors.deepSurface,
                              items: const [
                                DropdownMenuItem(value: '', child: Text('No reminder', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                                DropdownMenuItem(value: '5 Minutes', child: Text('5 Min before', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                                DropdownMenuItem(value: '10 Minutes', child: Text('10 Min before', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                                DropdownMenuItem(value: '30 Minutes', child: Text('30 Min before', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                                DropdownMenuItem(value: '1 Hour', child: Text('1 Hour before', style: TextStyle(fontSize: 12, color: AppColors.textWhite))),
                              ],
                              onChanged: (val) => setState(() => _reminder = val ?? ''),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
              ],
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel', style: TextStyle(color: AppColors.textPrimary)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.deepSurface,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isSaving
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(isEdit ? 'Save Changes' : 'Create Task', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}