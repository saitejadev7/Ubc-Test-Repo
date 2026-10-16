'use client'

import { useEffect, useRef, type ReactNode } from 'react'
import { RadioTower, X } from 'lucide-react'
import { cn } from '@/lib/utils'

export type Tone = 'violet' | 'green' | 'amber' | 'red' | 'blue' | 'cyan' | 'pink'

export const toneClasses: Record<Tone, string> = {
  violet: 'bg-primary/15 text-primary',
  green: 'bg-success/15 text-success',
  amber: 'bg-warning/15 text-warning',
  red: 'bg-danger/15 text-danger',
  blue: 'bg-info/15 text-info',
  cyan: 'bg-cyan/15 text-cyan',
  pink: 'bg-accent/15 text-accent',
}

export const toneText: Record<Tone, string> = {
  violet: 'text-primary',
  green: 'text-success',
  amber: 'text-warning',
  red: 'text-danger',
  blue: 'text-info',
  cyan: 'text-cyan',
  pink: 'text-accent',
}

export function IconTile({
  icon: Icon,
  tone,
  className,
  iconClassName,
}: {
  icon: React.ComponentType<{ className?: string; 'aria-hidden'?: boolean }>
  tone: Tone
  className?: string
  iconClassName?: string
}) {
  return (
    <span
      className={cn(
        'flex size-8 shrink-0 items-center justify-center rounded-lg',
        toneClasses[tone],
        className,
      )}
    >
      <Icon aria-hidden className={cn('size-4', iconClassName)} />
    </span>
  )
}

export function TowerOrb({ size = 'md', className }: { size?: 'sm' | 'md' | 'lg'; className?: string }) {
  const sizes = {
    sm: 'size-16 [&_svg]:size-7',
    md: 'size-20 [&_svg]:size-9',
    lg: 'size-24 [&_svg]:size-11',
  }
  return (
    <div
      className={cn(
        'relative flex shrink-0 items-center justify-center rounded-full bg-gradient-to-b from-[#a78bfa] to-[#7c3aed] text-white animate-glow',
        sizes[size],
        className,
      )}
    >
      <span aria-hidden className="absolute inset-[18%] rounded-full border border-white/25 bg-white/10" />
      <RadioTower aria-hidden className="relative" />
    </div>
  )
}

export function EllyLogo({ className }: { className?: string }) {
  return (
    <p className={cn('flex items-center gap-[3px] text-2xl font-black tracking-tight', className)} aria-label="ELLY">
      <span aria-hidden className="flex h-[18px] w-[18px] flex-col justify-between">
        <span className="h-[4px] rounded-sm bg-primary" />
        <span className="h-[4px] rounded-sm bg-foreground" />
        <span className="h-[4px] rounded-sm bg-primary" />
      </span>
      <span aria-hidden>LLY</span>
    </p>
  )
}

const dots = [
  { top: '8%', left: '86%', delay: '0s' },
  { top: '22%', left: '9%', delay: '1.2s' },
  { top: '45%', left: '60%', delay: '2.4s' },
  { top: '69%', left: '82%', delay: '0.6s' },
  { top: '81%', left: '21%', delay: '1.8s' },
  { top: '91%', left: '6%', delay: '3s' },
]

export function AmbientBackground() {
  return (
    <div aria-hidden className="pointer-events-none absolute inset-0 overflow-hidden">
      <div className="absolute -left-24 -top-16 size-80 rounded-full bg-primary/20 blur-3xl" />
      <div className="absolute -right-20 top-1/4 size-72 rounded-full bg-accent/15 blur-3xl" />
      <div className="absolute -bottom-24 left-1/2 size-96 -translate-x-1/2 rounded-full bg-primary/15 blur-3xl" />
      {dots.map((d) => (
        <span
          key={d.top + d.left}
          className="absolute size-1.5 rounded-full bg-foreground/40 animate-float"
          style={{ top: d.top, left: d.left, animationDelay: d.delay }}
        />
      ))}
    </div>
  )
}

export function Panel({
  open,
  title,
  description,
  onClose,
  children,
}: {
  open: boolean
  title: string
  description?: string
  onClose: () => void
  children: ReactNode
}) {
  const closeRef = useRef<HTMLButtonElement>(null)

  useEffect(() => {
    if (!open) return
    closeRef.current?.focus()
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [open, onClose])

  if (!open) return null

  return (
    <div className="absolute inset-0 z-50 flex flex-col justify-end">
      <button
        type="button"
        aria-label="Close panel"
        tabIndex={-1}
        onClick={onClose}
        className="absolute inset-0 bg-black/60 backdrop-blur-sm animate-in fade-in"
      />
      <div
        role="dialog"
        aria-modal="true"
        aria-label={title}
        className="relative flex max-h-[85%] flex-col rounded-t-3xl border-t border-border bg-card shadow-2xl animate-in slide-in-from-bottom duration-300"
      >
        <div className="flex items-start justify-between gap-4 px-5 pb-3 pt-5">
          <div>
            <h2 className="text-lg font-bold">{title}</h2>
            {description ? <p className="text-sm text-muted-foreground">{description}</p> : null}
          </div>
          <button
            ref={closeRef}
            type="button"
            onClick={onClose}
            aria-label="Close"
            className="flex size-9 items-center justify-center rounded-full bg-surface text-muted-foreground transition-colors hover:text-foreground"
          >
            <X aria-hidden className="size-4" />
          </button>
        </div>
        <div className="min-h-0 overflow-y-auto px-5 pb-6">{children}</div>
      </div>
    </div>
  )
}

export function Segmented<T extends string>({
  value,
  onChange,
  options,
  label,
}: {
  value: T
  onChange: (value: T) => void
  options: { value: T; label: string }[]
  label: string
}) {
  return (
    <div role="tablist" aria-label={label} className="flex gap-1 rounded-xl bg-surface p-1">
      {options.map((o) => (
        <button
          key={o.value}
          type="button"
          role="tab"
          aria-selected={value === o.value}
          onClick={() => onChange(o.value)}
          className={cn(
            'flex-1 rounded-lg px-2 py-1.5 text-xs font-semibold transition-colors',
            value === o.value
              ? 'bg-primary text-primary-foreground shadow'
              : 'text-muted-foreground hover:text-foreground',
          )}
        >
          {o.label}
        </button>
      ))}
    </div>
  )
}

export function Switch({
  checked,
  onChange,
  label,
}: {
  checked: boolean
  onChange: (checked: boolean) => void
  label: string
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      aria-label={label}
      onClick={() => onChange(!checked)}
      className={cn(
        'relative inline-flex h-6 w-11 shrink-0 items-center rounded-full transition-colors',
        checked ? 'bg-primary shadow-[0_0_14px_rgb(139_92_246/0.6)]' : 'bg-surface',
      )}
    >
      <span
        className={cn(
          'inline-block size-5 rounded-full bg-white shadow transition-transform',
          checked ? 'translate-x-[22px]' : 'translate-x-0.5',
        )}
      />
    </button>
  )
}
