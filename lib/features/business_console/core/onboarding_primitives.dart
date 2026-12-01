import 'package:flutter/material.dart';
import 'glass.dart';
import 'theme.dart';

/// Port of `components/onboarding/primitives.tsx`.

class OBProgressBar extends StatelessWidget {
  const OBProgressBar({super.key, required this.step, required this.total});
  final int step, total;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 2,
                  decoration: BoxDecoration(
                    color: i < step ? EW.primary : EW.hair,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              if (i < total - 1) const SizedBox(width: 6),
            ],
          ],
        ),
      );
}

class OBStepHeader extends StatelessWidget {
  const OBStepHeader({
    super.key,
    required this.currentStep,
    required this.of,
    required this.title,
    required this.sub,
  });
  final int currentStep, of;
  final String title, sub;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: EW.primary),
                  child: Text('$currentStep',
                      style: EW.t(12, weight: FontWeight.w800, color: EW.primaryFg)),
                ),
                const SizedBox(width: 8),
                Text('STEP $currentStep OF $of',
                    style: EW.t(12, color: EW.fgMuted, letterSpacing: 1.8)),
              ],
            ),
            const SizedBox(height: 6),
            Text(title, style: EW.t(24, weight: FontWeight.w800, letterSpacing: -0.4)),
            const SizedBox(height: 4),
            Text(sub, style: EW.t(14, color: EW.fgMuted)),
          ],
        ),
      );
}

/// Labelled slider with an inline-editable value (click, type, blur to commit).
class OBSlider extends StatefulWidget {
  const OBSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.format,
    required this.onChanged,
    this.parse,
    this.disabled = false,
    this.hint,
  });
  final String label;
  final double value, min, max, step;
  final String Function(double) format;
  final double Function(String)? parse;
  final void Function(double) onChanged;
  final bool disabled;
  final String? hint;

  @override
  State<OBSlider> createState() => _OBSliderState();
}

class _OBSliderState extends State<OBSlider> {
  late final TextEditingController _c;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.format(widget.value));
    _focus.addListener(() {
      if (_focus.hasFocus) {
        _c.text = widget.format(widget.value);
        _c.selection = TextSelection(baseOffset: 0, extentOffset: _c.text.length);
      } else {
        _commit();
      }
    });
  }

  @override
  void didUpdateWidget(covariant OBSlider old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _c.text = widget.format(widget.value);
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit() {
    final cleaned = _c.text.replaceAll(RegExp(r'[^0-9.\-]'), '');
    final parsed = widget.parse != null ? widget.parse!(_c.text) : double.tryParse(cleaned);
    if (parsed != null && !parsed.isNaN) {
      widget.onChanged(parsed.clamp(widget.min, widget.max).toDouble());
    }
    _c.text = widget.format(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final divisions = ((widget.max - widget.min) / widget.step).round();
    return Opacity(
      opacity: widget.disabled ? 0.3 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.hint != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(widget.hint!, style: EW.t(12, color: EW.fgMuted)),
              ),
            if (widget.label.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EW.t(14, weight: FontWeight.w600, color: EW.fgMuted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (widget.disabled)
                      Text('—', style: EW.t(14, weight: FontWeight.w700, color: EW.fgMuted))
                    else
                      SizedBox(
                        width: 112,
                        child: TextField(
                          controller: _c,
                          focusNode: _focus,
                          textAlign: TextAlign.right,
                          style: EW.t(14, weight: FontWeight.w700, color: EW.primary),
                          cursorColor: EW.primary,
                          onSubmitted: (_) => _focus.unfocus(),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 2),
                            enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: EW.o(EW.primary, 0.3))),
                            focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: EW.primary)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            EWSliderTrack(
              value: widget.value,
              min: widget.min,
              max: widget.max,
              divisions: divisions,
              onChanged: widget.disabled ? null : widget.onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// Styled `input[type=range]` — flat 4px track, 14px lavender thumb.
class EWSliderTrack extends StatelessWidget {
  const EWSliderTrack({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });
  final double value, min, max;
  final int? divisions;
  final void Function(double)? onChanged;

  @override
  Widget build(BuildContext context) => SliderTheme(
        data: SliderThemeData(
          trackHeight: 4,
          activeTrackColor: EW.w(0.14),
          inactiveTrackColor: EW.w(0.14),
          disabledActiveTrackColor: EW.w(0.14),
          disabledInactiveTrackColor: EW.w(0.14),
          thumbColor: EW.primary,
          disabledThumbColor: EW.primary,
          overlayColor: EW.o(EW.primary, 0.16),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7, elevation: 0, pressedElevation: 0),
          trackShape: const RoundedRectSliderTrackShape(),
          showValueIndicator: ShowValueIndicator.never,
        ),
        child: SizedBox(
          height: 20,
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: (divisions != null && divisions! > 0) ? divisions : null,
            onChanged: onChanged,
          ),
        ),
      );
}

class OBToggle extends StatelessWidget {
  const OBToggle({super.key, required this.label, required this.on, required this.toggle});
  final String label;
  final bool on;
  final VoidCallback toggle;

  @override
  Widget build(BuildContext context) => Hoverable(
        onTap: toggle,
        builder: (_, __) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: on ? EW.o(EW.primary, 0.10) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: on ? EW.primary : EW.hair),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: on ? EW.primary : EW.hair),
              ),
              const SizedBox(width: 6),
              Text(label,
                  style: EW.t(12, weight: FontWeight.w600, color: on ? EW.primary : EW.fgMuted)),
            ],
          ),
        ),
      );
}

class OBTip extends StatelessWidget {
  const OBTip({super.key, required this.text, this.small = false});
  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.only(top: small ? 12 : 20),
        padding: small
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: EW.o(EW.primary, 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EW.o(EW.primary, 0.20)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: small ? 1 : 2),
              child: Icon(Icons.lightbulb_outline, size: small ? 11 : 13, color: EW.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: EW.t(small ? 11 : 12, color: EW.fgMuted, height: 1.6)),
            ),
          ],
        ),
      );
}

class OBNavRow extends StatelessWidget {
  const OBNavRow({
    super.key,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
    this.nextDisabled = false,
  });
  final VoidCallback onBack, onNext;
  final String nextLabel;
  final bool nextDisabled;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlineNavButton(label: '← Back', onTap: onBack),
            Hoverable(
              onTap: nextDisabled ? null : onNext,
              builder: (_, h) => AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: nextDisabled ? 0.5 : (h ? 0.85 : 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: EW.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(nextLabel,
                      style: EW.t(14, weight: FontWeight.w600, color: EW.primaryFg)),
                ),
              ),
            ),
          ],
        ),
      );
}

/// `bg-transparent border border-hair text-muted-foreground rounded-lg` button.
class OutlineNavButton extends StatelessWidget {
  const OutlineNavButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Hoverable(
        onTap: onTap,
        builder: (_, h) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: h ? EW.fgMuted : EW.hair),
          ),
          child: Text(label,
              style: EW.t(14, weight: FontWeight.w500, color: h ? EW.fg : EW.fgMuted)),
        ),
      );
}
