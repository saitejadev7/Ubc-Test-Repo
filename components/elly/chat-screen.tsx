'use client'

import { useEffect, useRef, useState, type KeyboardEvent } from 'react'
import type { UseChatHelpers } from '@ai-sdk/react'
import type { UIMessage } from 'ai'
import { ChevronLeft, ChevronRight, Globe, Mic, Plus, RadioTower } from 'lucide-react'
import { cn } from '@/lib/utils'
import { EllyLogo } from './primitives'

type SpeechRecognitionLike = {
  lang: string
  interimResults: boolean
  onresult: ((e: { results: ArrayLike<ArrayLike<{ transcript: string }>> }) => void) | null
  onend: (() => void) | null
  start: () => void
  stop: () => void
}

export function ChatScreen({
  chat,
  onOpenHub,
  onOpenEcosystem,
}: {
  chat: Pick<UseChatHelpers<UIMessage>, 'messages' | 'sendMessage' | 'status' | 'error'>
  onOpenHub: () => void
  onOpenEcosystem: () => void
}) {
  const { messages, sendMessage, status, error } = chat
  const [input, setInput] = useState('')
  const [webSearch, setWebSearch] = useState(false)
  const [listening, setListening] = useState(false)
  const recognitionRef = useRef<SpeechRecognitionLike | null>(null)
  const endRef = useRef<HTMLDivElement>(null)
  const busy = status === 'submitted' || status === 'streaming'

  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: 'smooth', block: 'end' })
  }, [messages, status])

  function submit() {
    const text = input.trim()
    if (!text || busy) return
    sendMessage({ text: webSearch ? `${text}\n\n(Use the latest available knowledge.)` : text })
    setInput('')
  }

  function onKeyDown(e: KeyboardEvent<HTMLInputElement>) {
    if (e.key === 'Enter' && !e.nativeEvent.isComposing && e.keyCode !== 229) {
      e.preventDefault()
      submit()
    }
  }

  function toggleVoice() {
    if (listening) {
      recognitionRef.current?.stop()
      return
    }
    const w = window as unknown as {
      SpeechRecognition?: new () => SpeechRecognitionLike
      webkitSpeechRecognition?: new () => SpeechRecognitionLike
    }
    const Recognition = w.SpeechRecognition ?? w.webkitSpeechRecognition
    if (!Recognition) return
    const recognition = new Recognition()
    recognition.lang = 'en-US'
    recognition.interimResults = true
    recognition.onresult = (e) => {
      const transcript = Array.from(e.results)
        .map((r) => r[0].transcript)
        .join('')
      setInput(transcript)
    }
    recognition.onend = () => setListening(false)
    recognitionRef.current = recognition
    setListening(true)
    recognition.start()
  }

  const empty = messages.length === 0

  return (
    <section aria-label="Elly chat" className="relative flex h-full flex-col animate-in fade-in duration-500">
      <div
        aria-hidden
        className="pointer-events-none absolute left-1/2 top-1/3 h-[70%] w-[80%] -translate-x-1/2 -translate-y-1/3 rounded-full bg-primary/20 blur-3xl"
      />

      <header className="relative flex justify-center pb-4 pt-12">
        <EllyLogo />
      </header>

      <div className="relative min-h-0 flex-1 overflow-y-auto px-5">
        {empty ? (
          <div className="flex h-full flex-col items-center pt-4 text-center">
            <h2 className="text-3xl font-bold text-primary">Hello there</h2>
            <p className="mt-3 font-semibold text-primary/80">How can I help you today ?</p>
            <div className="relative mt-14 flex size-44 items-center justify-center">
              <span className="absolute inset-0 rounded-full border border-primary/25" />
              <span className="absolute inset-4 rounded-full border border-primary/30" />
              <span className="absolute inset-6 rounded-full border border-primary/40 animate-orbit-ring" />
              <span className="relative flex size-26 items-center justify-center rounded-full bg-gradient-to-b from-[#a78bfa] to-[#7c3aed] text-white animate-glow">
                <span className="absolute inset-[18%] rounded-full border border-white/25 bg-white/10" />
                <RadioTower aria-hidden className="relative size-12" />
              </span>
            </div>
          </div>
        ) : (
          <ol className="flex flex-col gap-3 pb-4" aria-live="polite">
            {messages.map((m) => (
              <li key={m.id} className={cn('flex', m.role === 'user' ? 'justify-end' : 'justify-start')}>
                <div
                  className={cn(
                    'max-w-[85%] whitespace-pre-wrap rounded-2xl px-4 py-3 text-sm leading-relaxed',
                    m.role === 'user'
                      ? 'rounded-br-md bg-gradient-to-br from-[#9f67ff] to-[#7c3aed] text-white'
                      : 'rounded-bl-md border border-border bg-card/80 text-foreground backdrop-blur',
                  )}
                >
                  {m.parts.map((part, i) =>
                    part.type === 'text' ? (
                      <span key={`${m.id}-${i}`}>
                        {m.role === 'user' ? part.text.replace('\n\n(Use the latest available knowledge.)', '') : part.text}
                      </span>
                    ) : null,
                  )}
                </div>
              </li>
            ))}
            {status === 'submitted' ? (
              <li className="flex justify-start">
                <div className="flex gap-1 rounded-2xl rounded-bl-md border border-border bg-card/80 px-4 py-4">
                  <span className="sr-only">Elly is thinking</span>
                  {[0, 150, 300].map((d) => (
                    <span
                      key={d}
                      aria-hidden
                      className="size-1.5 animate-bounce rounded-full bg-primary"
                      style={{ animationDelay: `${d}ms` }}
                    />
                  ))}
                </div>
              </li>
            ) : null}
            {error ? (
              <li className="rounded-2xl border border-danger/40 bg-danger/10 px-4 py-3 text-sm text-danger">
                Elly couldn&apos;t respond right now. Please try again.
              </li>
            ) : null}
            <div ref={endRef} />
          </ol>
        )}
      </div>

      <button
        type="button"
        onClick={onOpenHub}
        aria-label="Open ELLY Hub"
        className="absolute left-0 top-1/2 z-10 flex h-32 w-8 -translate-y-1/2 items-center justify-center rounded-r-2xl border border-l-0 border-border bg-card/80 backdrop-blur transition-colors hover:bg-surface"
      >
        <ChevronLeft aria-hidden className="size-4" />
      </button>
      <button
        type="button"
        onClick={onOpenEcosystem}
        aria-label="Open Wireless Power Ecosystem"
        className="absolute right-0 top-1/2 z-10 flex h-32 w-8 -translate-y-1/2 items-center justify-center rounded-l-2xl border border-r-0 border-border bg-card/80 backdrop-blur transition-colors hover:bg-surface"
      >
        <ChevronRight aria-hidden className="size-4" />
      </button>

      <form
        onSubmit={(e) => {
          e.preventDefault()
          submit()
        }}
        className="relative mx-4 mb-6 flex items-center gap-2 rounded-full border border-border bg-card/80 p-2 shadow-2xl backdrop-blur"
      >
        <button
          type="button"
          aria-label="Add attachment"
          className="flex size-9 shrink-0 items-center justify-center rounded-full border border-border text-muted-foreground transition-colors hover:text-foreground"
        >
          <Plus aria-hidden className="size-4" />
        </button>
        <button
          type="button"
          aria-label="Toggle web search"
          aria-pressed={webSearch}
          onClick={() => setWebSearch((v) => !v)}
          className={cn(
            'flex size-9 shrink-0 items-center justify-center rounded-full border transition-colors',
            webSearch ? 'border-primary bg-primary/20 text-primary' : 'border-border text-muted-foreground hover:text-foreground',
          )}
        >
          <Globe aria-hidden className="size-4" />
        </button>
        <label htmlFor="ask-elly" className="sr-only">
          Ask Elly
        </label>
        <input
          id="ask-elly"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          onKeyDown={onKeyDown}
          placeholder={listening ? 'Listening...' : 'Ask Elly...'}
          autoComplete="off"
          className="h-9 min-w-0 flex-1 bg-transparent px-1 text-sm outline-none placeholder:text-muted-foreground"
        />
        <button
          type="button"
          aria-label="Voice input"
          aria-pressed={listening}
          onClick={toggleVoice}
          className={cn(
            'flex size-9 shrink-0 items-center justify-center rounded-full border transition-colors',
            listening ? 'border-danger bg-danger/20 text-danger' : 'border-border text-muted-foreground hover:text-foreground',
          )}
        >
          <Mic aria-hidden className="size-4" />
        </button>
        <button
          type="submit"
          aria-label="Send"
          disabled={busy || !input.trim()}
          className="flex size-9 shrink-0 items-center justify-center rounded-full bg-gradient-to-b from-[#a78bfa] to-[#7c3aed] text-white shadow-[0_0_18px_rgb(139_92_246/0.7)] transition-opacity disabled:opacity-60"
        >
          <RadioTower aria-hidden className="size-4" />
        </button>
      </form>
    </section>
  )
}
