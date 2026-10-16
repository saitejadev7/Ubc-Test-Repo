'use client'

import Image from 'next/image'
import { Bell, Brain, ChartColumn, ChevronLeft, FolderOpen } from 'lucide-react'
import { cn } from '@/lib/utils'
import { BusinessTab } from './business-tab'
import { IntelligenceTab } from './intelligence-tab'
import { WorkspaceTab } from './workspace-tab'

export type ConsoleTab = 'business' | 'intelligence' | 'workspace'

const tabs = [
  { id: 'business' as const, label: 'Business', icon: ChartColumn, title: 'ELLY Business', subtitle: 'Powered by ElectraWireless' },
  { id: 'intelligence' as const, label: 'Intelligence', icon: Brain, title: 'ELLY Intelligence', subtitle: 'AI Business Brain' },
  { id: 'workspace' as const, label: 'Workspace', icon: FolderOpen, title: 'Workspace', subtitle: 'Business Ecosystem' },
]

export function BusinessConsole({
  tab,
  onTabChange,
  onBack,
  unread,
  onOpenNotifications,
}: {
  tab: ConsoleTab
  onTabChange: (tab: ConsoleTab) => void
  onBack: () => void
  unread: number
  onOpenNotifications: () => void
}) {
  const active = tabs.find((t) => t.id === tab) ?? tabs[0]
  const ActiveIcon = active.icon

  return (
    <section
      aria-label="User Business Console"
      className="relative flex h-full flex-col bg-frame/70 animate-in fade-in slide-in-from-bottom-4 duration-500"
    >
      <div className="flex h-9 shrink-0 items-center border-b border-border bg-gradient-to-r from-transparent via-primary/15 to-transparent px-5">
        <button
          type="button"
          onClick={onBack}
          className="flex items-center gap-1 text-xs font-semibold text-primary hover:underline"
        >
          <ChevronLeft aria-hidden className="size-3.5" />
          Back to ELLY
        </button>
        <span className="ml-auto text-[10px] font-semibold uppercase tracking-wider text-muted-foreground">
          User Business Console
        </span>
      </div>

      <header className="flex shrink-0 items-center gap-3 px-4 pb-2 pt-3">
        <span
          className={cn(
            'flex size-10 items-center justify-center rounded-xl text-white',
            tab === 'workspace' ? 'bg-surface text-foreground' : 'bg-gradient-to-b from-[#9f67ff] to-[#6d28d9]',
          )}
        >
          <ActiveIcon aria-hidden className="size-5" />
        </span>
        <div className="flex min-w-0 flex-1 flex-col">
          <h1 className="text-base font-bold leading-tight">{active.title}</h1>
          <p className="text-xs text-muted-foreground">{active.subtitle}</p>
        </div>
        <button
          type="button"
          onClick={onOpenNotifications}
          aria-label={`Notifications, ${unread} unread`}
          className="relative flex size-9 items-center justify-center rounded-full transition-colors hover:bg-surface"
        >
          <Bell aria-hidden className="size-5" />
          {unread > 0 ? (
            <span className="absolute right-0.5 top-0.5 flex size-4 items-center justify-center rounded-full bg-danger text-[9px] font-bold text-white">
              {unread}
            </span>
          ) : null}
        </button>
        <Image
          src="/images/avatar.png"
          alt="Your profile"
          width={40}
          height={40}
          className="size-10 rounded-full border-2 border-foreground/80 object-cover"
        />
      </header>

      <div key={tab} className="flex min-h-0 flex-1 flex-col overflow-hidden px-4 pb-3 animate-in fade-in duration-300">
        {tab === 'business' ? <BusinessTab /> : null}
        {tab === 'intelligence' ? <IntelligenceTab /> : null}
        {tab === 'workspace' ? <WorkspaceTab /> : null}
      </div>

      <nav aria-label="Business sections" className="shrink-0 border-t border-border bg-frame">
        <ul className="grid grid-cols-3">
          {tabs.map(({ id, label, icon: Icon }) => {
            const isActive = id === tab
            return (
              <li key={id}>
                <button
                  type="button"
                  onClick={() => onTabChange(id)}
                  aria-current={isActive ? 'page' : undefined}
                  className={cn(
                    'flex w-full flex-col items-center gap-1 py-2.5 text-[11px] font-semibold transition-colors',
                    isActive ? 'text-foreground' : 'text-muted-foreground hover:text-foreground',
                  )}
                >
                  <span
                    className={cn(
                      'flex size-8 items-center justify-center rounded-full transition-colors',
                      isActive && 'bg-gradient-to-b from-[#9f67ff] to-[#6d28d9] text-white shadow-[0_0_16px_rgb(139_92_246/0.6)]',
                    )}
                  >
                    <Icon aria-hidden className="size-4" />
                  </span>
                  {label}
                </button>
              </li>
            )
          })}
        </ul>
      </nav>
    </section>
  )
}
