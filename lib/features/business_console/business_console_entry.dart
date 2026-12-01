import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import 'core/nav_store.dart';
import 'core/profile_presets.dart';
import 'core/theme.dart';
import 'f1/onboarding_flow.dart';
import 'f1/projection_page.dart';
import 'f1/projection_store.dart';
import 'f2/personal_finance_page.dart';
import 'f3/investment_intelligence_page.dart';
import 'f4/revenue_tracking_page.dart';
import 'shell/console_ai_sidebar.dart';
import 'shell/profile_selector.dart';

const double _mobileFrameWidth = 440.0;

void _showAskEllySheet(
  BuildContext context, {
  required ConsoleTool tool,
}) {
  final screenHeight = MediaQuery.sizeOf(context).height;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: _mobileFrameWidth),
    builder: (_) => SafeArea(
      top: false,
      child: SizedBox(
        width: double.infinity,
        height: screenHeight * 0.84,
        child: ConsoleAISidebar(
          activeTool: tool,
          compact: true,
        ),
      ),
    ),
  );
}

/// Constrains all Business Console F1-F4 screens to the same 440px mobile
/// viewport frame used by Market Research, Productivity, and Universal Generator.
class _MobileConsoleFrame extends StatelessWidget {
  const _MobileConsoleFrame({required this.builder});

  final Widget Function(VoidCallback onGoBack) builder;

  @override
  Widget build(BuildContext context) {
    final outerNavigator = Navigator.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isWide = mediaQuery.size.width > _mobileFrameWidth;

    return Theme(
      data: EW.theme(),
      child: ColoredBox(
        color: Colors.black,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: _mobileFrameWidth),
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: EW.bgDeep,
              border: isWide
                  ? const Border.symmetric(
                      vertical: BorderSide(
                        color: AppColors.darkBorder,
                        width: 1,
                      ),
                    )
                  : null,
            ),
            child: ClipRect(
              child: MultiProvider(
                providers: [
                  ChangeNotifierProvider(create: (_) => NavStore()),
                  ChangeNotifierProvider(create: (_) => ProjectionStore()),
                ],
                child: LayoutBuilder(
                  builder: (ctx, constraints) => MediaQuery(
                    data: mediaQuery.copyWith(
                      size: Size(constraints.maxWidth, mediaQuery.size.height),
                    ),
                    child: ScaffoldMessenger(
                      child: Navigator(
                        onGenerateRoute: (_) => MaterialPageRoute<void>(
                          builder: (_) => builder(outerNavigator.pop),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsoleEntryScaffold extends StatelessWidget {
  const _ConsoleEntryScaffold({
    required this.title,
    required this.onGoBack,
    required this.child,
    this.trailing,
  });

  final String title;
  final VoidCallback onGoBack;
  final Widget child;
  final List<Widget>? trailing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EW.bgDeep,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: const BoxDecoration(
                color: EW.bgRaise,
                border: Border(bottom: BorderSide(color: EW.hair)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onGoBack,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: EW.fg,
                    ),
                    tooltip: 'Back to Workspace',
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      title,
                      style: EW.t(14, weight: FontWeight.w600, color: EW.fg),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...?trailing,
                ],
              ),
            ),
            Expanded(child: ClipRect(child: child)),
          ],
        ),
      ),
    );
  }
}

enum _FinancialOnboardStage { idle, profileSelector, onboardingFlow }

/// Entry screen for Feature 1 — Financial Center (Projections & Onboarding).
class FinancialCenterEntry extends StatelessWidget {
  const FinancialCenterEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return _MobileConsoleFrame(
      builder: (onGoBack) => _FinancialCenterView(onGoBack: onGoBack),
    );
  }
}

class _FinancialCenterView extends StatefulWidget {
  const _FinancialCenterView({required this.onGoBack});

  final VoidCallback onGoBack;

  @override
  State<_FinancialCenterView> createState() => _FinancialCenterViewState();
}

class _FinancialCenterViewState extends State<_FinancialCenterView> {
  late _FinancialOnboardStage _stage;
  ProfilePreset? _preset;

  @override
  void initState() {
    super.initState();
    final nav = context.read<NavStore>();
    _stage = nav.projectionOnboarded
        ? _FinancialOnboardStage.idle
        : _FinancialOnboardStage.profileSelector;
  }

  Widget _buildAccountTypeSelector(ProjectionStore proj) {
    final active = proj.accountType ?? AccountType.user;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final type in AccountType.values)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: InkWell(
              onTap: () => proj.setAccountType(type),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: active == type ? EW.brand : EW.surface2,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: active == type ? EW.brandHi : EW.hair,
                  ),
                ),
                child: Text(
                  type.name[0].toUpperCase() + type.name.substring(1),
                  style: EW.t(
                    10.5,
                    weight: FontWeight.w600,
                    color: active == type ? EW.fg : EW.fgMuted,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavStore>();
    final proj = context.watch<ProjectionStore>();

    late final Widget body;
    if (_stage == _FinancialOnboardStage.profileSelector) {
      body = ProfileSelector(
        accountType: proj.accountType ?? AccountType.user,
        onSelect: (id) => setState(() {
          _preset = profilePresets[id] ?? defaultPreset;
          _stage = _FinancialOnboardStage.onboardingFlow;
        }),
        onBack: widget.onGoBack,
      );
    } else if (_stage == _FinancialOnboardStage.onboardingFlow) {
      body = OnboardingFlow(
        initialValues: _preset ?? defaultPreset,
        onComplete: () {
          nav.setProjectionOnboarded(true);
          setState(() => _stage = _FinancialOnboardStage.idle);
        },
        onBack: () => setState(() {
          _preset = null;
          _stage = _FinancialOnboardStage.profileSelector;
        }),
      );
    } else {
      body = ProjectionPage(
        onAskElly: () => _showAskEllySheet(
          context,
          tool: ConsoleTool.projection,
        ),
        onReset: () {
          nav.setProjectionOnboarded(false);
          setState(() {
            _preset = null;
            _stage = _FinancialOnboardStage.profileSelector;
          });
        },
      );
    }

    return _ConsoleEntryScaffold(
      title: 'Financial Center',
      onGoBack: widget.onGoBack,
      trailing: _stage == _FinancialOnboardStage.profileSelector
          ? [_buildAccountTypeSelector(proj)]
          : null,
      child: body,
    );
  }
}

/// Entry screen for Feature 2 — Personal Financial Intelligence.
class PersonalFinanceEntry extends StatelessWidget {
  const PersonalFinanceEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return _MobileConsoleFrame(
      builder: (onGoBack) => _ConsoleEntryScaffold(
        title: 'Personal Finance',
        onGoBack: onGoBack,
        child: const PersonalFinancePage(),
      ),
    );
  }
}

/// Entry screen for Feature 3 — Investment Intelligence.
class InvestmentsEntry extends StatelessWidget {
  const InvestmentsEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return _MobileConsoleFrame(
      builder: (onGoBack) => _ConsoleEntryScaffold(
        title: 'Investments',
        onGoBack: onGoBack,
        child: const InvestmentIntelligencePage(),
      ),
    );
  }
}

/// Entry screen for Feature 4 — Revenue Tracking.
class RevenueTrackingEntry extends StatelessWidget {
  const RevenueTrackingEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return _MobileConsoleFrame(
      builder: (onGoBack) => Builder(
        builder: (innerContext) => _ConsoleEntryScaffold(
          title: 'Revenue Tracking',
          onGoBack: onGoBack,
          child: RevenueTrackingPage(
            onAskElly: () => _showAskEllySheet(
              innerContext,
              tool: ConsoleTool.revenue,
            ),
          ),
        ),
      ),
    );
  }
}
