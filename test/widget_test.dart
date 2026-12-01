// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:elly_business_console/core/config/backend_url.dart';
import 'package:elly_business_console/core/constants/elly_data.dart';
import 'package:elly_business_console/features/business_console/business_console_entry.dart';
import 'package:elly_business_console/features/business_console/core/profile_presets.dart';
import 'package:elly_business_console/features/business_console/f1/onboarding_flow.dart';
import 'package:elly_business_console/features/business_console/f1/projection_store.dart';
import 'package:elly_business_console/main.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Elly app renders splash title', (WidgetTester tester) async {
    await tester.pumpWidget(const EllyApp());
    expect(find.text('Elly'), findsOneWidget);
  });

  test('Workspace modules map all 7 integrated features locally without external links', () {
    final modules = {for (final m in EllyData.workspaceModules) m.label: m};

    expect(modules['Financial Center']?.feature, LocalFeature.financialCenter);
    expect(modules['Financial Center']?.link, isEmpty);

    expect(modules['Personal Finance']?.feature, LocalFeature.personalFinance);
    expect(modules['Personal Finance']?.link, isEmpty);

    expect(modules['Investments']?.feature, LocalFeature.investments);
    expect(modules['Investments']?.link, isEmpty);

    expect(modules['Revenue Tracking']?.feature, LocalFeature.revenueTracking);
    expect(modules['Revenue Tracking']?.link, isEmpty);

    expect(modules['Market Research']?.feature, LocalFeature.marketResearch);
    expect(modules['Market Research']?.link, isEmpty);

    expect(modules['Productivity']?.feature, LocalFeature.productivity);
    expect(modules['Productivity']?.link, isEmpty);

    expect(modules['Universal Generator']?.feature, LocalFeature.universalGenerator);
    expect(modules['Universal Generator']?.link, isEmpty);
  });

  test('resolveBackendUrl handles Codespaces, local web, Android, and desktop', () {
    expect(
      resolveBackendUrl(
        8004,
        isWebOverride: true,
        baseUri: Uri.parse('https://organic-barnacle-8080.app.github.dev/'),
      ),
      'https://organic-barnacle-8004.app.github.dev',
    );
    expect(
      resolveBackendUrl(
        8001,
        isWebOverride: true,
        baseUri: Uri.parse('https://organic-barnacle-8080.app.github.dev/'),
      ),
      'https://organic-barnacle-8001.app.github.dev',
    );
    expect(
      resolveBackendUrl(
        5000,
        isWebOverride: true,
        baseUri: Uri.parse('http://localhost:8080/'),
      ),
      'http://localhost:5000',
    );
    expect(
      resolveBackendUrl(
        8002,
        isWebOverride: false,
        platformOverride: TargetPlatform.android,
      ),
      'http://10.0.2.2:8002',
    );
    expect(
      resolveBackendUrl(
        8003,
        isWebOverride: false,
        platformOverride: TargetPlatform.linux,
      ),
      'http://localhost:8003',
    );
  });

  testWidgets(
      'Business Console F1-F4 entries constrain to 440px mobile frame on wide screens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final entries = <(String, Widget)>[
      ('Financial Center', const FinancialCenterEntry()),
      ('Personal Finance', const PersonalFinanceEntry()),
      ('Investments', const InvestmentsEntry()),
      ('Revenue Tracking', const RevenueTrackingEntry()),
    ];

    for (final (label, widget) in entries) {
      await tester.pumpWidget(MaterialApp(home: widget));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text(label), findsAtLeastNWidgets(1));
      final scaffoldSize = tester.getSize(find.byType(Scaffold).last);
      expect(scaffoldSize.width, 438.0); // 440px frame minus 1px vertical borders
      expect(tester.takeException(), isNull);
    }
  });

  test('ImportedFinancialSummary extracts forecast defaults from backend payload', () {
    final summary = ImportedFinancialSummary.fromPayload({
      'file_name': 'sample.xlsx',
      'document_type': 'financial_statement_timeseries',
      'row_count': 3,
      'columns_detected': ['date', 'revenue', 'expenses'],
      'preview_rows': [
        {'date': '2025-01-01', 'revenue': 10000.0, 'expenses': 2500.0},
      ],
      'model_ready': {
        'forecasting': [
          {'ds': '2025-01-01', 'revenue': 10000.0, 'expenses': 2500.0},
          {'ds': '2025-02-01', 'revenue': 11000.0, 'expenses': 2750.0},
          {'ds': '2025-03-01', 'revenue': 12100.0, 'expenses': 3025.0},
        ],
      },
      'warnings': <String>[],
    });

    expect(summary.startingRevenue, 12100.0);
    expect(summary.growthRatePercent, closeTo(10.0, 0.01));
    expect(summary.expenseRatioPercent, closeTo(25.0, 0.01));
    expect(summary.forecastMonths, 3);
  });

  testWidgets('Onboarding Step 1 shows working upload prompt and Skip advances to Step 2',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProjectionStore(),
        child: MaterialApp(
          home: Scaffold(
            body: OnboardingFlow(
              initialValues: defaultPreset,
              onComplete: () {},
              onBack: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Import Financial Data'), findsOneWidget);
    expect(find.text('Click to browse & upload file'), findsOneWidget);
    expect(find.text('Skip importing data'), findsOneWidget);

    await tester.ensureVisible(find.text('Skip importing data'));
    await tester.tap(find.text('Skip importing data'));
    await tester.pumpAndSettle();

    expect(find.text('Revenue & Growth'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
