'use client'

import { useState } from 'react'
import {
  Asterisk,
  Bell,
  BriefcaseBusiness,
  Brain,
  ChevronDown,
  ChevronRight,
  FolderOpen,
  History,
  LayoutPanelLeft,
  LogOut,
  Phone,
  ShieldCheck,
} from 'lucide-react'
import { cn } from '@/lib/utils'
import { aiLogs, aiPermissionDefaults } from '@/lib/elly-data'
import { Panel, Switch } from './primitives'

type HubPanel = 'permissions' | 'logs' | 'sos' | 'profile' | null

export function ConsoleIconCluster({ size = 'sm' }: { size?: 'sm' | 'lg' }) {
  const icon = size === 'lg' ? 'size-6' : 'size-4'
  return (
    <span aria-hidden className="flex items-center -space-x-1.5">
      <span className={cn('flex items-center justify-center rounded-full border border-border bg-card', size === 'lg' ? 'size-11' : 'size-8')}>
        <BriefcaseBusiness className={cn(icon, 'text-primary')} />
      </span>
      <span className={cn('flex items-center justify-center rounded-full border border-border bg-card', size === 'lg' ? 'size-11' : 'size-8')}>
        <Brain className={cn(icon, 'text-cyan')} />
      </span>
      <span className={cn('flex items-center justify-center rounded-full border border-border bg-card', size === 'lg' ? 'size-11' : 'size-8')}>
        <FolderOpen className={cn(icon, 'text-warning')} />
      </span>
    </span>
  )
}

export function HubScreen({
  userName,
  darkMode,
  onToggleDark,
  onBack,
  onOpenConsole,
  onOpenNotifications,
  onSignOut,
}: {
  userName: string
  darkMode: boolean
  onToggleDark: (value: boolean) => void
  onBack: () => void
  onOpenConsole: () => void
  onOpenNotifications: () => void
  onSignOut: () => void
}) {
  const [systemOpen, setSystemOpen] = useState(true)
  const [panel, setPanel] = useState<HubPanel>(null)
  const [permissions, setPermissions] = useState(aiPermissionDefaults)
  const [memoryActive, setMemoryActive] = useState(true)

  const activeCount = permissions.filter((p) => p.enabled).length
  const close = () => setPanel(null)

  return (
    <section
      aria-labelledby="hub-title"
      className="relative flex h-full flex-col gap-3 bg-frame/60 px-5 pb-4 pt-6 animate-in fade-in slide-in-from-left-6 duration-500"
    >
      <header className="flex items-start justify-between gap-3">
        <div>
          <h2 id="hub-title" className="text-3xl tracking-tight">
            <span className="font-black text-primary">ELLY</span> <span className="font-normal">HUB</span>
          </h2>
          <p className="mt-1 text-sm text-muted-foreground">Control. Personalize. Protect.</p>
        </div>
        <div className="flex items-center gap-3 pt-1">
          <Switch checked={darkMode} onChange={onToggleDark} label="Dark mode" />
          <button
            type="button"
            onClick={onOpenNotifications}
            aria-label="Notifications"
            className="relative flex size-9 items-center justify-center rounded-full transition-colors hover:bg-surface"
          >
            <Bell aria-hidden className="size-5" />
            <span aria-hidden className="absolute right-1.5 top-1.5 size-2 rounded-full bg-foreground" />
          </button>
          <button
            type="button"
            onClick={onBack}
            aria-label="Back to Elly chat"
            className="flex size-9 items-center justify-center rounded-full bg-surface transition-colors hover:bg-primary/20"
          >
            <ChevronRight aria-hidden className="size-4" />
          </button>
        </div>
      </header>

      <button
        type="button"
        onClick={() => setPanel('profile')}
        className="flex items-center gap-4 rounded-2xl border border-border bg-card/80 px-4 py-3 text-left transition-colors hover:bg-surface"
      >
        <span className="flex size-11 items-center justify-center rounded-full bg-gradient-to-b from-[#9f67ff] to-[#6d28d9] text-lg font-bold text-white shadow-[0_0_16px_rgb(139_92_246/0.5)]">
          {userName.charAt(0).toUpperCase()}
        </span>
        <span className="flex flex-1 flex-col">
          <span className="font-semibold">{userName}</span>
          <span className="text-xs text-muted-foreground">ELLY ID . 100010001</span>
        </span>
        <ChevronRight aria-hidden className="size-4 text-muted-foreground" />
      </button>

      <div className="flex flex-col gap-2">
        <h3 className="px-1 text-sm font-semibold">SYSTEM</h3>
        <div className="rounded-2xl border border-border bg-card/80 p-3">
          <button
            type="button"
            aria-expanded={systemOpen}
            onClick={() => setSystemOpen((v) => !v)}
            className="flex w-full items-center gap-3 text-left"
          >
            <span className="flex size-11 items-center justify-center rounded-xl bg-gradient-to-b from-[#9f67ff] to-[#6d28d9] text-white">
              <LayoutPanelLeft aria-hidden className="size-5" />
            </span>
            <span className="flex flex-1 flex-col">
              <span className="font-semibold">System Controls</span>
              <span className="text-xs text-muted-foreground">Monitor and control system status</span>
            </span>
            <ChevronDown
              aria-hidden
              className={cn('size-4 text-muted-foreground transition-transform', systemOpen && 'rotate-180')}
            />
          </button>
          {systemOpen ? (
            <button
              type="button"
              onClick={onOpenConsole}
              className="mt-3 flex w-full items-center gap-3 rounded-xl border border-primary/40 bg-gradient-to-r from-primary/20 via-surface to-surface px-3 py-2.5 text-left transition-colors hover:border-primary animate-in fade-in slide-in-from-top-1"
            >
              <ConsoleIconCluster />
              <span className="flex flex-1 flex-col">
                <span className="text-sm font-bold">User Business Console</span>
                <span className="text-[11px] text-muted-foreground">Business · Intelligence · Workspace</span>
              </span>
              <ChevronRight aria-hidden className="size-4 text-primary" />
            </button>
          ) : null}
        </div>
      </div>

      <div className="flex flex-col gap-2">
        <h3 className="px-1 text-sm font-semibold">AI Controls &amp; Transparency</h3>
        <div className="flex flex-col rounded-2xl border border-border bg-card/80 p-2">
          {[
            { id: 'permissions' as const, label: 'AI Permissions', detail: 'Control what Elly can access and do', icon: ShieldCheck },
            { id: 'logs' as const, label: 'AI Logs & Transparency', detail: "View Elly's activity and reasoning", icon: History },
          ].map(({ id, label, detail, icon: Icon }) => (
            <button
              key={id}
              type="button"
              onClick={() => setPanel(id)}
              className="flex items-center gap-3 rounded-xl px-2 py-2 text-left transition-colors hover:bg-surface"
            >
              <span className="flex size-9 items-center justify-center rounded-full bg-gradient-to-b from-[#9f67ff] to-[#6d28d9] text-white">
                <Icon aria-hidden className="size-4" />
              </span>
              <span className="flex flex-1 flex-col">
                <span className="text-sm font-semibold">{label}</span>
                <span className="text-[11px] text-muted-foreground">{detail}</span>
              </span>
              <ChevronRight aria-hidden className="size-4 text-muted-foreground" />
            </button>
          ))}
        </div>
      </div>

      <div className="flex flex-col gap-2">
        <h3 className="px-1 text-sm font-semibold">SUMMARY</h3>
        <dl className="grid grid-cols-3 divide-x divide-border rounded-2xl border border-border bg-card/80 py-3 text-center">
          <div className="flex flex-col-reverse">
            <dt className="text-[11px] text-muted-foreground">Permissions Active</dt>
            <dd className="text-lg font-semibold text-primary">{activeCount}</dd>
          </div>
          <div className="flex flex-col-reverse">
            <dt className="text-[11px] text-muted-foreground">Log Entries</dt>
            <dd className="text-lg font-semibold text-primary">16</dd>
          </div>
          <div className="flex flex-col-reverse">
            <dt className="text-[11px] text-muted-foreground">Memory status</dt>
            <dd className={cn('text-base font-semibold', memoryActive ? 'text-danger' : 'text-muted-foreground')}>
              {memoryActive ? 'Active' : 'Paused'}
            </dd>
          </div>
        </dl>
      </div>

      <div className="mt-auto flex flex-col gap-2">
        <button
          type="button"
          onClick={() => setPanel('sos')}
          className="flex h-11 items-center justify-center gap-2 rounded-full border border-border bg-card/80 font-semibold transition-colors hover:border-danger"
        >
          <Asterisk aria-hidden className="size-4 text-danger" />
          SOS &amp; Emergency
        </button>
        <button
          type="button"
          onClick={onSignOut}
          className="flex h-11 items-center justify-center gap-2 rounded-full border border-border bg-card/80 font-semibold text-danger transition-colors hover:bg-danger/10"
        >
          <LogOut aria-hidden className="size-4" />
          Sign out
        </button>
      </div>

      <Panel
        open={panel === 'permissions'}
        onClose={close}
        title="AI Permissions"
        description={`${activeCount} of ${permissions.length} permissions active`}
      >
        <ul className="flex flex-col divide-y divide-border">
          {permissions.map((p) => (
            <li key={p.id} className="flex items-center gap-3 py-2.5">
              <span className="flex flex-1 flex-col">
                <span className="text-sm font-semibold">{p.label}</span>
                <span className="text-xs text-muted-foreground">{p.detail}</span>
              </span>
              <Switch
                label={p.label}
                checked={p.enabled}
                onChange={(enabled) => {
                  setPermissions((prev) => prev.map((x) => (x.id === p.id ? { ...x, enabled } : x)))
                  if (p.id === 'memory') setMemoryActive(enabled)
                }}
              />
            </li>
          ))}
        </ul>
      </Panel>

      <Panel open={panel === 'logs'} onClose={close} title="AI Logs & Transparency" description="Latest of 16 log entries">
        <ol className="flex flex-col gap-2">
          {aiLogs.map((log) => (
            <li key={log.action} className="rounded-xl border border-border bg-surface/60 p-3">
              <div className="flex items-center justify-between gap-2">
                <span className="text-sm font-semibold">{log.action}</span>
                <span className="shrink-0 text-[11px] text-muted-foreground">{log.time}</span>
              </div>
              <p className="mt-0.5 text-xs text-muted-foreground">Why: {log.reason}</p>
            </li>
          ))}
        </ol>
      </Panel>

      <Panel open={panel === 'sos'} onClose={close} title="SOS & Emergency" description="Get help immediately">
        <div className="flex flex-col gap-3">
          <a
            href="tel:911"
            className="flex h-12 items-center justify-center gap-2 rounded-full bg-danger font-bold text-white"
          >
            <Phone aria-hidden className="size-4" />
            Call emergency services
          </a>
          <p className="text-center text-xs text-muted-foreground">
            Elly will share your ELLY ID with your emergency contacts.
          </p>
        </div>
      </Panel>

      <Panel open={panel === 'profile'} onClose={close} title={userName} description="ELLY ID . 100010001">
        <dl className="grid grid-cols-2 gap-3 text-sm">
          {[
            ['Plan', 'Pro Plan'],
            ['Pathway', 'User'],
            ['Business', 'ElectraWireless LLC'],
            ['Member since', '2025'],
          ].map(([k, v]) => (
            <div key={k} className="rounded-xl bg-surface/60 p-3">
              <dt className="text-xs text-muted-foreground">{k}</dt>
              <dd className="font-semibold">{v}</dd>
            </div>
          ))}
        </dl>
      </Panel>
    </section>
  )
}
