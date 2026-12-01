import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/glass.dart';
import '../core/theme.dart';
import 'projection_store.dart';

const _pills = [
  ('Bear', ScenarioPreset.bear, EW.cError),
  ('Base', ScenarioPreset.base, Color(0xFFCEB8F6)),
  ('Bull', ScenarioPreset.bull, EW.cSuccess),
  ('Custom', ScenarioPreset.custom, Color(0xFFA79FC2)),
];

class ScenarioPills extends StatelessWidget {
  const ScenarioPills({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProjectionStore>();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, value, color) in _pills)
          GlassPill(
            active: store.activeScenario == value,
            activeColor: color,
            onTap: () => store.setActiveScenario(value),
            child: Text(
              label,
              style: EW.t(
                12,
                weight: store.activeScenario == value ? FontWeight.w600 : FontWeight.w500,
                // Every scenario colour is light on this theme, so the active
                // label is dark.
                color: store.activeScenario == value ? EW.primaryFg : EW.fg2,
              ),
            ),
          ),
      ],
    );
  }
}
