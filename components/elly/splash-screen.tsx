'use client'

import { useEffect, useState } from 'react'
import { cn } from '@/lib/utils'

export function SplashScreen({ onDone }: { onDone: () => void }) {
  const [step, setStep] = useState(0)

  useEffect(() => {
    const interval = setInterval(() => setStep((s) => Math.min(s + 1, 2)), 900)
    const timeout = setTimeout(onDone, 2800)
    return () => {
      clearInterval(interval)
      clearTimeout(timeout)
    }
  }, [onDone])

  return (
    <button
      type="button"
      onClick={onDone}
      aria-label="Elly, powered by ElectraWireless. Tap to continue"
      className="relative flex h-full w-full flex-col items-center px-6 text-center animate-in fade-in duration-500"
    >
      <div className="flex flex-1 flex-col items-center justify-center gap-10">
        <div className="relative flex size-24 items-center justify-center rounded-full border border-primary/60 bg-gradient-to-br from-[#6d28d9] to-[#4f46e5] animate-glow">
          <span className="absolute inset-0 rounded-full border border-primary/40 animate-orbit-ring" />
          <span className="size-3 rounded-full bg-white shadow-[0_0_16px_6px_rgb(255_255_255/0.6)]" />
        </div>
        <div className="flex flex-col items-center gap-2 pt-24">
          <h1 className="text-4xl font-bold tracking-tight">Elly</h1>
          <p className="text-sm text-muted-foreground">
            powered by <span className="font-bold text-accent">ElectraWireless</span>
          </p>
        </div>
      </div>
      <div aria-hidden className="flex gap-2 pb-12">
        {[0, 1, 2].map((i) => (
          <span
            key={i}
            className={cn(
              'size-2 rounded-full transition-colors duration-500',
              i <= step ? 'bg-accent' : 'bg-foreground/25',
            )}
          />
        ))}
      </div>
    </button>
  )
}
