import { create } from 'zustand'
import { devtools } from 'zustand/middleware'
import { Token, Pool, SwapQuote, TransactionStatus } from '../types'

interface SwapStore {
  // Tokens
  tokenIn: Token | null
  tokenOut: Token | null
  amountIn: string
  amountOut: string
  
  // Quote and routing
  quote: SwapQuote | null
  isLoading: boolean
  error: string | null
  
  // Slippage and deadline
  slippage: number
  deadline: number
  
  // Transaction
  transaction: TransactionStatus | null
  
  // Actions
  setTokenIn: (token: Token | null) => void
  setTokenOut: (token: Token | null) => void
  setAmountIn: (amount: string) => void
  setAmountOut: (amount: string) => void
  setQuote: (quote: SwapQuote | null) => void
  setLoading: (loading: boolean) => void
  setError: (error: string | null) => void
  setSlippage: (slippage: number) => void
  setDeadline: (deadline: number) => void
  setTransaction: (transaction: TransactionStatus | null) => void
  swapTokens: () => void
  reset: () => void
}

export const useSwapStore = create<SwapStore>()(
  devtools(
    (set, get) => ({
      // Initial state
      tokenIn: null,
      tokenOut: null,
      amountIn: '',
      amountOut: '',
      quote: null,
      isLoading: false,
      error: null,
      slippage: 0.5, // 0.5%
      deadline: 20, // 20 minutes
      transaction: null,

      // Actions
      setTokenIn: (token) => set({ tokenIn: token }),
      setTokenOut: (token) => set({ tokenOut: token }),
      setAmountIn: (amount) => set({ amountIn: amount }),
      setAmountOut: (amount) => set({ amountOut: amount }),
      setQuote: (quote) => set({ quote }),
      setLoading: (loading) => set({ isLoading: loading }),
      setError: (error) => set({ error }),
      setSlippage: (slippage) => set({ slippage }),
      setDeadline: (deadline) => set({ deadline }),
      setTransaction: (transaction) => set({ transaction }),
      
      swapTokens: () => {
        const { tokenIn, tokenOut } = get()
        set({
          tokenIn: tokenOut,
          tokenOut: tokenIn,
          amountIn: '',
          amountOut: '',
          quote: null,
        })
      },
      
      reset: () => set({
        tokenIn: null,
        tokenOut: null,
        amountIn: '',
        amountOut: '',
        quote: null,
        isLoading: false,
        error: null,
        transaction: null,
      }),
    }),
    { name: 'swap-store' }
  )
)

interface LiquidityStore {
  // Pool selection
  selectedPool: Pool | null
  token0: Token | null
  token1: Token | null
  isStable: boolean
  
  // Amounts
  amount0: string
  amount1: string
  
  // LP tokens
  lpTokenAmount: string
  removePercentage: number
  
  // State
  isLoading: boolean
  error: string | null
  transaction: TransactionStatus | null
  
  // Actions
  setSelectedPool: (pool: Pool | null) => void
  setToken0: (token: Token | null) => void
  setToken1: (token: Token | null) => void
  setIsStable: (isStable: boolean) => void
  setAmount0: (amount: string) => void
  setAmount1: (amount: string) => void
  setLPTokenAmount: (amount: string) => void
  setRemovePercentage: (percentage: number) => void
  setLoading: (loading: boolean) => void
  setError: (error: string | null) => void
  setTransaction: (transaction: TransactionStatus | null) => void
  reset: () => void
}

export const useLiquidityStore = create<LiquidityStore>()(
  devtools(
    (set) => ({
      // Initial state
      selectedPool: null,
      token0: null,
      token1: null,
      isStable: false,
      amount0: '',
      amount1: '',
      lpTokenAmount: '',
      removePercentage: 0,
      isLoading: false,
      error: null,
      transaction: null,

      // Actions
      setSelectedPool: (pool) => set({ selectedPool: pool }),
      setToken0: (token) => set({ token0: token }),
      setToken1: (token) => set({ token1: token }),
      setIsStable: (isStable) => set({ isStable }),
      setAmount0: (amount) => set({ amount0: amount }),
      setAmount1: (amount) => set({ amount1: amount }),
      setLPTokenAmount: (amount) => set({ lpTokenAmount: amount }),
      setRemovePercentage: (percentage) => set({ removePercentage: percentage }),
      setLoading: (loading) => set({ isLoading: loading }),
      setError: (error) => set({ error }),
      setTransaction: (transaction) => set({ transaction }),
      
      reset: () => set({
        selectedPool: null,
        token0: null,
        token1: null,
        isStable: false,
        amount0: '',
        amount1: '',
        lpTokenAmount: '',
        removePercentage: 0,
        isLoading: false,
        error: null,
        transaction: null,
      }),
    }),
    { name: 'liquidity-store' }
  )
)

interface AppStore {
  // UI state
  sidebarOpen: boolean
  theme: 'light' | 'dark'
  
  // Modals
  walletModalOpen: boolean
  settingsModalOpen: boolean
  
  // Actions
  setSidebarOpen: (open: boolean) => void
  setTheme: (theme: 'light' | 'dark') => void
  setWalletModalOpen: (open: boolean) => void
  setSettingsModalOpen: (open: boolean) => void
}

export const useAppStore = create<AppStore>()(
  devtools(
    (set) => ({
      // Initial state
      sidebarOpen: false,
      theme: 'dark',
      walletModalOpen: false,
      settingsModalOpen: false,

      // Actions
      setSidebarOpen: (open) => set({ sidebarOpen: open }),
      setTheme: (theme) => set({ theme }),
      setWalletModalOpen: (open) => set({ walletModalOpen: open }),
      setSettingsModalOpen: (open) => set({ settingsModalOpen: open }),
    }),
    { name: 'app-store' }
  )
)