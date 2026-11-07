import {
  Archive,
  BookOpen,
  BriefcaseBusiness,
  CalendarClock,
  ChartColumn,
  ChartLine,
  ChartPie,
  CircleDollarSign,
  ClipboardCheck,
  ClipboardList,
  FileText,
  Gauge,
  Globe,
  Goal,
  Lightbulb,
  Megaphone,
  PiggyBank,
  Rocket,
  SlidersHorizontal,
  Sparkles,
  Target,
  Timer,
  TrendingDown,
  TrendingUp,
  TriangleAlert,
  Upload,
  Users,
  Wallet,
  type LucideIcon,
} from 'lucide-react'
import type { Tone } from '@/components/elly/primitives'

export const metrics: {
  label: string
  value: string
  change?: string
  icon: LucideIcon
  tone: Tone
  spark?: number[]
  progress?: number
  unit?: string
}[] = [
  { label: 'Revenue (MTD)', value: '$128,540', change: '12.4%', icon: ChartColumn, tone: 'green', spark: [3, 4, 3.5, 5, 4.6, 6, 7] },
  { label: 'Profit (MTD)', value: '$32,760', change: '8.7%', icon: PiggyBank, tone: 'green', spark: [2, 3, 2.6, 4, 3.8, 5, 6] },
  { label: 'Cash Flow', value: '$48,920', change: '15.3%', icon: Wallet, tone: 'green', spark: [2, 2.8, 2.4, 4, 4.4, 5.4, 6.4] },
  { label: 'Runway', value: '18', unit: 'Months', icon: Gauge, tone: 'violet', progress: 75 },
]

export const attentionItems: {
  title: string
  detail: string
  icon: LucideIcon
  tone: Tone
}[] = [
  { title: 'Revenue growth slowing', detail: 'vs last week', icon: TrendingDown, tone: 'red' },
  { title: 'Expenses increased by 18%', detail: 'vs last month', icon: ChartColumn, tone: 'amber' },
  { title: 'Cash runway below target', detail: 'Target: 24 months', icon: TriangleAlert, tone: 'red' },
  { title: 'Marketing ROI decreasing', detail: 'vs last campaign', icon: ChartLine, tone: 'amber' },
  { title: 'Project deadline in 5 days', detail: 'Website Redesign', icon: CalendarClock, tone: 'blue' },
]

export const activityItems: {
  title: string
  time: string
  amount?: string
  icon: LucideIcon
  tone: Tone
}[] = [
  { title: 'Invoice #INV-2025-1024 generated', time: 'Today, 10:30 AM', amount: '+$4,250.00', icon: FileText, tone: 'green' },
  { title: 'Revenue increased by 12% vs yesterday', time: 'Yesterday, 09:15 AM', amount: '+$12,540.00', icon: TrendingUp, tone: 'violet' },
  { title: 'Project "Website Redesign" completed', time: 'Yesterday, 06:20 PM', icon: ClipboardCheck, tone: 'amber' },
  { title: 'Financial Report Q2 2025 uploaded', time: 'Yesterday, 04:45 PM', icon: Upload, tone: 'blue' },
  { title: 'New AI recommendation available', time: 'Yesterday, 11:30 AM', icon: Lightbulb, tone: 'violet' },
]

export const categories: { label: string; icon: LucideIcon; tone: Tone }[] = [
  { label: 'Financial Performance', icon: ChartLine, tone: 'green' },
  { label: 'Sales', icon: ChartColumn, tone: 'violet' },
  { label: 'Customers', icon: Users, tone: 'blue' },
  { label: 'Marketing', icon: Megaphone, tone: 'pink' },
  { label: 'Operations', icon: SlidersHorizontal, tone: 'cyan' },
  { label: 'Team Productivity', icon: BriefcaseBusiness, tone: 'amber' },
  { label: 'Financial Projection', icon: TrendingUp, tone: 'green' },
  { label: 'Investments', icon: Target, tone: 'green' },
  { label: 'Personal Finance', icon: CircleDollarSign, tone: 'violet' },
  { label: 'Business Goals', icon: Goal, tone: 'amber' },
]

export const hubAreas: {
  id: string
  label: string
  icon: LucideIcon
  tone: Tone
  score: number
  insight: string
}[] = [
  { id: 'finance', label: 'Finance', icon: CircleDollarSign, tone: 'green', score: 88, insight: 'Cash flow is up 15.3% this month. Keep operating expenses under the 18% increase seen last month to protect runway.' },
  { id: 'sales', label: 'Sales', icon: ChartLine, tone: 'green', score: 84, insight: 'Revenue is up 14% this month, but week-over-week growth is slowing. Focus on converting open pipeline before quarter end.' },
  { id: 'customers', label: 'Customers', icon: Users, tone: 'blue', score: 87, insight: 'Retention improved to 87%, above industry average. Upsell opportunities exist in your top 20 accounts.' },
  { id: 'marketing', label: 'Marketing', icon: Megaphone, tone: 'amber', score: 76, insight: 'Overall ROI improved by 22%, but the latest campaign underperformed. Reallocate spend toward best-performing channels.' },
  { id: 'operations', label: 'Operations', icon: SlidersHorizontal, tone: 'cyan', score: 80, insight: 'Operations are stable. Automating invoice follow-ups could save roughly 6 hours per week.' },
  { id: 'projects', label: 'Projects', icon: ClipboardList, tone: 'violet', score: 81, insight: 'Website Redesign is 75% complete with a deadline in 5 days. Mobile App Development is on track at 60%.' },
  { id: 'team', label: 'Team', icon: BriefcaseBusiness, tone: 'cyan', score: 78, insight: 'Team productivity is good. Two members are over capacity on Marketing Campaign Q3.' },
  { id: 'investments', label: 'Investments', icon: ChartPie, tone: 'amber', score: 72, insight: 'Portfolio performance is good but concentrated. Consider diversifying to reduce risk.' },
]

export const liveScores: { label: string; score: number; status: string; icon: LucideIcon; tone: Tone }[] = [
  { label: 'Financial', score: 88, status: 'Healthy', icon: CircleDollarSign, tone: 'green' },
  { label: 'Investment', score: 72, status: 'Good', icon: ChartPie, tone: 'amber' },
  { label: 'Market', score: 85, status: 'Strong', icon: Globe, tone: 'blue' },
  { label: 'Productivity', score: 78, status: 'Good', icon: Megaphone, tone: 'violet' },
  { label: 'Projects', score: 81, status: 'Good', icon: ClipboardList, tone: 'amber' },
]

export const aiInsights: { title: string; detail: string; icon: LucideIcon; tone: Tone }[] = [
  { title: 'Revenue increased by 14%', detail: 'this month', icon: TrendingUp, tone: 'green' },
  { title: 'Marketing ROI improved by 22%', detail: 'Campaign performance is above target', icon: CircleDollarSign, tone: 'blue' },
  { title: 'Customer retention improved to 87%', detail: 'Better than industry average', icon: Users, tone: 'violet' },
]

export const forecast = {
  historical: [210, 280, 300, 360, 390, 450, 560, 580],
  projected: [580, 600, 660, 720, 760, 830, 920, 1010],
  upper: [580, 640, 740, 840, 920, 1020, 1120, 1200],
  lower: [580, 570, 590, 610, 620, 630, 640, 650],
  labels: ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov', 'Jan'],
  stats: [
    { value: '$1.24M', label: 'Predicted Revenue', note: '↑ 28% YoY' },
    { value: '$284K', label: 'Predicted Profit', note: '↑ 18% YoY' },
    { value: '18 Months', label: 'Cash Runway', note: 'Healthy' },
  ],
}

export const workspaceModules: { label: string; detail: string; icon: LucideIcon; tone: Tone; link: string }[] = [
  { label: 'Financial Center', detail: 'Projections, Budgets, Cash Flow', icon: FileText, tone: 'green', link: "https://teamaf1f4ui.vercel.app/" },
  { label: 'Investments', detail: 'Portfolio, Holdings, Performance', icon: ChartPie, tone: 'amber', link: "https://teamaf1f4ui.vercel.app/" },
  { label: 'Market Research', detail: 'Trends, Competitors, Opportunities', icon: Globe, tone: 'blue', link: "https://mraui3.vercel.app/" },
  { label: 'Productivity', detail: 'Projects, Tasks, Time Tracking', icon: Timer, tone: 'violet', link: "https://universalgenuiv2-b32r.vercel.app/" },
  { label: 'Universal Generator', detail: 'Invoices, Plans, PPT, Excel', icon: Sparkles, tone: 'pink', link: "https://universalgenuiv2.vercel.app/" },
  { label: 'Knowledge & Learning', detail: 'ELLY Chat, Resources, Frameworks', icon: BookOpen, tone: 'cyan', link: "" },
  { label: 'Documents Vault', detail: 'Files, Reports, Contracts', icon: Archive, tone: 'amber', link: "" },
  { label: 'Collaboration', detail: 'Teams, Share, Comments', icon: Users, tone: 'blue', link: "" },
]

export const recentFiles: { name: string; time: string; badge: string; color: string }[] = [
  { name: 'Business Plan 2025.docx', time: 'Yesterday, 06:20 PM', badge: 'W', color: 'bg-info' },
  { name: 'Q2 Financial Report.pdf', time: 'Yesterday, 04:45 PM', badge: 'PDF', color: 'bg-danger' },
  { name: 'Marketing Strategy.pptx', time: 'Yesterday, 02:30 PM', badge: 'P', color: 'bg-warning' },
]

export const recentProjects: { name: string; progress: number; icon: LucideIcon; tone: Tone }[] = [
  { name: 'Website Redesign', progress: 75, icon: ClipboardCheck, tone: 'green' },
  { name: 'Mobile App Development', progress: 60, icon: Rocket, tone: 'blue' },
  { name: 'Marketing Campaign Q3', progress: 40, icon: ClipboardCheck, tone: 'green' },
]

export const integrations: { name: string; short: string; color: string }[] = [
  { name: 'QuickBooks', short: 'qb', color: 'bg-[#2ca01c]' },
  { name: 'Xero', short: 'xero', color: 'bg-[#13b5ea]' },
  { name: 'Stripe', short: 'S', color: 'bg-[#635bff]' },
  { name: 'Google Drive', short: 'GD', color: 'bg-gradient-to-br from-[#fbbc04] via-[#34a853] to-[#4285f4]' },
]

export const notifications: { title: string; time: string }[] = [
  { title: 'Invoice #INV-2025-1024 was paid', time: '10 min ago' },
  { title: 'Website Redesign deadline in 5 days', time: '1 hour ago' },
  { title: 'Expenses increased by 18% vs last month', time: '3 hours ago' },
  { title: 'New AI recommendation available', time: 'Yesterday' },
  { title: 'Q2 Financial Report uploaded', time: 'Yesterday' },
  { title: 'Stripe payout of $8,420 scheduled', time: '2 days ago' },
]

export const aiPermissionDefaults: { id: string; label: string; detail: string; enabled: boolean }[] = [
  { id: 'finance', label: 'Financial data', detail: 'Revenue, profit, cash flow', enabled: true },
  { id: 'calendar', label: 'Calendar & deadlines', detail: 'Project timelines', enabled: true },
  { id: 'files', label: 'Documents vault', detail: 'Read files & reports', enabled: true },
  { id: 'integrations', label: 'Connected integrations', detail: 'QuickBooks, Xero, Stripe, Drive', enabled: true },
  { id: 'customers', label: 'Customer insights', detail: 'Retention & segments', enabled: true },
  { id: 'marketing', label: 'Marketing analytics', detail: 'Campaign performance', enabled: true },
  { id: 'team', label: 'Team productivity', detail: 'Tasks & time tracking', enabled: true },
  { id: 'generate', label: 'Generate documents', detail: 'Invoices, plans, decks', enabled: true },
  { id: 'memory', label: 'Long-term memory', detail: 'Remember preferences', enabled: true },
  { id: 'devices', label: 'Wireless devices', detail: 'Kitchen appliances control', enabled: true },
  { id: 'location', label: 'Location', detail: 'Nearby charging spots', enabled: false },
  { id: 'payments', label: 'Initiate payments', detail: 'Requires confirmation', enabled: false },
]

export const aiLogs: { action: string; reason: string; time: string }[] = [
  { action: 'Summarized Business Overview', reason: 'You opened the Business console', time: '10:42 AM' },
  { action: 'Flagged expense increase', reason: 'Expenses rose 18% month over month', time: '10:31 AM' },
  { action: 'Generated invoice INV-2025-1024', reason: 'Requested via Universal Generator', time: '10:30 AM' },
  { action: 'Updated revenue forecast', reason: 'New QuickBooks sync available', time: '09:58 AM' },
  { action: 'Reminded project deadline', reason: 'Website Redesign due in 5 days', time: '09:15 AM' },
  { action: 'Analyzed marketing ROI', reason: 'Campaign data refreshed', time: 'Yesterday' },
]

export const kitchenDevices: { id: string; name: string; detail: string }[] = [
  { id: 'cooktop', name: 'Induction Cooktop', detail: 'Pad A · 1.8 kW' },
  { id: 'kettle', name: 'Smart Kettle', detail: 'Pad B · 1.2 kW' },
  { id: 'blender', name: 'Cordless Blender', detail: 'Pad C · 600 W' },
  { id: 'pan', name: 'Wireless Smart Pan', detail: 'Pad A · 900 W' },
]
