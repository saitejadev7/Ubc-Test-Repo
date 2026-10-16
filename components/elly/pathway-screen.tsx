import { Check, Factory, Landmark, User } from 'lucide-react'
import { TowerOrb } from './primitives'

const comingSoon = [
  { label: 'Industry', detail: 'Analytics, operations & enterprise tools.', icon: Factory },
  { label: 'Government', detail: 'Policy, monitoring & public intelligence.', icon: Landmark },
]

export function PathwayScreen({ onSelectUser }: { onSelectUser: () => void }) {
  return (
    <section
      aria-labelledby="pathway-title"
      className="relative flex h-full flex-col px-5 pt-10 animate-in fade-in slide-in-from-bottom-4 duration-500"
    >
      <div className="flex flex-col items-center text-center">
        <TowerOrb />
        <h1 id="pathway-title" className="mt-6 text-3xl font-bold tracking-tight text-balance">
          ElectraWireless
        </h1>
        <p className="mt-2 text-sm text-muted-foreground">Choose your intelligent pathway.</p>
      </div>

      <div className="mt-8 flex flex-col gap-4">
        <button
          type="button"
          onClick={onSelectUser}
          className="flex items-center gap-4 rounded-2xl border-2 border-primary/70 bg-primary/15 p-4 text-left shadow-[0_0_40px_rgb(139_92_246/0.25)] transition-transform hover:scale-[1.01] active:scale-[0.99]"
        >
          <span className="flex size-14 shrink-0 items-center justify-center rounded-xl bg-primary text-primary-foreground">
            <User aria-hidden className="size-6" />
          </span>
          <span className="flex min-w-0 flex-1 flex-col gap-1">
            <span className="flex items-center gap-2">
              <span className="text-lg font-bold">User</span>
              <span className="rounded-full bg-primary px-2 py-0.5 text-[10px] font-bold tracking-wider text-primary-foreground">
                ACTIVE
              </span>
            </span>
            <span className="text-sm text-muted-foreground">Business insights, operations &amp; growth.</span>
          </span>
          <span className="flex size-8 shrink-0 items-center justify-center rounded-full bg-primary text-primary-foreground">
            <Check aria-hidden className="size-4" />
          </span>
        </button>

        {comingSoon.map(({ label, detail, icon: Icon }) => (
          <div
            key={label}
            aria-label={`${label}, coming soon`}
            className="flex items-center gap-4 rounded-2xl border border-border bg-card/50 p-4 opacity-60 blur-[2px] select-none"
          >
            <span className="flex size-12 shrink-0 items-center justify-center rounded-full bg-surface text-muted-foreground">
              <Icon aria-hidden className="size-5" />
            </span>
            <span aria-hidden className="flex flex-col gap-1">
              <span className="flex items-center gap-2">
                <span className="font-bold">{label}</span>
                <span className="rounded-full bg-surface px-2 py-0.5 text-[9px] font-bold tracking-wider text-muted-foreground">
                  COMING SOON
                </span>
              </span>
              <span className="text-xs text-muted-foreground">{detail}</span>
            </span>
          </div>
        ))}
      </div>

      <footer className="mt-auto flex items-center justify-center gap-2 pb-6 text-xs text-muted-foreground">
        <a href="#" className="hover:text-foreground">
          Privacy
        </a>
        <span aria-hidden>•</span>
        <a href="#" className="hover:text-foreground">
          Terms
        </a>
        <span aria-hidden>•</span>
        <a href="#" className="hover:text-foreground">
          Help
        </a>
      </footer>
    </section>
  )
}
