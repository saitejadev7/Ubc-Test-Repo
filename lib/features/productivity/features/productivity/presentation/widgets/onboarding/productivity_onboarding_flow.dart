import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/custom_text_input.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../data/models/persona_payload.dart';
import '../../../data/services/productivity_api_service.dart';

class _WorkStyleQuestion {
  final String question;
  final List<String> options;

  const _WorkStyleQuestion({required this.question, required this.options});
}

const List<_WorkStyleQuestion> kWorkStyleQuestions = [
  _WorkStyleQuestion(
    question: 'How do you prefer to structure your work?',
    options: [
      'Highly structured with detailed schedules',
      'Moderately structured with some flexibility',
      'Very flexible, I adapt as I go',
      'No preference',
    ],
  ),
  _WorkStyleQuestion(
    question: 'When are you most productive?',
    options: [
      'Early morning (5-9 AM)',
      'Late morning (9-12 PM)',
      'Early afternoon (12-3 PM)',
      'Late afternoon/evening (3+ PM)',
    ],
  ),
  _WorkStyleQuestion(
    question: 'How do you prefer to break down your work?',
    options: [
      'Many small tasks (15-30 min each)',
      'Medium tasks (30-60 min each)',
      'Few large tasks (1-2 hours each)',
      'Very large projects (multiple hours)',
    ],
  ),
  _WorkStyleQuestion(
    question: 'How far in advance do you like to plan?',
    options: [
      'I plan daily',
      'I plan weekly',
      'I plan monthly or longer',
      "I don't plan much in advance",
    ],
  ),
  _WorkStyleQuestion(
    question: 'What motivates you most?',
    options: [
      'Seeing progress and checking off tasks',
      'Meeting deadlines and targets',
      'Working with others and collaboration',
      'Personal growth and learning',
    ],
  ),
  _WorkStyleQuestion(
    question: 'How do you prefer to work?',
    options: [
      'Alone with minimal interruptions',
      'With a team and regular interactions',
      'A mix of solo and collaborative work',
      'Depends on the task',
    ],
  ),
  _WorkStyleQuestion(
    question: 'How often do you take breaks?',
    options: [
      'Frequent short breaks (every 15-20 min)',
      'Regular breaks (every 45-60 min)',
      'Occasional breaks (every 2+ hours)',
      "I work until I'm done, then break",
    ],
  ),
  _WorkStyleQuestion(
    question: "What's your approach to handling multiple deadlines?",
    options: [
      'I tackle them one at a time',
      'I work on multiple in parallel',
      'I prioritize the most important first',
      'I handle them as they come',
    ],
  ),
  _WorkStyleQuestion(
    question: 'How important is work-life balance to you?',
    options: [
      'Very important, strict boundaries',
      'Moderately important, some flexibility',
      'Less important, work comes first',
      'I integrate work and life seamlessly',
    ],
  ),
  _WorkStyleQuestion(
    question: "What's your learning style?",
    options: [
      'I learn by doing and experimenting',
      'I prefer to understand theory first',
      'I learn best through examples',
      'I learn through discussion and explanation',
    ],
  ),
];

const List<String> kOccupations = [
  'Student', 'Engineer', 'Designer', 'Manager',
  'Founder', 'Researcher', 'Analyst', 'Other',
];

const List<String> kTransportMethods = [
  'Public transport', 'Car', 'Cycling', 'Walking', 'I work from home',
];

const List<String> kBeverageOptions = [
  'Coffee (1-2 daily)', 'Coffee (3+ daily)', 'Energy drinks on deadlines',
  'Tea', 'Mostly water', 'No caffeine',
];

const List<String> kMealOptions = [
  'Regular meals', 'I skip meals when busy', 'I snack while working',
  'I eat at my desk', 'I take a proper lunch break',
];

const List<String> kExerciseOptions = [
  'Daily', 'A few times a week', 'Occasionally', 'Rarely',
];

const List<String> kBoundaryOptions = [
  'I stop at a set time', 'I often work late', 'I work weekends',
  'I check messages after hours', 'I protect my evenings',
];

const List<String> kBlockerOptions = [
  'Phone / notifications', 'Social media', 'Email', 'Meetings',
  'Noisy environment', 'Task switching',
];

const List<String> kAspirationOptions = [
  'Disciplined', 'Financially secure', 'Knowledgeable',
  'Independent', 'Balanced', 'Creative',
];

class ProductivityOnboardingFlow extends StatefulWidget {
  final VoidCallback onComplete;
  final VoidCallback? onBack;

  const ProductivityOnboardingFlow({
    super.key,
    required this.onComplete,
    this.onBack,
  });

  @override
  State<ProductivityOnboardingFlow> createState() => _ProductivityOnboardingFlowState();
}

class _ProductivityOnboardingFlowState extends State<ProductivityOnboardingFlow> {
  int _step = 1;
  static const int _totalSteps = 5;

  String _name = '';
  String _occupation = '';
  String _mainTask = '';

  String _bedTime = '23:00';
  String _wakeTime = '07:00';
  String _transportMethod = '';

  final Map<int, String> _answers = {};

  final Set<String> _beverages = {};
  final Set<String> _meals = {};
  final Set<String> _exercise = {};
  final Set<String> _boundaries = {};
  final Set<String> _blockers = {};
  final Set<String> _aspirations = {};

  bool _seedDemo = true;
  bool _isSubmitting = false;
  String? _submitError;
  final ProductivityApiService _api = ProductivityApiService();

  String _calculateSleepDuration(String bed, String wake) {
    try {
      final bParts = bed.split(':').map(int.parse).toList();
      final wParts = wake.split(':').map(int.parse).toList();
      var minutes = (wParts[0] * 60 + wParts[1]) - (bParts[0] * 60 + bParts[1]);
      if (minutes <= 0) minutes += 24 * 60;
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return m == 0 ? '$h hours' : '$h hours $m minutes';
    } catch (_) {
      return '—';
    }
  }

  bool _isSleepDurationShort(String bed, String wake) {
    try {
      final bParts = bed.split(':').map(int.parse).toList();
      final wParts = wake.split(':').map(int.parse).toList();
      var minutes = (wParts[0] * 60 + wParts[1]) - (bParts[0] * 60 + bParts[1]);
      if (minutes <= 0) minutes += 24 * 60;
      return minutes < (7 * 60);
    } catch (_) {
      return false;
    }
  }

  PersonaPayload _buildPayload() {
    final workStyleAnswers = <String, dynamic>{};
    _answers.forEach((index, ans) {
      if (index >= 0 && index < kWorkStyleQuestions.length) {
        workStyleAnswers['${index + 1}'] = {
          'question': kWorkStyleQuestions[index].question,
          'answer': ans,
        };
      }
    });

    final preferences = <String, dynamic>{};
    if (_beverages.isNotEmpty) preferences['beverage_habits'] = _beverages.toList();
    if (_meals.isNotEmpty) preferences['food_preferences'] = _meals.toList();
    if (_exercise.isNotEmpty) preferences['exercise_habits'] = _exercise.toList();
    if (_aspirations.isNotEmpty) preferences['personal_aspirations'] = _aspirations.toList();

    final habits = <String, dynamic>{};
    if (_boundaries.isNotEmpty) habits['work_boundaries'] = _boundaries.toList();
    if (_blockers.isNotEmpty) habits['focus_blockers'] = _blockers.toList();

    return PersonaPayload(
      name: _name.trim().isNotEmpty ? _name.trim() : null,
      occupation: _occupation.isNotEmpty ? _occupation : null,
      mainTask: _mainTask.trim().isNotEmpty ? _mainTask.trim() : null,
      bedTime: _bedTime,
      wakeTime: _wakeTime,
      transportMethod: _transportMethod.isNotEmpty ? _transportMethod : null,
      workStyleAnswers: workStyleAnswers.isNotEmpty ? workStyleAnswers : null,
      preferences: preferences.isNotEmpty ? preferences : null,
      habits: habits.isNotEmpty ? habits : null,
    );
  }

  Future<void> _handleComplete() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      await _api.savePersona(_buildPayload());
      if (_seedDemo) {
        try {
          await _api.loadDemoProductivityData();
        } catch (_) {}
      }
      if (mounted) widget.onComplete();
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitError = "Couldn't reach the server. Retry, or skip to continue without saving your profile.";
          _isSubmitting = false;
        });
      }
    }
  }

  bool get _isNextDisabled {
    if (_step == 1) return _name.trim().isEmpty || _occupation.isEmpty;
    if (_step == 2) return _bedTime.isEmpty || _wakeTime.isEmpty;
    if (_step == _totalSteps) return _isSubmitting;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepProgressBar(step: _step, total: _totalSteps),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_step == 1) _buildStep1(),
                      if (_step == 2) _buildStep2(),
                      if (_step == 3) _buildStep3(),
                      if (_step == 4) _buildStep4(),
                      if (_step == 5) _buildStep5(),
                    ],
                  ),
                ),
              ),
              if (_step == 1 && (_name.trim().isEmpty || _occupation.isEmpty)) ...[
                const SizedBox(height: 8),
                Text(
                  _name.trim().isEmpty
                      ? "Enter a name so Elly knows who it's talking to."
                      : "Pick what best describes you to continue.",
                  style: TextStyle(fontSize: 11.5, color: AppColors.warning.withOpacity(0.9)),
                ),
              ],
              if (_step == _totalSteps && _submitError != null) ...[
                const SizedBox(height: 10),
                Text(_submitError!, style: const TextStyle(fontSize: 11.5, color: AppColors.error)),
                const SizedBox(height: 4),
                InkWell(
                  onTap: widget.onComplete,
                  child: const Text('Skip and continue anyway', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, decoration: TextDecoration.underline)),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_step > 1)
                    OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.textMuted,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Back'),
                    )
                  else if (widget.onBack != null)
                    OutlinedButton(
                      onPressed: widget.onBack,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.textMuted,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Cancel'),
                    )
                  else
                    const SizedBox.shrink(),

                  ElevatedButton(
                    onPressed: _isNextDisabled
                        ? null
                        : () {
                            if (_step == _totalSteps) {
                              _handleComplete();
                            } else {
                              setState(() => _step++);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.deepSurface,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.deepSurface))
                        : Text(
                            _step == _totalSteps ? 'Finish' : 'Continue →',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader(
          step: 1,
          total: _totalSteps,
          title: 'Tell Elly about you',
          subtitle: 'Used to tailor coaching to your situation, not just your task counts.',
        ),
        const SizedBox(height: 16),
        CustomTextInput(
          label: 'What should Elly call you?',
          placeholder: 'e.g. Jackson',
          value: _name,
          onChanged: (v) => setState(() => _name = v),
        ),
        const SizedBox(height: 14),
        _ChoiceGrid(
          label: 'What best describes you?',
          options: kOccupations,
          selected: _occupation,
          columns: 4,
          onSelect: (v) => setState(() => _occupation = v),
        ),
        const SizedBox(height: 14),
        CustomTextInput(
          label: 'What takes up most of your time?',
          placeholder: 'e.g. studying, client work, writing code',
          value: _mainTask,
          onChanged: (v) => setState(() => _mainTask = v),
        ),
        const SizedBox(height: 14),
        const _TipBanner(
          text: 'Elly references this directly — a student gets advice about lectures and commuting, a founder gets advice about deep work and meetings.',
        ),
      ],
    );
  }

  Widget _buildStep2() {
    final sleepDur = _calculateSleepDuration(_bedTime, _wakeTime);
    final isShort = _isSleepDurationShort(_bedTime, _wakeTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader(
          step: 2,
          total: _totalSteps,
          title: 'Your daily rhythm',
          subtitle: 'Sleep and commute shape when Elly suggests you tackle hard work.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _TimePickerField(
                label: 'Bed time',
                value: _bedTime,
                onChanged: (v) => setState(() => _bedTime = v),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _TimePickerField(
                label: 'Wake up time',
                value: _wakeTime,
                onChanged: (v) => setState(() => _wakeTime = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            children: [
              const TextSpan(text: "That's "),
              TextSpan(
                text: sleepDur,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isShort ? AppColors.warning : AppColors.primary,
                ),
              ),
              const TextSpan(text: ' a night.'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _ChoiceGrid(
          label: 'How do you usually get to work or study?',
          options: kTransportMethods,
          selected: _transportMethod,
          columns: 3,
          onSelect: (v) => setState(() => _transportMethod = v),
        ),
        const SizedBox(height: 14),
        const _TipBanner(
          text: 'Elly uses your sleep window exactly as entered — it never guesses your rest from task activity.',
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepHeader(
          step: 3,
          total: _totalSteps,
          title: 'How you work',
          subtitle: 'Ten quick questions — ${_answers.length} of ${kWorkStyleQuestions.length} answered. Skip any that don’t fit.',
        ),
        const SizedBox(height: 16),
        ...kWorkStyleQuestions.asMap().entries.map((entry) {
          final idx = entry.key;
          final q = entry.value;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: _ChoiceGrid(
              label: '${idx + 1}. ${q.question}',
              options: q.options,
              selected: _answers[idx] ?? '',
              columns: 2,
              onSelect: (v) {
                setState(() {
                  if (_answers[idx] == v) {
                    _answers.remove(idx);
                  } else {
                    _answers[idx] = v;
                  }
                });
              },
            ),
          );
        }),
        const _TipBanner(
          text: 'Answer what you can — Elly only mentions the ones you fill in.',
        ),
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader(
          step: 4,
          total: _totalSteps,
          title: 'Habits and boundaries',
          subtitle: 'The honest answers are the useful ones. Pick as many as apply.',
        ),
        const SizedBox(height: 16),
        _MultiChoiceGrid(
          label: 'What do you drink through the day?',
          options: kBeverageOptions,
          selected: _beverages,
          columns: 2,
          onToggle: (v) => setState(() => _beverages.contains(v) ? _beverages.remove(v) : _beverages.add(v)),
        ),
        const SizedBox(height: 14),
        _MultiChoiceGrid(
          label: 'How do meals fit around your work?',
          options: kMealOptions,
          selected: _meals,
          columns: 2,
          onToggle: (v) => setState(() => _meals.contains(v) ? _meals.remove(v) : _meals.add(v)),
        ),
        const SizedBox(height: 14),
        _MultiChoiceGrid(
          label: 'How often do you exercise?',
          options: kExerciseOptions,
          selected: _exercise,
          columns: 4,
          onToggle: (v) => setState(() => _exercise.contains(v) ? _exercise.remove(v) : _exercise.add(v)),
        ),
        const SizedBox(height: 14),
        _MultiChoiceGrid(
          label: 'Where do your work boundaries sit?',
          options: kBoundaryOptions,
          selected: _boundaries,
          columns: 2,
          onToggle: (v) => setState(() => _boundaries.contains(v) ? _boundaries.remove(v) : _boundaries.add(v)),
        ),
        const SizedBox(height: 14),
        _MultiChoiceGrid(
          label: 'What most often breaks your focus?',
          options: kBlockerOptions,
          selected: _blockers,
          columns: 3,
          onToggle: (v) => setState(() => _blockers.contains(v) ? _blockers.remove(v) : _blockers.add(v)),
        ),
        const SizedBox(height: 14),
        _MultiChoiceGrid(
          label: 'What are you working towards?',
          options: kAspirationOptions,
          selected: _aspirations,
          columns: 3,
          onToggle: (v) => setState(() => _aspirations.contains(v) ? _aspirations.remove(v) : _aspirations.add(v)),
        ),
        const SizedBox(height: 14),
        const _TipBanner(
          text: 'Caffeine and meal habits are what Elly leans on when you ask about burnout or energy crashes.',
        ),
      ],
    );
  }

  Widget _buildStep5() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StepHeader(
          step: 5,
          total: _totalSteps,
          title: 'How would you like to begin?',
          subtitle: 'You can add or clear data at any time.',
        ),
        const SizedBox(height: 16),
        _DataCard(
          title: 'Start with demo data',
          subtitle: 'Seeds a sample project with two weeks of tasks so charts and insights have something to show straight away.',
          isSelected: _seedDemo,
          onTap: () => setState(() => _seedDemo = true),
        ),
        const SizedBox(height: 10),
        _DataCard(
          title: 'Start empty',
          subtitle: 'Begin with a clean slate and add your own projects and tasks.',
          isSelected: !_seedDemo,
          onTap: () => setState(() => _seedDemo = false),
        ),
        const SizedBox(height: 14),
        const _TipBanner(
          text: 'Demo data is a single project named “Demo Workload” — delete it whenever you like.',
        ),
      ],
    );
  }
}

class _StepProgressBar extends StatelessWidget {
  final int step;
  final int total;

  const _StepProgressBar({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i < step;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i < total - 1 ? 6.0 : 0.0),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.cardFill,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final int step;
  final int total;
  final String title;
  final String subtitle;

  const _StepHeader({
    required this.step,
    required this.total,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STEP $step OF $total',
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
        ),
      ],
    );
  }
}

class _TipBanner extends StatelessWidget {
  final String text;

  const _TipBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.sparkles, size: 13, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const _TimePickerField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 5),
        InkWell(
          onTap: () async {
            final parts = value.split(':').map(int.tryParse).toList();
            final initial = TimeOfDay(hour: parts[0] ?? 9, minute: parts[1] ?? 0);
            final picked = await showTimePicker(context: context, initialTime: initial);
            if (picked != null) {
              final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
              onChanged(formatted);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.cardFill,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(value, style: const TextStyle(fontSize: 13, color: Colors.white)),
                const Icon(LucideIcons.clock, size: 14, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceGrid extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;
  final int columns;

  const _ChoiceGrid({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.columns = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options.map((opt) {
            final isSelected = opt == selected;
            return InkWell(
              onTap: () => onSelect(opt),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withOpacity(0.12) : AppColors.cardFill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  opt,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _MultiChoiceGrid extends StatelessWidget {
  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final int columns;

  const _MultiChoiceGrid({
    required this.label,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.columns = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options.map((opt) {
            final isSelected = selected.contains(opt);
            return InkWell(
              onTap: () => onToggle(opt),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withOpacity(0.12) : AppColors.cardFill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  opt,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _DataCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _DataCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.10) : AppColors.cardFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primary : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}