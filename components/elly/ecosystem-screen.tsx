'use client'

import { useState } from 'react'
import { Bike, Bot, Car, ChevronLeft, ChevronRight, Cpu, MessageSquareText, Zap } from 'lucide-react'
import { cn } from '@/lib/utils'
import { kitchenDevices } from '@/lib/elly-data'
import { Panel, Switch } from './primitives'
import { ConsoleIconCluster } from './hub-screen'

const phases = [
  { phase: 'Phase 2', label: 'E-bike Charging', icon: Bike },
  { phase: 'Phase 3', label: 'Robotics Charging', icon: Bot },
  { phase: 'Phase 4', label: 'IoT Devices', icon: Cpu },
  { phase: 'Phase 5', label: 'EV Charging', icon: Car },
]

export function EcosystemScreen({ onBack, onOpenConsole }: { onBack: () => void; onOpenConsole: () => void }) {
  const [kitchenOpen, setKitchenOpen] = useState(false)
  const [devices, setDevices] = useState<Record<string, boolean>>({ cooktop: true, kettle: false, blender: false, pan: true })
  const charging = Object.values(devices).filter(Boolean).length

  return (
    <section
      aria-labelledby="eco-title"
      className="relative flex h-full flex-col bg-frame/60 px-5 pb-6 pt-6 animate-in fade-in slide-in-from-right-6 duration-500"
    >
      <button
        type="button"
        onClick={onBack}
        aria-label="Back to Elly chat"
        className="flex size-9 items-center justify-center rounded-full bg-surface transition-colors hover:bg-primary/20"
      >
        <ChevronLeft aria-hidden className="size-4" />
      </button>
      <h2 id="eco-title" className="mt-4 text-xl font-bold">
        Wireless <span className="text-primary">Power</span> Ecosystem
      </h2>

      <h3 className="mt-6 px-0.5 font-semibold text-primary">Phases</h3>
      <div className="mt-3 rounded-3xl border border-border bg-card/80 p-4">
        <button
          type="button"
          onClick={() => setKitchenOpen(true)}
          className="flex w-full items-center gap-4 text-left"
        >
          <span className="flex size-14 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-b from-[#9f67ff] to-[#6d28d9] text-white shadow-[0_0_24px_rgb(139_92_246/0.5)]">
            <Zap aria-hidden className="size-6 fill-current" />
          </span>
          <span className="flex min-w-0 flex-1 flex-col gap-1">
            <span className="w-fit rounded-full bg-primary/25 px-2 py-0.5 text-[10px] font-bold text-primary">
              Phase 1 · Live
            </span>
            <span className="font-bold">Kitchen Appliances and Utensils</span>
            <span className="text-xs text-muted-foreground">Tap to manage Kitchen devices</span>
          </span>
          <ChevronRight aria-hidden className="size-5 shrink-0 rounded-full border border-border p-0.5 text-muted-foreground" />
        </button>

        <div className="mt-4 border-t border-border pt-3">
          <span className="text-sm font-semibold text-primary/80">Coming soon</span>
          <ul className="mt-3 grid grid-cols-4 divide-x divide-border">
            {phases.map(({ phase, label, icon: Icon }) => (
              <li key={phase} className="flex flex-col items-center gap-1 px-1 text-center opacity-70">
                <Icon aria-hidden className="size-4 text-muted-foreground" />
                <span className="text-[11px] font-bold">{phase}</span>
                <span className="text-[9px] leading-tight text-muted-foreground">{label}</span>
              </li>
            ))}
          </ul>
        </div>
      </div>

      <h3 className="mt-8 font-semibold">Quick Actions</h3>
      <div className="mt-3 grid grid-cols-2 gap-4">
        <button
          type="button"
          onClick={onOpenConsole}
          className="group relative flex h-40 flex-col items-center justify-center gap-3 overflow-hidden rounded-3xl border border-primary/50 bg-card text-center transition-transform hover:scale-[1.02] active:scale-[0.98]"
        >
          <span aria-hidden className="absolute inset-0 bg-[radial-gradient(circle_at_50%_40%,rgb(139_92_246/0.35),transparent_65%)]" />
          <span className="relative">
            <ConsoleIconCluster size="lg" />
          </span>
          <span className="relative px-2 text-sm font-bold leading-tight">User Business Console</span>
          <span className="relative -mt-2 text-[10px] text-muted-foreground">Business · Intelligence · Workspace</span>
        </button>
        <button
          type="button"
          disabled
          aria-label="InMessage, coming soon"
          className="relative flex h-40 flex-col items-center justify-center gap-3 overflow-hidden rounded-3xl border border-border bg-card/60 text-center opacity-70 blur-[1.5px]"
        >
          <span aria-hidden className="absolute inset-0 bg-[radial-gradient(circle_at_50%_40%,rgb(34_197_94/0.18),transparent_65%)]" />
          <MessageSquareText aria-hidden className="relative size-10 text-success" />
          <span className="relative text-sm font-bold">InMessage</span>
        </button>
      </div>

      <Panel
        open={kitchenOpen}
        onClose={() => setKitchenOpen(false)}
        title="Kitchen Appliances and Utensils"
        description={`${charging} of ${kitchenDevices.length} devices drawing wireless power`}
      >
        <ul className="flex flex-col gap-2">
          {kitchenDevices.map((d) => (
            <li key={d.id} className="flex items-center gap-3 rounded-xl border border-border bg-surface/60 p-3">
              <span
                className={cn(
                  'flex size-9 items-center justify-center rounded-full',
                  devices[d.id] ? 'bg-primary/20 text-primary' : 'bg-card text-muted-foreground',
                )}
              >
                <Zap aria-hidden className="size-4" />
              </span>
              <span className="flex flex-1 flex-col">
                <span className="text-sm font-semibold">{d.name}</span>
                <span className="text-xs text-muted-foreground">
                  {d.detail} · {devices[d.id] ? 'Powering' : 'Idle'}
                </span>
              </span>
              <Switch
                label={`Power ${d.name}`}
                checked={devices[d.id]}
                onChange={(on) => setDevices((prev) => ({ ...prev, [d.id]: on }))}
              />
            </li>
          ))}
        </ul>
      </Panel>
    </section>
  )
}
