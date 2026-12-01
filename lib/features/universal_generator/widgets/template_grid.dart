import 'package:flutter/material.dart';
import '../models/template_model.dart';
import '../theme/app_theme.dart';

/// Responsive grid of selectable template cards.
///
/// Mirrors the `.template-grid` and `.template-item` from the HTML.
class TemplateGrid extends StatelessWidget {
  final List<TemplateModel> templates;
  final Set<String> selectedFilenames;
  final ValueChanged<Set<String>> onSelectionChanged;
  

  const TemplateGrid({
    super.key,
    required this.templates,
    required this.selectedFilenames,
    required this.onSelectionChanged,
  });

  void _toggle(String filename) {
    final updated = Set<String>.from(selectedFilenames);
    if (updated.contains(filename)) {
      updated.remove(filename);
    } else {
      updated.add(filename);
    }
    onSelectionChanged(updated);
  }

  void _selectAll() {
    onSelectionChanged(templates.map((t) => t.filename).toSet());
  }

  void _deselectAll() {
    onSelectionChanged({});
  }

  @override
  Widget build(BuildContext context) {
    print("\n\nCreating grid of templates!!!"); 
    print("Templates found: $templates \n\n"); 

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls row
        Row(
          children: [
            _ControlButton(label: 'Select All', onTap: _selectAll),
            const SizedBox(width: 8),
            _ControlButton(label: 'Deselect All', onTap: _deselectAll),
            const Spacer(),
            Text(
              '${selectedFilenames.length} selected',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Template grid — responsive wrap
        LayoutBuilder(
          builder: (context, constraints) {
            const crossAxisCount = 2;
            final itemWidth =
                (constraints.maxWidth - 8) / crossAxisCount;

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: templates.map((template) {
                final isSelected =
                    selectedFilenames.contains(template.filename);
                return SizedBox(
                  width: itemWidth,
                  child: _TemplateItem(
                    template: template,
                    isSelected: isSelected,
                    onTap: () => _toggle(template.filename),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

/// Small bordered text button for Select All / Deselect All.
class _ControlButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _ControlButton({required this.label, required this.onTap});

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(
              color: _hovered ? AppColors.accent : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 11,
              color: _hovered ? AppColors.accentLight : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// A single selectable template card with animated border.
class _TemplateItem extends StatefulWidget {
  final TemplateModel template;
  final bool isSelected;
  final VoidCallback onTap;

  const _TemplateItem({
    required this.template,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_TemplateItem> createState() => _TemplateItemState();
}

class _TemplateItemState extends State<_TemplateItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: widget.isSelected
                  ? AppColors.accent
                  : _hovered
                      ? AppColors.borderHover
                      : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(8),
            color: widget.isSelected
                ? AppColors.accent.withValues(alpha: 0.08)
                : _hovered
                    ? AppColors.accent.withValues(alpha: 0.04)
                    : Colors.transparent,
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: AppColors.accentGlow,
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Custom checkbox
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? AppColors.accent
                      : Colors.transparent,
                  border: Border.all(
                    color: widget.isSelected
                        ? AppColors.accent
                        : AppColors.textMuted,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: widget.isSelected
                    ? const Center(
                        child: Text(
                          '✓',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.template.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
