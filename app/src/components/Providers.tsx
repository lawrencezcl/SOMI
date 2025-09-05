'use client'

import { WagmiProvider } from 'wagmi'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { ConnectKitProvider } from 'connectkit'
import { Toaster } from 'react-hot-toast'
import { config } from '../config/wagmi'

const queryClient = new QueryClient()

export function Providers({ children }: { children: React.ReactNode }) {
  return (
    <WagmiProvider config={config}>
      <QueryClientProvider client={queryClient}>
        <ConnectKitProvider
          theme="midnight"
          mode="dark"
          customTheme={{
            '--ck-font-family': '"Inter", sans-serif',
            '--ck-border-radius': '8px',
            '--ck-primary-button-border-radius': '8px',
            '--ck-secondary-button-border-radius': '8px',
            '--ck-primary-button-color': '#0ea5e9',
            '--ck-primary-button-background': 'linear-gradient(135deg, #0ea5e9, #3b82f6)',
            '--ck-primary-button-hover-background': 'linear-gradient(135deg, #0284c7, #2563eb)',
          }}
        >
          {children}
          <Toaster
            position="top-right"
            toastOptions={{
              duration: 4000,
              style: {
                background: 'hsl(var(--card))',
                color: 'hsl(var(--card-foreground))',
                border: '1px solid hsl(var(--border))',
                borderRadius: '8px',
              },
              success: {
                iconTheme: {
                  primary: '#10b981',
                  secondary: 'white',
                },
              },
              error: {
                iconTheme: {
                  primary: '#ef4444',
                  secondary: 'white',
                },
              },
            }}
          />
        </ConnectKitProvider>
      </QueryClientProvider>
    </WagmiProvider>
  )
}