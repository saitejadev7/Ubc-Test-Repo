'use client'

import { useState } from 'react'
import { ArrowDown, ArrowUp, ChevronRight, Star } from 'lucide-react'
import { activityItems, attentionItems, categories, metrics } from '@/lib/elly-data'
import { IconTile, Panel, Segmented, toneText } from '../primitives'

function Sparkline({ points }: { points: number[] }) {
  const max = Math.max(...points)
  const min = Math.min(...points)
  const d = points
    .map((p, i) => {
      const x = (i / (points.length - 1)) * 60
      const y = 22 - ((p - min) / (max - min || 1)) * 20
      return `${i === 0 ? 'M' : 'L'}${x.toFixed(1)},${y.toFixed(1)}`
    })
    .join(' ')
  return (
    <svg aria-hidden viewBox="0 0 60 24" className="h-5 w-14 text-success">
      <path d={d} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

function HealthRing({ score }: { score: number }) {
  const r = 30
  const c = 2 * Math.PI * r
  return (
    <div className="relative size-[76px] shrink-0">
      <svg aria-hidden viewBox="0 0 76 76" className="size-full -rotate-90">
        <circle cx="38" cy="38" r={r} fill="none" strokeWidth="7" className="stroke-surface" />
        <circle
          cx="38"
          cy="38"
          r={r}
          fill="none"
          strokeWidth="7"
          strokeLinecap="round"
          strokeDasharray={c}
          strokeDashoffset={c * (1 - score / 100)}
          className="stroke-success"
        />
      </svg>
      <div className="absolute inset-0 flex flex-col items-center justify-center">
        <span className="text-2xl font-bold leading-none">{score}</span>
        <span className="text-[10px] text-muted-foreground">/100</span>
      </div>
    </div>
  )
}

type ListView = 'attention' | 'activity'

export function BusinessTab() {
  const [view, setView] = useState<ListView>('attention')
  const [panel, setPanel] = useState<ListView | 'categories' | null>(null)
  const today = new Intl.DateTimeFormat('en-US', { month: 'long', day: 'numeric', year: 'numeric' }).format(new Date())

  return (
    <div className="flex min-h-0 flex-1 flex-col gap-2.5">
      <div>
        <h2 className="text-lg font-bold leading-tight">Business Overview</h2>
        <p suppressHydrationWarning className="text-xs text-muted-foreground">
          Today, {today}
        </p>
      </div>

      <section aria-labelledby="health-title" className="flex items-center gap-4 rounded-2xl bg-card/90 p-3">
        <HealthRing score={92} />
        <div className="flex min-w-0 flex-1 flex-col gap-1">
          <h3 id="health-title" className="text-sm font-semibold">
            Business Health Score
          </h3>
          <div className="flex flex-wrap items-center gap-2">
            <span className="flex items-center gap-1 rounded-md bg-success/15 px-2 py-0.5 text-sm font-bold text-success">
              Excellent <Star aria-hidden className="size-3" />
            </span>
            <span className="flex items-center gap-1 text-xs font-bold text-success">
              <ArrowUp aria-hidden className="size-3" /> 8 pts
              <span className="font-normal text-muted-foreground">vs last week</span>
            </span>
          </div>
          <p className="text-xs text-muted-foreground">Your business is performing great!</p>
        </div>
      </section>

      <section aria-label="Key metrics" className="grid grid-cols-2 gap-2.5">
        {metrics.map((m) => (
          <div key={m.label} className="flex flex-col gap-1 rounded-2xl bg-card/90 p-3">
            <div className="flex items-center justify-between">
              <p className="text-[11px] text-muted-foreground">{m.label}</p>
              <IconTile icon={m.icon} tone={m.tone} className="size-6 rounded-md" iconClassName="size-3.5" />
            </div>
            <p className="text-base font-bold leading-tight">
              {m.value} {m.unit ? <span className="text-xs font-normal text-muted-foreground">{m.unit}</span> : null}
            </p>
            {m.spark ? (
              <div className="flex items-end justify-between">
                <span className="flex items-center gap-0.5 text-[11px] font-bold text-success">
                  <ArrowUp aria-hidden className="size-3" />
                  {m.change}
                </span>
                <Sparkline points={m.spark} />
              </div>
            ) : (
              <div
                role="progressbar"
                aria-label="Runway toward 24 month target"
                aria-valuenow={m.progress}
                aria-valuemin={0}
                aria-valuemax={100}
                className="mt-1.5 h-1.5 overflow-hidden rounded-full bg-surface"
              >
                <div className="h-full rounded-full bg-primary" style={{ width: `${m.progress}%` }} />
              </div>
            )}
          </div>
        ))}
      </section>

      <section aria-labelledby="categories-title" className="flex flex-col gap-1.5">
        <div className="flex items-center justify-between">
          <h2 id="categories-title" className="text-sm font-bold">
            Business Categories
          </h2>
          <button
            type="button"
            onClick={() => setPanel('categories')}
            className="flex items-center text-xs font-semibold text-primary hover:underline"
          >
            Manage <ChevronRight aria-hidden className="size-3.5" />
          </button>
        </div>
        <ul className="grid grid-cols-5 gap-1.5">
          {categories.map((c) => (
            <li key={c.label}>
              <button
                type="button"
                onClick={() => setPanel('categories')}
                className="flex w-full flex-col items-center gap-1 rounded-xl bg-card/90 px-1 py-2 transition-colors hover:bg-surface"
              >
                <IconTile icon={c.icon} tone={c.tone} className="size-7" iconClassName="size-3.5" />
                <span className="line-clamp-1 w-full text-center text-[9px] font-semibold leading-tight">{c.label}</span>
              </button>
            </li>
          ))}
        </ul>
      </section>

      <section aria-label="Updates" className="flex min-h-0 flex-1 flex-col gap-2 rounded-2xl bg-card/90 p-2.5">
        <div className="flex items-center gap-2">
          <div className="flex-1">
            <Segmented
              label="Business updates"
              value={view}
              onChange={setView}
              options={[
                { value: 'attention', label: `Needs Attention (${attentionItems.length})` },
                { value: 'activity', label: 'Recent Activity' },
              ]}
            />
          </div>
          <button
            type="button"
            onClick={() => setPanel(view)}
            className="flex items-center text-xs font-semibold text-primary hover:underline"
          >
            View All <ChevronRight aria-hidden className="size-3.5" />
          </button>
        </div>
        <ul className="flex min-h-0 flex-1 flex-col divide-y divide-border overflow-hidden">
          {view === 'attention'
            ? attentionItems.slice(0, 3).map((a) => (
                <li key={a.title} className="flex items-center gap-3 py-1.5">
                  <IconTile icon={a.icon} tone={a.tone} />
                  <span className="flex min-w-0 flex-1 flex-col">
                    <span className="truncate text-xs font-semibold">{a.title}</span>
                    <span className="text-[11px] text-muted-foreground">{a.detail}</span>
                  </span>
                  {a.tone === 'red' ? (
                    <ArrowDown aria-hidden className={`size-4 ${toneText[a.tone]}`} />
                  ) : (
                    <ArrowUp aria-hidden className={`size-4 ${toneText[a.tone]}`} />
                  )}
                </li>
              ))
            : activityItems.slice(0, 3).map((a) => (
                <li key={a.title} className="flex items-center gap-3 py-1.5">
                  <IconTile icon={a.icon} tone={a.tone} />
                  <span className="flex min-w-0 flex-1 flex-col">
                    <span className="truncate text-xs font-semibold">{a.title}</span>
                    <span className="text-[11px] text-muted-foreground">{a.time}</span>
                  </span>
                  {a.amount ? <span className="text-xs font-bold">{a.amount}</span> : null}
                </li>
              ))}
        </ul>
      </section>

      <Panel open={panel === 'attention'} onClose={() => setPanel(null)} title="Needs Attention">
        <ul className="flex flex-col gap-2">
          {attentionItems.map((a) => (
            <li key={a.title} className="flex items-center gap-3 rounded-xl bg-surface/60 p-3">
              <IconTile icon={a.icon} tone={a.tone} />
              <span className="flex flex-col">
                <span className="text-sm font-semibold">{a.title}</span>
                <span className="text-xs text-muted-foreground">{a.detail}</span>
              </span>
            </li>
          ))}
        </ul>
      </Panel>
      <Panel open={panel === 'activity'} onClose={() => setPanel(null)} title="Recent Activity">
        <ul className="flex flex-col gap-2">
          {activityItems.map((a) => (
            <li key={a.title} className="flex items-center gap-3 rounded-xl bg-surface/60 p-3">
              <IconTile icon={a.icon} tone={a.tone} />
              <span className="flex min-w-0 flex-1 flex-col">
                <span className="text-sm font-semibold">{a.title}</span>
                <span className="text-xs text-muted-foreground">{a.time}</span>
              </span>
              {a.amount ? <span className="text-xs font-bold">{a.amount}</span> : null}
            </li>
          ))}
        </ul>
      </Panel>
      <Panel open={panel === 'categories'} onClose={() => setPanel(null)} title="Business Categories">
        <ul className="grid grid-cols-2 gap-2">
          {categories.map((c) => (
            <li key={c.label} className="flex items-center gap-3 rounded-xl bg-surface/60 p-3">
              <IconTile icon={c.icon} tone={c.tone} />
              <span className="text-xs font-semibold">{c.label}</span>
            </li>
          ))}
        </ul>
      </Panel>
    </div>
  )
}
