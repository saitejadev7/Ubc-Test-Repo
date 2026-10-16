'use client'

import { useState, type FormEvent } from 'react'
import { ChevronLeft, Eye, EyeOff, Lock, Mail, User } from 'lucide-react'
import { TowerOrb } from './primitives'

function AppleIcon() {
  return (
    <svg aria-hidden viewBox="0 0 24 24" className="size-4 fill-current">
      <path d="M16.36 12.62c-.02-2.3 1.88-3.4 1.96-3.46-1.07-1.56-2.73-1.78-3.32-1.8-1.41-.14-2.76.83-3.48.83-.72 0-1.82-.81-3-.79-1.54.02-2.97.9-3.76 2.28-1.6 2.78-.41 6.9 1.15 9.16.76 1.1 1.67 2.34 2.86 2.3 1.15-.05 1.58-.74 2.97-.74 1.38 0 1.77.74 2.98.72 1.23-.02 2.01-1.12 2.76-2.23.87-1.28 1.23-2.52 1.25-2.58-.03-.01-2.4-.92-2.42-3.66l.05-.03ZM14.1 5.86c.63-.77 1.06-1.83.94-2.89-.91.04-2.01.61-2.66 1.37-.58.67-1.09 1.75-.96 2.79 1.02.08 2.05-.52 2.68-1.27Z" />
    </svg>
  )
}

function FacebookIcon() {
  return (
    <svg aria-hidden viewBox="0 0 24 24" className="size-5">
      <circle cx="12" cy="12" r="11" fill="#1877f2" />
      <path
        fill="#fff"
        d="M15.12 15.47 15.6 12.4h-2.94v-2c0-.84.41-1.66 1.73-1.66h1.34V6.13s-1.22-.21-2.38-.21c-2.43 0-4.02 1.47-4.02 4.14v2.34H6.64v3.07h2.69V23h3.33v-7.53h2.46Z"
      />
    </svg>
  )
}

const inputWrap =
  'flex items-center gap-3 rounded-xl bg-background/70 px-4 ring-1 ring-transparent transition focus-within:ring-primary'

export function SignInScreen({
  onBack,
  onSignIn,
}: {
  onBack: () => void
  onSignIn: (name: string) => void
}) {
  const [mode, setMode] = useState<'signin' | 'signup'>('signin')
  const [showPassword, setShowPassword] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')

  function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const data = new FormData(e.currentTarget)
    const identity = String(data.get('identity') ?? '').trim()
    const password = String(data.get('password') ?? '')
    const fullName = String(data.get('fullName') ?? '').trim()

    if (!identity || !password) {
      setError('Please enter your email or phone and password.')
      return
    }
    if (password.length < 6) {
      setError('Password must be at least 6 characters.')
      return
    }
    if (mode === 'signup' && !fullName) {
      setError('Please enter your full name.')
      return
    }
    setError('')
    const fallback = identity.split('@')[0]
    onSignIn(fullName || fallback.charAt(0).toUpperCase() + fallback.slice(1))
  }

  const isSignup = mode === 'signup'

  return (
    <section
      aria-labelledby="signin-title"
      className="relative flex h-full flex-col px-5 pb-5 pt-3 animate-in fade-in slide-in-from-right-4 duration-500"
    >
      <button
        type="button"
        onClick={onBack}
        aria-label="Go back"
        className="flex size-11 items-center justify-center rounded-full bg-surface/80 text-foreground transition-colors hover:bg-surface"
      >
        <ChevronLeft aria-hidden className="size-5" />
      </button>

      <div className="flex flex-col items-center text-center">
        <TowerOrb size="sm" />
        <h1 id="signin-title" className="mt-4 text-2xl font-bold tracking-tight">
          {isSignup ? 'Create Account' : 'Welcome Back'}
        </h1>
        <p className="mt-1 text-sm text-muted-foreground">
          {isSignup ? 'Join Elly and unlock your intelligent hub.' : 'Sign in to access your intelligent hub.'}
        </p>
      </div>

      <form
        noValidate
        onSubmit={handleSubmit}
        className="mt-5 flex flex-col gap-3 rounded-3xl border border-border bg-card/70 p-5 backdrop-blur"
      >
        {isSignup ? (
          <div className="flex flex-col gap-1.5">
            <label htmlFor="fullName" className="text-[11px] font-bold tracking-wider text-muted-foreground">
              FULL NAME
            </label>
            <div className={inputWrap}>
              <User aria-hidden className="size-4 text-primary" />
              <input
                id="fullName"
                name="fullName"
                autoComplete="name"
                placeholder="Jane Doe"
                className="h-11 w-full bg-transparent text-sm outline-none placeholder:text-muted-foreground/60"
              />
            </div>
          </div>
        ) : null}

        <div className="flex flex-col gap-1.5">
          <label htmlFor="identity" className="text-[11px] font-bold tracking-wider text-muted-foreground">
            EMAIL OR PHONE
          </label>
          <div className={inputWrap}>
            <Mail aria-hidden className="size-4 text-primary" />
            <input
              id="identity"
              name="identity"
              autoComplete="username"
              placeholder="user@example.com"
              className="h-11 w-full bg-transparent text-sm outline-none placeholder:text-muted-foreground/60"
            />
          </div>
        </div>

        <div className="flex flex-col gap-1.5">
          <label htmlFor="password" className="text-[11px] font-bold tracking-wider text-muted-foreground">
            PASSWORD
          </label>
          <div className={inputWrap}>
            <Lock aria-hidden className="size-4 text-primary" />
            <input
              id="password"
              name="password"
              type={showPassword ? 'text' : 'password'}
              autoComplete={isSignup ? 'new-password' : 'current-password'}
              placeholder="••••••••"
              className="h-11 w-full bg-transparent text-sm outline-none placeholder:text-muted-foreground/60"
            />
            <button
              type="button"
              onClick={() => setShowPassword((v) => !v)}
              aria-label={showPassword ? 'Hide password' : 'Show password'}
              className="text-primary"
            >
              {showPassword ? <Eye aria-hidden className="size-4" /> : <EyeOff aria-hidden className="size-4" />}
            </button>
          </div>
        </div>

        {!isSignup ? (
          <button
            type="button"
            onClick={() => setNotice('Password reset link will be sent to your email.')}
            className="self-end text-xs font-semibold text-primary hover:underline"
          >
            Forgot Password?
          </button>
        ) : null}

        <p role="alert" className="min-h-4 text-xs text-danger">
          {error || <span className="text-muted-foreground">{notice}</span>}
        </p>

        <button
          type="submit"
          className="h-12 rounded-full bg-gradient-to-r from-[#a855f7] to-accent text-base font-bold text-white shadow-[0_8px_30px_rgb(193_62_224/0.35)] transition-transform active:scale-[0.98]"
        >
          {isSignup ? 'Create Account' : 'Sign In'}
        </button>
        <button
          type="button"
          onClick={() => onSignIn('Test User')}
          className="h-12 rounded-full border border-primary/60 text-base font-bold transition-colors hover:bg-primary/10"
        >
          Test
        </button>
      </form>

      <div className="mt-4 flex items-center gap-3 text-xs text-muted-foreground">
        <span className="h-px flex-1 bg-border" />
        or continue with
        <span className="h-px flex-1 bg-border" />
      </div>

      <div className="mt-3 flex justify-center gap-4">
        {[
          { label: 'Continue with Apple', content: <AppleIcon /> },
          { label: 'Continue with Google', content: <span className="font-bold text-danger">G</span> },
          { label: 'Continue with Facebook', content: <FacebookIcon /> },
        ].map((p) => (
          <button
            key={p.label}
            type="button"
            aria-label={p.label}
            onClick={() => setNotice(`${p.label.replace('Continue with ', '')} sign-in is coming soon.`)}
            className="flex size-12 items-center justify-center rounded-full border border-border bg-background/60 transition-colors hover:bg-surface"
          >
            {p.content}
          </button>
        ))}
      </div>

      <p className="mt-auto pt-3 text-center text-sm text-muted-foreground">
        {isSignup ? 'Already have an account? ' : "Don't have an account? "}
        <button
          type="button"
          onClick={() => {
            setMode(isSignup ? 'signin' : 'signup')
            setError('')
            setNotice('')
          }}
          className="font-bold text-accent hover:underline"
        >
          {isSignup ? 'Sign In' : 'Create Account'}
        </button>
      </p>
    </section>
  )
}
