/// Mirrors `lib/profilePresets.ts`. growthRate and cogsPercent are decimals
/// (0.015 = 1.5%); churnRate is a plain percentage (2 = 2%).
class ProfilePreset {
  const ProfilePreset({
    required this.revenue,
    required this.growthRate,
    required this.months,
    required this.churnRate,
    required this.useCOGS,
    required this.cogsPercent,
    required this.useMarketing,
    required this.marketingSpend,
    required this.usePayroll,
    required this.payroll,
  });
  final double revenue, growthRate, churnRate, cogsPercent, marketingSpend, payroll;
  final int months;
  final bool useCOGS, useMarketing, usePayroll;
}

const defaultPreset = ProfilePreset(
  revenue: 40100, growthRate: 0.05, months: 12, churnRate: 3,
  useCOGS: true, cogsPercent: 0.22, useMarketing: true, marketingSpend: 4000,
  usePayroll: true, payroll: 22000,
);

const profilePresets = <String, ProfilePreset>{
  'defense-spending': ProfilePreset(
    revenue: 650000, growthRate: 0.02, months: 60, churnRate: 0.2,
    useCOGS: true, cogsPercent: 0.72, useMarketing: true, marketingSpend: 1000,
    usePayroll: true, payroll: 280000),
  'policy-research': ProfilePreset(
    revenue: 90000, growthRate: 0.03, months: 24, churnRate: 1,
    useCOGS: true, cogsPercent: 0.22, useMarketing: true, marketingSpend: 1500,
    usePayroll: true, payroll: 55000),
  'public-infrastructure': ProfilePreset(
    revenue: 400000, growthRate: 0.025, months: 60, churnRate: 0.3,
    useCOGS: true, cogsPercent: 0.68, useMarketing: true, marketingSpend: 2000,
    usePayroll: true, payroll: 120000),
  'municipal-budget': ProfilePreset(
    revenue: 150000, growthRate: 0.015, months: 48, churnRate: 0.5,
    useCOGS: true, cogsPercent: 0.40, useMarketing: true, marketingSpend: 500,
    usePayroll: true, payroll: 90000),
  'manufacturing': ProfilePreset(
    revenue: 100000, growthRate: 0.03, months: 24, churnRate: 2.5,
    useCOGS: true, cogsPercent: 0.64, useMarketing: true, marketingSpend: 2500,
    usePayroll: true, payroll: 20000),
  'enterprise-analytics': ProfilePreset(
    revenue: 120000, growthRate: 0.06, months: 24, churnRate: 2,
    useCOGS: true, cogsPercent: 0.18, useMarketing: true, marketingSpend: 4000,
    usePayroll: true, payroll: 55000),
  'retail-operations': ProfilePreset(
    revenue: 60000, growthRate: 0.04, months: 18, churnRate: 3,
    useCOGS: true, cogsPercent: 0.52, useMarketing: true, marketingSpend: 3500,
    usePayroll: true, payroll: 18000),
  'supply-chain': ProfilePreset(
    revenue: 80000, growthRate: 0.035, months: 24, churnRate: 2.5,
    useCOGS: true, cogsPercent: 0.58, useMarketing: true, marketingSpend: 2000,
    usePayroll: true, payroll: 22000),
  'small-business': ProfilePreset(
    revenue: 20000, growthRate: 0.04, months: 18, churnRate: 3,
    useCOGS: true, cogsPercent: 0.35, useMarketing: true, marketingSpend: 1000,
    usePayroll: true, payroll: 8000),
  'startup-founder': ProfilePreset(
    revenue: 0, growthRate: 0, months: 12, churnRate: 0,
    useCOGS: false, cogsPercent: 0, useMarketing: false, marketingSpend: 0,
    usePayroll: false, payroll: 0),
  'freelancer': ProfilePreset(
    revenue: 3500, growthRate: 0.05, months: 12, churnRate: 4,
    useCOGS: true, cogsPercent: 0.15, useMarketing: true, marketingSpend: 300,
    usePayroll: false, payroll: 0),
  'personal-finance': ProfilePreset(
    revenue: 6000, growthRate: 0.015, months: 12, churnRate: 0,
    useCOGS: false, cogsPercent: 0, useMarketing: false, marketingSpend: 0,
    usePayroll: false, payroll: 0),
};
