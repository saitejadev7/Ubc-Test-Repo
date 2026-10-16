'use client'

import { useCallback, useState } from 'react'
import { useChat } from '@ai-sdk/react'
import { cn } from '@/lib/utils'
import { notifications } from '@/lib/elly-data'
import { AmbientBackground, Panel } from './primitives'
import { SplashScreen } from './splash-screen'
import { PathwayScreen } from './pathway-screen'
import { SignInScreen } from './sign-in-screen'
import { ChatScreen } from './chat-screen'
import { HubScreen } from './hub-screen'
import { EcosystemScreen } from './ecosystem-screen'
import { BusinessConsole, type ConsoleTab } from './console/business-console'

type Screen = 'splash' | 'pathway' | 'signin' | 'chat' | 'hub' | 'ecosystem' | 'console'

export function EllyApp() {
  const [screen, setScreen] = useState<Screen>('splash')
  const [consoleTab, setConsoleTab] = useState<ConsoleTab>('business')
  const [consoleReturn, setConsoleReturn] = useState<Screen>('hub')
  const [userName, setUserName] = useState('Test User')
  const [darkMode, setDarkMode] = useState(true)
  const [notificationsOpen, setNotificationsOpen] = useState(false)
  const [unread, setUnread] = useState(notifications.length)

  const chat = useChat()

  const finishSplash = useCallback(() => setScreen('pathway'), [])

  function openConsole(from: Screen) {
    setConsoleReturn(from)
    setConsoleTab('business')
    setScreen('console')
  }

  function openNotifications() {
    setNotificationsOpen(true)
    setUnread(0)
  }

  return (
    <div className="flex h-dvh justify-center bg-background">
      <main
        className={cn(
          'relative flex h-dvh w-full max-w-md flex-col overflow-hidden border-x border-border bg-frame text-foreground transition-colors',
          !darkMode && 'elly-light',
        )}
      >
        <AmbientBackground />
        <div key={screen} className="relative flex min-h-0 flex-1 flex-col">
          {screen === 'splash' ? <SplashScreen onDone={finishSplash} /> : null}
          {screen === 'pathway' ? <PathwayScreen onSelectUser={() => setScreen('signin')} /> : null}
          {screen === 'signin' ? (
            <SignInScreen
              onBack={() => setScreen('pathway')}
              onSignIn={(name) => {
                setUserName(name)
                setScreen('chat')
              }}
            />
          ) : null}
          {screen === 'chat' ? (
            <ChatScreen
              chat={chat}
              onOpenHub={() => setScreen('hub')}
              onOpenEcosystem={() => setScreen('ecosystem')}
            />
          ) : null}
          {screen === 'hub' ? (
            <HubScreen
              userName={userName}
              darkMode={darkMode}
              onToggleDark={setDarkMode}
              onBack={() => setScreen('chat')}
              onOpenConsole={() => openConsole('hub')}
              onOpenNotifications={openNotifications}
              onSignOut={() => {
                chat.setMessages([])
                setUnread(notifications.length)
                setScreen('pathway')
              }}
            />
          ) : null}
          {screen === 'ecosystem' ? (
            <EcosystemScreen onBack={() => setScreen('chat')} onOpenConsole={() => openConsole('ecosystem')} />
          ) : null}
          {screen === 'console' ? (
            <BusinessConsole
              tab={consoleTab}
              onTabChange={setConsoleTab}
              onBack={() => setScreen(consoleReturn)}
              unread={unread}
              onOpenNotifications={openNotifications}
            />
          ) : null}
        </div>

        <Panel
          open={notificationsOpen}
          onClose={() => setNotificationsOpen(false)}
          title="Notifications"
          description="All caught up"
        >
          <ul className="flex flex-col gap-2">
            {notifications.map((n) => (
              <li key={n.title} className="flex items-start gap-3 rounded-xl bg-surface/60 p-3">
                <span aria-hidden className="mt-1.5 size-2 shrink-0 rounded-full bg-primary" />
                <span className="flex flex-col">
                  <span className="text-sm font-semibold">{n.title}</span>
                  <span className="text-xs text-muted-foreground">{n.time}</span>
                </span>
              </li>
            ))}
          </ul>
        </Panel>
      </main>
    </div>
  )
}
