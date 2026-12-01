import 'package:flutter/material.dart';
import '../core/glass.dart';
import '../core/theme.dart';
import '../f1/projection_store.dart';

class _Profile {
  const _Profile(this.id, this.label, this.description, this.icon,
      [this.highlights]);
  final String id, label, description;
  final IconData icon;
  final List<String>? highlights;
}

const _profiles = <AccountType, List<_Profile>>{
  AccountType.user: [
    _Profile(
      'personal-finance',
      'Personal Finance',
      'For individuals who want to forecast personal income, savings, and living expenses to project their financial future.',
      Icons.monetization_on_outlined,
      [
        'Monthly Income: \$6,000.00',
        'Monthly Growth Rate: 1.50%',
        'Forecast Period: 12 months'
      ],
    ),
    _Profile(
      'small-business',
      'Small Business',
      'For local or established businesses to model your cash flow, operating costs, and profit margins over time.',
      Icons.storefront_outlined,
      [
        'Monthly Revenue: \$20,000.00',
        'Monthly Growth Rate: 4.00%',
        'Monthly Payroll: \$8,000.00'
      ],
    ),
    _Profile(
      'freelancer',
      'Freelancer',
      'For handling project-based income to forecast future finance decisions, great for planning payment gaps and annual earning potential.',
      Icons.description_outlined,
      [
        'Monthly Revenue: \$3,500.00',
        'Monthly Growth Rate: 5.00%',
        'Forecast Period: 12 months'
      ],
    ),
    _Profile(
      'startup-founder',
      'Not Sure? Start Here',
      'Not sure which profile fits you – or want to explore how financial forecasting works?\nStart with a blank profile and set your own figures.',
      Icons.rocket_launch_outlined,
    ),
  ],
  AccountType.industry: [
    _Profile(
        'enterprise-analytics',
        'Enterprise Analytics',
        'Large-scale revenue modelling and operational KPI tracking.',
        Icons.desktop_windows_outlined),
    _Profile(
        'supply-chain',
        'Supply Chain',
        'Cost, logistics, and supplier forecasting across the chain.',
        Icons.hub_outlined),
    _Profile(
        'manufacturing',
        'Manufacturing',
        'Production capacity, COGS, and throughput optimisation.',
        Icons.factory_outlined),
    _Profile(
        'retail-operations',
        'Retail Operations',
        'Sales, inventory, and margin analysis for retail channels.',
        Icons.shopping_bag_outlined),
  ],
  AccountType.government: [
    _Profile(
        'municipal-budget',
        'Municipal Budget',
        'Plan and monitor council revenues, grants, and expenditure.',
        Icons.account_balance_outlined),
    _Profile(
        'public-infrastructure',
        'Public Infrastructure',
        'Capital project cost modelling and lifecycle forecasting.',
        Icons.bar_chart),
    _Profile(
        'policy-research',
        'Policy Research',
        'Scenario analysis to assess the financial impact of policy.',
        Icons.manage_search),
    _Profile(
        'defense-spending',
        'Defense & Security',
        'Budget allocation and spend projection for defence programs.',
        Icons.shield_outlined),
  ],
};

const _accountLabels = {
  AccountType.user: 'User',
  AccountType.industry: 'Industry',
  AccountType.government: 'Government',
};

class ProfileSelector extends StatefulWidget {
  const ProfileSelector({
    super.key,
    required this.accountType,
    required this.onSelect,
    required this.onBack,
  });
  final AccountType accountType;
  final void Function(String profileId) onSelect;
  final VoidCallback onBack;

  @override
  State<ProfileSelector> createState() => _ProfileSelectorState();
}

class _ProfileSelectorState extends State<ProfileSelector> {
  String? _selected;

  void _handleSelect(String id) {
    setState(() => _selected = id);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) widget.onSelect(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final profiles = _profiles[widget.accountType]!;
        final vw = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final compact = vw < 600;

        final rows = <Widget>[];
        if (compact) {
          for (var i = 0; i < profiles.length; i++) {
            final profile = profiles[i];
            rows.add(_ProfileCard(
              profile: profile,
              selected: _selected == profile.id,
              compact: true,
              onTap: () => _handleSelect(profile.id),
            ));
            if (i + 1 < profiles.length) rows.add(const SizedBox(height: 8));
          }
        } else {
          for (var i = 0; i < profiles.length; i += 2) {
            final a = profiles[i];
            final b = i + 1 < profiles.length ? profiles[i + 1] : null;
            rows.add(IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _ProfileCard(
                      profile: a,
                      selected: _selected == a.id,
                      compact: false,
                      onTap: () => _handleSelect(a.id),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: b == null
                        ? const SizedBox()
                        : _ProfileCard(
                            profile: b,
                            selected: _selected == b.id,
                            compact: false,
                            onTap: () => _handleSelect(b.id),
                          ),
                  ),
                ],
              ),
            ));
            if (i + 2 < profiles.length) {
              rows.add(const SizedBox(height: 16));
            }
          }
        }

        return Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(compact ? 12 : 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: vw - (compact ? 24 : 48)),
              child: Glass(
                padding: EdgeInsets.symmetric(
                  vertical: compact ? 20 : 32,
                  horizontal: compact ? 16 : 52,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 8 : 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: EW.o(EW.primary, 0.20),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: EW.o(EW.primary, 0.40)),
                        ),
                        child: Text(
                          'ELECTRAWIRELESS — BUSINESS CONSOLE',
                          textAlign: TextAlign.center,
                          style: EW.t(compact ? 9 : 12,
                              weight: FontWeight.w700,
                              color: EW.primary,
                              letterSpacing: compact ? 0.5 : 1.2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Select a Profile',
                          textAlign: TextAlign.center,
                          style:
                              EW.t(26, weight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          style: EW.t(14, color: EW.fgMuted),
                          children: [
                            const TextSpan(
                                text:
                                    'Choose a profile that best describes your '),
                            TextSpan(
                                text: _accountLabels[widget.accountType],
                                style: EW.t(14,
                                    weight: FontWeight.w600,
                                    color: EW.primary)),
                            const TextSpan(text: ' use case.'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: compact ? 16 : 24),
                      ...rows,
                      SizedBox(height: compact ? 12 : 20),
                      Hoverable(
                        onTap: widget.onBack,
                        builder: (_, h) => Text('← Back to account selection',
                            style: EW.t(14,
                                color: h ? EW.primary : EW.fgMuted,
                                decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard(
      {required this.profile,
      required this.selected,
      required this.compact,
      required this.onTap});
  final _Profile profile;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detailText = [
      profile.description,
      if (profile.highlights != null) ...profile.highlights!,
    ].join('\n');

    return Tooltip(
      message: compact ? detailText : '',
      child: Hoverable(
        onTap: onTap,
        builder: (_, h) {
          final lit = selected || h;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.translationValues(0, lit ? -2 : 0, 0),
            padding: EdgeInsets.all(compact ? 10 : 20),
            constraints: BoxConstraints(minHeight: compact ? 58 : 0),
            decoration: BoxDecoration(
              color: selected ? EW.o(EW.primary, 0.14) : EW.w(h ? 0.10 : 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  width: 2, color: lit ? EW.o(EW.primary, 0.85) : EW.hair),
              boxShadow: lit
                  ? [BoxShadow(color: EW.o(EW.primary, 0.22), blurRadius: 24)]
                  : null,
            ),
            child: compact
                ? Row(
                    children: [
                      Icon(profile.icon,
                          size: 22, color: lit ? EW.primary : EW.fgMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          profile.label,
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EW.t(13, weight: FontWeight.w700, height: 1.2),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: lit ? 1 : 0.7,
                            child: Icon(profile.icon,
                                size: 32, color: lit ? EW.primary : EW.fgMuted),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(profile.label,
                                style: EW.t(17,
                                    weight: FontWeight.w700, height: 1.3)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(profile.description,
                          style: EW.t(13, color: EW.fgMuted, height: 1.6)),
                      if (profile.highlights != null) ...[
                        const SizedBox(height: 12),
                        for (final point in profile.highlights!)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: EW.o(EW.primary, 0.5),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(point,
                                      style: EW.t(12, color: EW.fgMuted)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
          );
        },
      ),
    );
  }
}
