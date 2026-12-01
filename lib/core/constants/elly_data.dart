import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';

class MetricItem {
  final String label;
  final String value;
  final String? change;
  final IconData icon;
  final Tone tone;
  final List<double>? spark;
  final double? progress;
  final String? unit;

  const MetricItem({
    required this.label,
    required this.value,
    this.change,
    required this.icon,
    required this.tone,
    this.spark,
    this.progress,
    this.unit,
  });
}

class AttentionItem {
  final String title;
  final String detail;
  final IconData icon;
  final Tone tone;

  const AttentionItem({
    required this.title,
    required this.detail,
    required this.icon,
    required this.tone,
  });
}

class ActivityItem {
  final String title;
  final String time;
  final String? amount;
  final IconData icon;
  final Tone tone;

  const ActivityItem({
    required this.title,
    required this.time,
    this.amount,
    required this.icon,
    required this.tone,
  });
}

class CategoryItem {
  final String label;
  final IconData icon;
  final Tone tone;

  const CategoryItem({
    required this.label,
    required this.icon,
    required this.tone,
  });
}

class HubArea {
  final String id;
  final String label;
  final IconData icon;
  final Tone tone;
  final int score;
  final String insight;

  const HubArea({
    required this.id,
    required this.label,
    required this.icon,
    required this.tone,
    required this.score,
    required this.insight,
  });
}

class LiveScoreItem {
  final String label;
  final int score;
  final String status;
  final IconData icon;
  final Tone tone;

  const LiveScoreItem({
    required this.label,
    required this.score,
    required this.status,
    required this.icon,
    required this.tone,
  });
}

class AIInsightItem {
  final String title;
  final String detail;
  final IconData icon;
  final Tone tone;

  const AIInsightItem({
    required this.title,
    required this.detail,
    required this.icon,
    required this.tone,
  });
}

enum LocalFeature {
  none,
  financialCenter,
  personalFinance,
  investments,
  revenueTracking,
  marketResearch,
  productivity,
  universalGenerator,
}

class WorkspaceModule {
  final String label;
  final String detail;
  final IconData icon;
  final Tone tone;
  final String link;
  final LocalFeature feature;

  const WorkspaceModule({
    required this.label,
    required this.detail,
    required this.icon,
    required this.tone,
    required this.link,
    this.feature = LocalFeature.none,
  });
}

class RecentFileItem {
  final String name;
  final String time;
  final String badge;
  final Color color;

  const RecentFileItem({
    required this.name,
    required this.time,
    required this.badge,
    required this.color,
  });
}

class RecentProjectItem {
  final String name;
  final double progress;
  final IconData icon;
  final Tone tone;

  const RecentProjectItem({
    required this.name,
    required this.progress,
    required this.icon,
    required this.tone,
  });
}

class IntegrationItem {
  final String name;
  final String short;
  final Color? color;
  final Gradient? gradient;

  const IntegrationItem({
    required this.name,
    required this.short,
    this.color,
    this.gradient,
  });
}

class NotificationItem {
  final String title;
  final String time;

  const NotificationItem({
    required this.title,
    required this.time,
  });
}

class AIPermissionItem {
  final String id;
  final String label;
  final String detail;
  bool enabled;

  AIPermissionItem({
    required this.id,
    required this.label,
    required this.detail,
    required this.enabled,
  });
}

class AILogItem {
  final String action;
  final String reason;
  final String time;

  const AILogItem({
    required this.action,
    required this.reason,
    required this.time,
  });
}

class KitchenDeviceItem {
  final String id;
  final String name;
  final String detail;
  bool enabled;

  KitchenDeviceItem({
    required this.id,
    required this.name,
    required this.detail,
    required this.enabled,
  });
}

class EllyData {
  static const List<MetricItem> metrics = [
    MetricItem(
      label: 'Revenue (MTD)',
      value: '\$128,540',
      change: '12.4%',
      icon: LucideIcons.barChart2,
      tone: Tone.green,
      spark: [3, 4, 3.5, 5, 4.6, 6, 7],
    ),
    MetricItem(
      label: 'Profit (MTD)',
      value: '\$32,760',
      change: '8.7%',
      icon: LucideIcons.piggyBank,
      tone: Tone.green,
      spark: [2, 3, 2.6, 4, 3.8, 5, 6],
    ),
    MetricItem(
      label: 'Cash Flow',
      value: '\$48,920',
      change: '15.3%',
      icon: LucideIcons.wallet,
      tone: Tone.green,
      spark: [2, 2.8, 2.4, 4, 4.4, 5.4, 6.4],
    ),
    MetricItem(
      label: 'Runway',
      value: '18',
      unit: 'Months',
      icon: LucideIcons.gauge,
      tone: Tone.violet,
      progress: 0.75,
    ),
  ];

  static const List<AttentionItem> attentionItems = [
    AttentionItem(
      title: 'Revenue growth slowing',
      detail: 'vs last week',
      icon: LucideIcons.trendingDown,
      tone: Tone.red,
    ),
    AttentionItem(
      title: 'Expenses increased by 18%',
      detail: 'vs last month',
      icon: LucideIcons.barChart2,
      tone: Tone.amber,
    ),
    AttentionItem(
      title: 'Cash runway below target',
      detail: 'Target: 24 months',
      icon: LucideIcons.alertTriangle,
      tone: Tone.red,
    ),
    AttentionItem(
      title: 'Marketing ROI decreasing',
      detail: 'vs last campaign',
      icon: LucideIcons.lineChart,
      tone: Tone.amber,
    ),
    AttentionItem(
      title: 'Project deadline in 5 days',
      detail: 'Website Redesign',
      icon: LucideIcons.clock,
      tone: Tone.blue,
    ),
  ];

  static const List<ActivityItem> activityItems = [
    ActivityItem(
      title: 'Invoice #INV-2025-1024 generated',
      time: 'Today, 10:30 AM',
      amount: '+\$4,250.00',
      icon: LucideIcons.fileText,
      tone: Tone.green,
    ),
    ActivityItem(
      title: 'Revenue increased by 12% vs yesterday',
      time: 'Yesterday, 09:15 AM',
      amount: '+\$12,540.00',
      icon: LucideIcons.trendingUp,
      tone: Tone.violet,
    ),
    ActivityItem(
      title: 'Project "Website Redesign" completed',
      time: 'Yesterday, 06:20 PM',
      icon: LucideIcons.checkSquare,
      tone: Tone.amber,
    ),
    ActivityItem(
      title: 'Financial Report Q2 2025 uploaded',
      time: 'Yesterday, 04:45 PM',
      icon: LucideIcons.upload,
      tone: Tone.blue,
    ),
    ActivityItem(
      title: 'New AI recommendation available',
      time: 'Yesterday, 11:30 AM',
      icon: LucideIcons.lightbulb,
      tone: Tone.violet,
    ),
  ];

  static const List<CategoryItem> categories = [
    CategoryItem(label: 'Financial Performance', icon: LucideIcons.lineChart, tone: Tone.green),
    CategoryItem(label: 'Sales', icon: LucideIcons.barChart2, tone: Tone.violet),
    CategoryItem(label: 'Customers', icon: LucideIcons.users, tone: Tone.blue),
    CategoryItem(label: 'Marketing', icon: LucideIcons.megaphone, tone: Tone.pink),
    CategoryItem(label: 'Operations', icon: LucideIcons.sliders, tone: Tone.cyan),
    CategoryItem(label: 'Team Productivity', icon: LucideIcons.briefcase, tone: Tone.amber),
    CategoryItem(label: 'Financial Projection', icon: LucideIcons.trendingUp, tone: Tone.green),
    CategoryItem(label: 'Investments', icon: LucideIcons.target, tone: Tone.green),
    CategoryItem(label: 'Personal Finance', icon: LucideIcons.dollarSign, tone: Tone.violet),
    CategoryItem(label: 'Business Goals', icon: LucideIcons.target, tone: Tone.amber),
  ];

  static const List<HubArea> hubAreas = [
    HubArea(
      id: 'finance',
      label: 'Finance',
      icon: LucideIcons.dollarSign,
      tone: Tone.green,
      score: 88,
      insight: 'Cash flow is up 15.3% this month. Keep operating expenses under the 18% increase seen last month to protect runway.',
    ),
    HubArea(
      id: 'sales',
      label: 'Sales',
      icon: LucideIcons.lineChart,
      tone: Tone.green,
      score: 84,
      insight: 'Revenue is up 14% this month, but week-over-week growth is slowing. Focus on converting open pipeline before quarter end.',
    ),
    HubArea(
      id: 'customers',
      label: 'Customers',
      icon: LucideIcons.users,
      tone: Tone.blue,
      score: 87,
      insight: 'Retention improved to 87%, above industry average. Upsell opportunities exist in your top 20 accounts.',
    ),
    HubArea(
      id: 'marketing',
      label: 'Marketing',
      icon: LucideIcons.megaphone,
      tone: Tone.amber,
      score: 76,
      insight: 'Overall ROI improved by 22%, but the latest campaign underperformed. Reallocate spend toward best-performing channels.',
    ),
    HubArea(
      id: 'operations',
      label: 'Operations',
      icon: LucideIcons.sliders,
      tone: Tone.cyan,
      score: 80,
      insight: 'Operations are stable. Automating invoice follow-ups could save roughly 6 hours per week.',
    ),
    HubArea(
      id: 'projects',
      label: 'Projects',
      icon: LucideIcons.listTodo,
      tone: Tone.violet,
      score: 81,
      insight: 'Website Redesign is 75% complete with a deadline in 5 days. Mobile App Development is on track at 60%.',
    ),
    HubArea(
      id: 'team',
      label: 'Team',
      icon: LucideIcons.briefcase,
      tone: Tone.cyan,
      score: 78,
      insight: 'Team productivity is good. Two members are over capacity on Marketing Campaign Q3.',
    ),
    HubArea(
      id: 'investments',
      label: 'Investments',
      icon: LucideIcons.pieChart,
      tone: Tone.amber,
      score: 72,
      insight: 'Portfolio performance is good but concentrated. Consider diversifying to reduce risk.',
    ),
  ];

  static const List<LiveScoreItem> liveScores = [
    LiveScoreItem(label: 'Financial', score: 88, status: 'Healthy', icon: LucideIcons.dollarSign, tone: Tone.green),
    LiveScoreItem(label: 'Investment', score: 72, status: 'Good', icon: LucideIcons.pieChart, tone: Tone.amber),
    LiveScoreItem(label: 'Market', score: 85, status: 'Strong', icon: LucideIcons.globe, tone: Tone.blue),
    LiveScoreItem(label: 'Productivity', score: 78, status: 'Good', icon: LucideIcons.megaphone, tone: Tone.violet),
    LiveScoreItem(label: 'Projects', score: 81, status: 'Good', icon: LucideIcons.listTodo, tone: Tone.amber),
  ];

  static const List<AIInsightItem> aiInsights = [
    AIInsightItem(title: 'Revenue increased by 14%', detail: 'this month', icon: LucideIcons.trendingUp, tone: Tone.green),
    AIInsightItem(title: 'Marketing ROI improved by 22%', detail: 'Campaign performance is above target', icon: LucideIcons.dollarSign, tone: Tone.blue),
    AIInsightItem(title: 'Customer retention improved to 87%', detail: 'Better than industry average', icon: LucideIcons.users, tone: Tone.violet),
  ];

  static const List<WorkspaceModule> workspaceModules = [
    WorkspaceModule(
      label: 'Financial Center',
      detail: 'Projections, Budgets, Cash Flow',
      icon: LucideIcons.fileText,
      tone: Tone.green,
      link: '',
      feature: LocalFeature.financialCenter,
    ),
    WorkspaceModule(
      label: 'Investments',
      detail: 'Portfolio, Holdings, Performance',
      icon: LucideIcons.pieChart,
      tone: Tone.amber,
      link: '',
      feature: LocalFeature.investments,
    ),
    WorkspaceModule(
      label: 'Market Research',
      detail: 'Trends, Competitors, Opportunities',
      icon: LucideIcons.globe,
      tone: Tone.blue,
      link: '',
      feature: LocalFeature.marketResearch,
    ),
    WorkspaceModule(
      label: 'Productivity',
      detail: 'Projects, Tasks, Time Tracking',
      icon: LucideIcons.clock,
      tone: Tone.violet,
      link: '',
      feature: LocalFeature.productivity,
    ),
    WorkspaceModule(
      label: 'Universal Generator',
      detail: 'Invoices, Plans, PPT, Excel',
      icon: LucideIcons.sparkles,
      tone: Tone.pink,
      link: '',
      feature: LocalFeature.universalGenerator,
    ),
    WorkspaceModule(
      label: 'Knowledge & Learning',
      detail: 'ELLY Chat, Resources, Frameworks',
      icon: LucideIcons.bookOpen,
      tone: Tone.cyan,
      link: '',
    ),
    WorkspaceModule(
      label: 'Personal Finance',
      detail: 'Budgets, Expenses, Savings',
      icon: LucideIcons.wallet,
      tone: Tone.amber,
      link: '',
      feature: LocalFeature.personalFinance,
    ),
    WorkspaceModule(
      label: 'Revenue Tracking',
      detail: 'Streams, MRR, Transactions',
      icon: LucideIcons.banknote,
      tone: Tone.blue,
      link: '',
      feature: LocalFeature.revenueTracking,
    ),
  ];

  static const List<RecentFileItem> recentFiles = [
    RecentFileItem(name: 'Business Plan 2025.docx', time: 'Yesterday, 06:20 PM', badge: 'W', color: AppColors.info),
    RecentFileItem(name: 'Q2 Financial Report.pdf', time: 'Yesterday, 04:45 PM', badge: 'PDF', color: AppColors.danger),
    RecentFileItem(name: 'Marketing Strategy.pptx', time: 'Yesterday, 02:30 PM', badge: 'P', color: AppColors.warning),
  ];

  static const List<RecentProjectItem> recentProjects = [
    RecentProjectItem(name: 'Website Redesign', progress: 0.75, icon: LucideIcons.checkSquare, tone: Tone.green),
    RecentProjectItem(name: 'Mobile App Development', progress: 0.60, icon: LucideIcons.rocket, tone: Tone.blue),
    RecentProjectItem(name: 'Marketing Campaign Q3', progress: 0.40, icon: LucideIcons.checkSquare, tone: Tone.green),
  ];

  static const List<IntegrationItem> integrations = [
    IntegrationItem(name: 'QuickBooks', short: 'qb', color: Color(0xFF2CA01C)),
    IntegrationItem(name: 'Xero', short: 'xero', color: Color(0xFF13B5EA)),
    IntegrationItem(name: 'Stripe', short: 'S', color: Color(0xFF635BFF)),
    IntegrationItem(
      name: 'Google Drive',
      short: 'GD',
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFBBC04), Color(0xFF34A853), Color(0xFF4285F4)],
      ),
    ),
  ];

  static const List<NotificationItem> initialNotifications = [
    NotificationItem(title: 'Invoice #INV-2025-1024 was paid', time: '10 min ago'),
    NotificationItem(title: 'Website Redesign deadline in 5 days', time: '1 hour ago'),
    NotificationItem(title: 'Expenses increased by 18% vs last month', time: '3 hours ago'),
    NotificationItem(title: 'New AI recommendation available', time: 'Yesterday'),
    NotificationItem(title: 'Q2 Financial Report uploaded', time: 'Yesterday'),
    NotificationItem(title: 'Stripe payout of \$8,420 scheduled', time: '2 days ago'),
  ];

  static List<AIPermissionItem> createInitialPermissions() => [
    AIPermissionItem(id: 'finance', label: 'Financial data', detail: 'Revenue, profit, cash flow', enabled: true),
    AIPermissionItem(id: 'calendar', label: 'Calendar & deadlines', detail: 'Project timelines', enabled: true),
    AIPermissionItem(id: 'files', label: 'Documents vault', detail: 'Read files & reports', enabled: true),
    AIPermissionItem(id: 'integrations', label: 'Connected integrations', detail: 'QuickBooks, Xero, Stripe, Drive', enabled: true),
    AIPermissionItem(id: 'customers', label: 'Customer insights', detail: 'Retention & segments', enabled: true),
    AIPermissionItem(id: 'marketing', label: 'Marketing analytics', detail: 'Campaign performance', enabled: true),
    AIPermissionItem(id: 'team', label: 'Team productivity', detail: 'Tasks & time tracking', enabled: true),
    AIPermissionItem(id: 'generate', label: 'Generate documents', detail: 'Invoices, plans, decks', enabled: true),
    AIPermissionItem(id: 'memory', label: 'Long-term memory', detail: 'Remember preferences', enabled: true),
    AIPermissionItem(id: 'devices', label: 'Wireless devices', detail: 'Kitchen appliances control', enabled: true),
    AIPermissionItem(id: 'location', label: 'Location', detail: 'Nearby charging spots', enabled: false),
    AIPermissionItem(id: 'payments', label: 'Initiate payments', detail: 'Requires confirmation', enabled: false),
  ];

  static const List<AILogItem> aiLogs = [
    AILogItem(action: 'Summarized Business Overview', reason: 'You opened the Business console', time: '10:42 AM'),
    AILogItem(action: 'Flagged expense increase', reason: 'Expenses rose 18% month over month', time: '10:31 AM'),
    AILogItem(action: 'Generated invoice INV-2025-1024', reason: 'Requested via Universal Generator', time: '10:30 AM'),
    AILogItem(action: 'Updated revenue forecast', reason: 'New QuickBooks sync available', time: '09:58 AM'),
    AILogItem(action: 'Reminded project deadline', reason: 'Website Redesign due in 5 days', time: '09:15 AM'),
    AILogItem(action: 'Analyzed marketing ROI', reason: 'Campaign data refreshed', time: 'Yesterday'),
  ];

  static List<KitchenDeviceItem> createInitialKitchenDevices() => [
    KitchenDeviceItem(id: 'cooktop', name: 'Induction Cooktop', detail: 'Pad A · 1.8 kW', enabled: true),
    KitchenDeviceItem(id: 'kettle', name: 'Smart Kettle', detail: 'Pad B · 1.2 kW', enabled: false),
    KitchenDeviceItem(id: 'blender', name: 'Cordless Blender', detail: 'Pad C · 600 W', enabled: false),
    KitchenDeviceItem(id: 'pan', name: 'Wireless Smart Pan', detail: 'Pad A · 900 W', enabled: true),
  ];
}
