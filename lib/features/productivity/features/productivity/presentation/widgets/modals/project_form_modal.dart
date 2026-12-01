import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/date_helpers.dart';
import '../../../../../core/widgets/custom_date_time_input.dart';
import '../../../../../core/widgets/custom_text_input.dart';
import '../../../../../core/widgets/keyboard_safe_dialog.dart';
import '../../../data/models/productivity_project.dart';

class ProjectFormModal extends StatefulWidget {
  final ProductivityProject? project;
  final Future<void> Function({required String name, String? description, String? dueDate}) onSubmit;

  const ProjectFormModal({
    super.key,
    this.project,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    ProductivityProject? project,
    required Future<void> Function({required String name, String? description, String? dueDate}) onSubmit,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (ctx) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 370),
          child: ProjectFormModal(project: project, onSubmit: onSubmit),
        ),
      ),
    );
  }

  @override
  State<ProjectFormModal> createState() => _ProjectFormModalState();
}

class _ProjectFormModalState extends State<ProjectFormModal> {
  late String _name;
  late String _description;
  DateTime? _dueDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _name = widget.project?.name ?? '';
    _description = widget.project?.description ?? '';
    _dueDate = DateHelpers.parseApiDate(widget.project?.dueDate);
  }

  Future<void> _handleSave() async {
    if (_name.trim().isEmpty) {
      setState(() => _errorMessage = 'Project name is required');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final formattedDue = _dueDate != null
          ? DateHelpers.combineDateTime(DateHelpers.toDateInputValue(_dueDate!), '17:00')
          : null;

      await widget.onSubmit(
        name: _name.trim(),
        description: _description.trim().isEmpty ? null : _description.trim(),
        dueDate: formattedDue,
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
    final isEdit = widget.project != null;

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
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Project' : 'New Project',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextInput(
                label: 'Project name',
                placeholder: 'e.g. Q3 Product Launch',
                value: _name,
                autoFocus: true,
                onChanged: (val) => _name = val,
              ),
              const SizedBox(height: 14),
              CustomTextInput(
                label: 'Description (optional)',
                placeholder: 'What this project covers…',
                value: _description,
                maxLines: 3,
                onChanged: (val) => _description = val,
              ),
              const SizedBox(height: 14),
              CustomDateInput(
                label: 'Target date (optional)',
                selectedDate: _dueDate,
                onDateSelected: (date) => setState(() => _dueDate = date),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
              ],
              const SizedBox(height: 20),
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
                        : Text(isEdit ? 'Save Changes' : 'Create Project', style: const TextStyle(fontWeight: FontWeight.w700)),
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