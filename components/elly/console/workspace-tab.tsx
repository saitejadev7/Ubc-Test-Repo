'use client'

import { useState } from 'react'
import { Building2, Check } from 'lucide-react'
import { cn } from '@/lib/utils'
import { integrations, recentFiles, recentProjects, workspaceModules } from '@/lib/elly-data'
import { IconTile, Panel, Segmented } from '../primitives'

type View = 'files' | 'projects' | 'integrations'

export function WorkspaceTab() {
  const [view, setView] = useState<View>('files')
  const [module, setModule] = useState<(typeof workspaceModules)[number] | null>(null)

  return (
    <div className="flex min-h-0 flex-1 flex-col gap-3">
      <section aria-label="Business profile" className="rounded-2xl bg-card/90 p-3">
        <div className="flex items-center gap-3">
          <span className="flex size-12 items-center justify-center rounded-xl bg-gradient-to-b from-[#b39dfc] to-[#8b5cf6] text-white">
            <Building2 aria-hidden className="size-6" />
          </span>
          <div className="flex flex-col">
            <h2 className="font-bold">ElectraWireless LLC</h2>
            <p className="text-xs text-muted-foreground">Business ID: EW-2025-001</p>
            <span className="mt-0.5 w-fit rounded-md bg-primary/25 px-1.5 py-0.5 text-[10px] font-bold text-primary">
              Pro Plan
            </span>
          </div>
        </div>
        <dl className="mt-3 grid grid-cols-3 divide-x divide-border border-t border-border pt-2.5">
          <div className="flex flex-col-reverse gap-0.5 pr-2">
            <dd className="flex items-center gap-1.5">
              <span className="font-bold">
                92<span className="text-xs font-normal text-muted-foreground">/100</span>
              </span>
              <span className="rounded bg-success/15 px-1 text-[9px] font-bold text-success">Excellent</span>
            </dd>
            <dt className="text-[11px] text-muted-foreground">Health Score</dt>
          </div>
          <div className="flex flex-col-reverse gap-0.5 px-3">
            <dd className="font-bold">Technology</dd>
            <dt className="text-[11px] text-muted-foreground">Industry</dt>
          </div>
          <div className="flex flex-col-reverse gap-0.5 px-3">
            <dd className="font-bold">12</dd>
            <dt className="text-[11px] text-muted-foreground">Members</dt>
          </div>
        </dl>
      </section>

      <section aria-labelledby="modules-title" className="flex flex-col gap-2">
        <h2 id="modules-title" className="text-sm font-bold">
          Workspace Modules
        </h2>
        <ul className="grid grid-cols-4 gap-2">
          {workspaceModules.map((m) => (
            <li key={m.label}>
              <button
                type="button"
                onClick={() => {
                  window.location.href = m.link;
                }}  
                className="flex h-full w-full flex-col items-center gap-1.5 rounded-2xl bg-card/90 px-1 py-2.5 text-center transition-colors hover:bg-surface"
              >
                <IconTile icon={m.icon} tone={m.tone} className="size-9 rounded-xl" />
                <span className="text-[10px] font-semibold leading-tight text-balance">{m.label}</span>
              </button>
            </li>
          ))}
        </ul>
      </section>

      <section aria-label="Workspace activity" className="flex min-h-0 flex-1 flex-col gap-2 rounded-2xl bg-card/90 p-2.5">
        <Segmented
          label="Workspace activity"
          value={view}
          onChange={setView}
          options={[
            { value: 'files', label: 'Recent Files' },
            { value: 'projects', label: 'Projects' },
            { value: 'integrations', label: 'Integrations' },
          ]}
        />
        {view === 'files' ? (
          <ul className="flex flex-col gap-2 pt-1">
            {recentFiles.map((f) => (
              <li key={f.name} className="flex items-center gap-3">
                <span
                  className={cn(
                    'flex size-8 shrink-0 items-center justify-center rounded-lg text-[9px] font-bold text-white',
                    f.color,
                  )}
                >
                  {f.badge}
                </span>
                <span className="flex flex-col">
                  <span className="text-xs font-semibold">{f.name}</span>
                  <span className="text-[10px] text-muted-foreground">{f.time}</span>
                </span>
              </li>
            ))}
          </ul>
        ) : null}
        {view === 'projects' ? (
          <ul className="flex flex-col gap-2.5 pt-1">
            {recentProjects.map((p) => (
              <li key={p.name} className="flex items-center gap-3">
                <IconTile icon={p.icon} tone={p.tone} />
                <span className="flex flex-1 flex-col gap-1">
                  <span className="flex justify-between text-xs">
                    <span className="font-semibold">{p.name}</span>
                    <span className="text-muted-foreground">{p.progress}%</span>
                  </span>
                  <span
                    role="progressbar"
                    aria-label={`${p.name} progress`}
                    aria-valuenow={p.progress}
                    aria-valuemin={0}
                    aria-valuemax={100}
                    className="h-1.5 overflow-hidden rounded-full bg-surface"
                  >
                    <span className="block h-full rounded-full bg-primary" style={{ width: `${p.progress}%` }} />
                  </span>
                </span>
              </li>
            ))}
          </ul>
        ) : null}
        {view === 'integrations' ? (
          <ul className="grid grid-cols-4 gap-2 pt-2">
            {integrations.map((i) => (
              <li key={i.name} className="flex flex-col items-center gap-1 text-center">
                <span
                  className={cn(
                    'flex size-10 items-center justify-center rounded-full text-xs font-bold text-white',
                    i.color,
                  )}
                >
                  {i.short}
                </span>
                <span className="text-[10px] font-semibold">{i.name}</span>
                <span className="flex items-center gap-0.5 text-[9px] text-success">
                  <Check aria-hidden className="size-2.5" /> Connected
                </span>
              </li>
            ))}
          </ul>
        ) : null}
      </section>

      <Panel open={Boolean(module)} onClose={() => setModule(null)} title={module?.label ?? ''} description="Workspace module">
        {module ? (
          <ul className="flex flex-col gap-2">
            {module.detail.split(', ').map((feature) => (
              <li key={feature} className="flex items-center gap-3 rounded-xl bg-surface/60 p-3">
                <IconTile icon={module.icon} tone={module.tone} />
                <span className="text-sm font-semibold">{feature}</span>
              </li>
            ))}
          </ul>
        ) : null}
      </Panel>
    </div>
  )
}
