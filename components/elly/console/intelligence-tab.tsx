'use client'

import { useRef, useState, type PointerEvent } from 'react'
import Image from 'next/image'
import { ChartLine, Hand } from 'lucide-react'
import { cn } from '@/lib/utils'
import { aiInsights, forecast, hubAreas, liveScores } from '@/lib/elly-data'
import { IconTile, Panel, Segmented, toneText } from '../primitives'

const ringColor: Record<string, string> = {
  green: 'border-success shadow-[0_0_14px_var(--success)]',
  blue: 'border-info shadow-[0_0_14px_var(--info)]',
  amber: 'border-warning shadow-[0_0_14px_var(--warning)]',
  cyan: 'border-cyan shadow-[0_0_14px_var(--cyan)]',
  violet: 'border-primary shadow-[0_0_14px_var(--primary)]',
}

function OrbitHub({ onSelect }: { onSelect: (id: string) => void }) {
  const [rotation, setRotation] = useState(-90)
  const drag = useRef<{ x: number; start: number; moved: boolean } | null>(null)

  function onPointerDown(e: PointerEvent<HTMLDivElement>) {
    drag.current = { x: e.clientX, start: rotation, moved: false }
  }
  function onPointerMove(e: PointerEvent<HTMLDivElement>) {
    if (!drag.current) return
    const dx = e.clientX - drag.current.x
    if (Math.abs(dx) > 4) {
      drag.current.moved = true
      e.currentTarget.setPointerCapture(e.pointerId)
    }
    setRotation(drag.current.start + dx * 0.6)
  }
  function onPointerUp() {
    setTimeout(() => {
      drag.current = null
    }, 0)
  }

  return (
    <div className="relative min-h-0 flex-1 [container-type:size]">
      <div
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={onPointerUp}
        onPointerCancel={onPointerUp}
        className="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 touch-none select-none"
        style={{ width: 'min(100cqw, 100cqh)', height: 'min(100cqw, 100cqh)' }}
      >
        <div aria-hidden className="absolute inset-[11%] rounded-full border border-dashed border-primary/40" />
        <div aria-hidden className="absolute inset-[30%] rounded-full bg-info/25 blur-2xl" />
        <div className="absolute inset-[31%] overflow-hidden rounded-full shadow-[0_0_40px_rgb(34_211_238/0.45)]">
          <Image src="/images/brain-globe.png" alt="" fill sizes="160px" className="object-cover" priority />
          <div className="absolute inset-0 flex flex-col items-center justify-center text-white">
            <span className="text-[clamp(1rem,7cqmin,1.75rem)] font-black tracking-tight drop-shadow-[0_2px_6px_rgb(0_0_0/0.8)]">
              ELLY
            </span>
            <span className="text-[clamp(0.55rem,3cqmin,0.75rem)] font-semibold drop-shadow-[0_1px_4px_rgb(0_0_0/0.8)]">
              AI Brain
            </span>
          </div>
        </div>

        {hubAreas.map((area, i) => {
          const angle = ((rotation + (i * 360) / hubAreas.length) * Math.PI) / 180
          const x = 50 + 39 * Math.cos(angle)
          const y = 50 + 39 * Math.sin(angle)
          const Icon = area.icon
          return (
            <button
              key={area.id}
              type="button"
              onClick={() => {
                if (!drag.current?.moved) onSelect(area.id)
              }}
              aria-label={`${area.label} insights`}
              className="absolute flex -translate-x-1/2 -translate-y-1/2 flex-col items-center gap-0.5"
              style={{ left: `${x}%`, top: `${y}%` }}
            >
              <span
                className={cn(
                  'flex items-center justify-center rounded-full border-2 bg-frame transition-transform hover:scale-110',
                  ringColor[area.tone] ?? ringColor.violet,
                  toneText[area.tone],
                )}
                style={{ width: 'clamp(30px, 11cqmin, 44px)', height: 'clamp(30px, 11cqmin, 44px)' }}
              >
                <Icon aria-hidden className="size-[45%]" />
              </span>
              <span className="text-[10px] font-semibold drop-shadow">{area.label}</span>
            </button>
          )
        })}
      </div>
    </div>
  )
}

function ForecastChart() {
  const w = 300
  const h = 96
  const max = 1200
  const step = w / 14
  const toY = (v: number) => h - (v / max) * h
  const hist = forecast.historical.map((v, i) => `${i * step},${toY(v)}`)
  const proj = forecast.projected.map((v, i) => `${(i + 7) * step},${toY(v)}`)
  const band = [
    ...forecast.upper.map((v, i) => `${(i + 7) * step},${toY(v)}`),
    ...forecast.lower.map((v, i) => `${(i + 7) * step},${toY(v)}`).reverse(),
  ]
  return (
    <figure className="flex flex-col gap-1">
      <figcaption className="sr-only">
        Revenue forecast: historical revenue grew from $210K to $580K; forecast reaches about $1.01M by next January.
      </figcaption>
      <div aria-hidden className="flex items-center gap-3 text-[10px] text-muted-foreground">
        <span className="flex items-center gap-1">
          <span className="h-0.5 w-3 bg-info" /> Historical
        </span>
        <span className="flex items-center gap-1">
          <span className="h-0.5 w-3 bg-success" /> Forecast
        </span>
        <span className="flex items-center gap-1">
          <span className="size-2 rounded-full bg-primary/60" /> Confidence
        </span>
      </div>
      <svg aria-hidden viewBox={`-4 -4 ${w + 8} ${h + 8}`} className="h-24 w-full" preserveAspectRatio="none">
        {[0, 0.25, 0.5, 0.75, 1].map((t) => (
          <line key={t} x1="0" x2={w} y1={h * t} y2={h * t} className="stroke-border" strokeWidth="0.6" />
        ))}
        <polygon points={band.join(' ')} className="fill-primary/40" />
        <polyline points={hist.join(' ')} fill="none" className="stroke-info" strokeWidth="2" strokeLinejoin="round" />
        <polyline
          points={proj.join(' ')}
          fill="none"
          className="stroke-success"
          strokeWidth="2"
          strokeDasharray="5 4"
          strokeLinejoin="round"
        />
      </svg>
      <div aria-hidden className="flex justify-between text-[9px] text-muted-foreground">
        {forecast.labels.map((l, i) => (
          <span key={`${l}-${i}`}>{l}</span>
        ))}
      </div>
    </figure>
  )
}

export function IntelligenceTab() {
  const [view, setView] = useState<'insights' | 'forecast'>('insights')
  const [selected, setSelected] = useState<string | null>(null)
  const area = hubAreas.find((a) => a.id === selected)

  return (
    <div className="flex min-h-0 flex-1 flex-col gap-2.5">
      <div>
        <h2 className="text-lg font-bold leading-tight">3D Business Intelligence Hub</h2>
        <p className="text-xs text-muted-foreground">Tap any area to explore insights</p>
      </div>

      <OrbitHub onSelect={setSelected} />
      <p className="-mt-1 flex items-center justify-center gap-1.5 text-[11px] text-muted-foreground">
        <Hand aria-hidden className="size-3.5" /> Drag to rotate • Tap to explore
      </p>

      <section aria-labelledby="live-title" className="rounded-2xl border border-border bg-card/90 p-2.5">
        <h3 id="live-title" className="mb-2 text-sm font-bold">
          Live ELLY Intelligence
        </h3>
        <ul className="grid grid-cols-5 gap-1.5">
          {liveScores.map((s) => (
            <li key={s.label} className="flex flex-col items-center gap-0.5 rounded-xl border border-border bg-surface/40 py-2">
              <IconTile icon={s.icon} tone={s.tone} className="size-6 rounded-md" iconClassName="size-3.5" />
              <span className="text-[9px] text-muted-foreground">{s.label}</span>
              <span className="text-lg font-bold leading-none">{s.score}</span>
              <span className={cn('text-[9px] font-bold', toneText[s.tone])}>{s.status}</span>
            </li>
          ))}
        </ul>
      </section>

      <section aria-label="Insights and forecast" className="flex flex-col gap-2 rounded-2xl border border-border bg-card/90 p-2.5">
        <Segmented
          label="Intelligence details"
          value={view}
          onChange={setView}
          options={[
            { value: 'insights', label: 'AI Business Insights' },
            { value: 'forecast', label: 'Forecast & Predictions' },
          ]}
        />
        {view === 'insights' ? (
          <ul className="flex flex-col gap-1.5">
            {aiInsights.map((i) => (
              <li key={i.title} className="flex items-center gap-2.5 rounded-xl border border-border bg-surface/40 px-2.5 py-1.5">
                <IconTile icon={i.icon} tone={i.tone} className="size-7 rounded-full" iconClassName="size-3.5" />
                <span className="flex min-w-0 flex-1 flex-col">
                  <span className="truncate text-xs font-semibold">{i.title}</span>
                  <span className="truncate text-[10px] text-muted-foreground">{i.detail}</span>
                </span>
                <span className="rounded-md bg-success/15 px-1.5 py-0.5 text-[10px] font-bold text-success">Positive</span>
              </li>
            ))}
          </ul>
        ) : (
          <div className="flex flex-col gap-2">
            <div className="flex items-center gap-1.5 text-xs font-semibold">
              <ChartLine aria-hidden className="size-3.5 text-info" /> Revenue Forecast
            </div>
            <ForecastChart />
            <dl className="grid grid-cols-3 gap-1.5">
              {forecast.stats.map((s) => (
                <div key={s.label} className="flex flex-col-reverse rounded-lg border border-border px-2 py-1">
                  <dt className="text-[9px] text-muted-foreground">
                    {s.label} · <span className="font-bold text-success">{s.note}</span>
                  </dt>
                  <dd className="text-sm font-bold">{s.value}</dd>
                </div>
              ))}
            </dl>
          </div>
        )}
      </section>

      <Panel
        open={Boolean(area)}
        onClose={() => setSelected(null)}
        title={area ? `${area.label} Intelligence` : ''}
        description={area ? `Score ${area.score}/100` : undefined}
      >
        {area ? (
          <div className="flex items-start gap-3 rounded-xl bg-surface/60 p-3">
            <IconTile icon={area.icon} tone={area.tone} />
            <p className="text-sm leading-relaxed">{area.insight}</p>
          </div>
        ) : null}
      </Panel>
    </div>
  )
}
