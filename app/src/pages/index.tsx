'use client'

import { useState, useEffect } from 'react'
import { ArrowUpDown, Settings, Info, Zap } from 'lucide-react'
import { useAccount, useBalance } from 'wagmi'
import { useSwapStore } from '../stores'
import { formatTokenAmount, formatUSD } from '../utils/format'
import clsx from 'clsx'
import toast from 'react-hot-toast'

// Mock token data - in production this would come from a token list
const MOCK_TOKENS = [
  {
    address: process.env.NEXT_PUBLIC_SOMX_TOKEN_ADDRESS || '0x0000000000000000000000000000000000000000',
    name: 'SomniSwap Token',
    symbol: 'SOMX',
    decimals: 18,
    logoURI: '/tokens/somx.png',
    chainId: 31337,
  },
  {
    address: process.env.NEXT_PUBLIC_USDC_ADDRESS || '0x1234567890123456789012345678901234567890',
    name: 'USD Coin',
    symbol: 'USDC',
    decimals: 6,
    logoURI: '/tokens/usdc.png',
    chainId: 31337,
  },
  {
    address: process.env.NEXT_PUBLIC_USDT_ADDRESS || '0x2345678901234567890123456789012345678901',
    name: 'Tether USD',
    symbol: 'USDT',
    decimals: 6,
    logoURI: '/tokens/usdt.png',
    chainId: 31337,
  },
  {
    address: process.env.NEXT_PUBLIC_WETH_ADDRESS || '0x3456789012345678901234567890123456789012',
    name: 'Wrapped Ethereum',
    symbol: 'WETH',
    decimals: 18,
    logoURI: '/tokens/weth.png',
    chainId: 31337,
  },
]

function TokenSelector({ 
  selectedToken, 
  onSelect, 
  otherToken,
  label 
}: {
  selectedToken: any
  onSelect: (token: any) => void
  otherToken: any
  label: string
}) {
  const [isOpen, setIsOpen] = useState(false)
  
  return (
    <div className="relative">
      <button
        onClick={() => setIsOpen(!isOpen)}
        className="flex items-center space-x-2 bg-secondary hover:bg-secondary/80 px-3 py-2 rounded-lg transition-colors"
      >
        {selectedToken ? (
          <>
            <div className="w-6 h-6 rounded-full bg-gradient-to-r from-somnia-400 to-blue-500" />
            <span className="font-medium">{selectedToken.symbol}</span>
          </>
        ) : (
          <span className="text-muted-foreground">Select Token</span>
        )}
        <ArrowUpDown className="w-4 h-4" />
      </button>
      
      {isOpen && (
        <div className="absolute top-full mt-1 left-0 right-0 bg-card border border-border rounded-lg shadow-lg z-10">
          <div className="p-2">
            <div className="text-sm text-muted-foreground mb-2">{label}</div>
            {MOCK_TOKENS.filter(token => token.address !== otherToken?.address).map((token) => (
              <button
                key={token.address}
                onClick={() => {
                  onSelect(token)
                  setIsOpen(false)
                }}
                className="w-full flex items-center space-x-3 p-2 hover:bg-accent rounded-lg transition-colors"
              >
                <div className="w-8 h-8 rounded-full bg-gradient-to-r from-somnia-400 to-blue-500" />
                <div className="text-left">
                  <div className="font-medium">{token.symbol}</div>
                  <div className="text-sm text-muted-foreground">{token.name}</div>
                </div>
              </button>
            ))}
          </div>
        </div>
      )}
    </div>
  )
}

function SwapCard() {
  const { address, isConnected } = useAccount()
  const {
    tokenIn,
    tokenOut,
    amountIn,
    amountOut,
    quote,
    isLoading,
    error,
    slippage,
    setTokenIn,
    setTokenOut,
    setAmountIn,
    setAmountOut,
    swapTokens,
    setQuote,
    setError,
  } = useSwapStore()

  // Mock balance data
  const balance = useBalance({
    address,
    token: tokenIn?.address as `0x${string}`,
  })

  const handleSwap = async () => {
    if (!isConnected) {
      toast.error('Please connect your wallet')
      return
    }
    
    if (!tokenIn || !tokenOut) {
      toast.error('Please select tokens')
      return
    }
    
    if (!amountIn || parseFloat(amountIn) <= 0) {
      toast.error('Please enter an amount')
      return
    }

    // Mock swap execution
    toast.loading('Executing swap...', { duration: 2000 })
    setTimeout(() => {
      toast.success('Swap completed!')
      setAmountIn('')
      setAmountOut('')
    }, 2000)
  }

  const handleMaxClick = () => {
    if (balance.data) {
      const maxAmount = formatTokenAmount(balance.data.value, balance.data.decimals, 6)
      setAmountIn(maxAmount)
    }
  }

  // Mock quote calculation
  useEffect(() => {
    if (tokenIn && tokenOut && amountIn && parseFloat(amountIn) > 0) {
      // Simulate API call delay
      const timer = setTimeout(() => {
        const mockRate = 0.998 // 0.2% fee
        const calculatedOut = (parseFloat(amountIn) * mockRate).toString()
        setAmountOut(calculatedOut)
        setQuote({
          amountIn,
          amountOut: calculatedOut,
          route: [],
          priceImpact: 0.1,
          fee: '0.2%',
        })
      }, 500)
      
      return () => clearTimeout(timer)
    }
  }, [tokenIn, tokenOut, amountIn, setAmountOut, setQuote])

  return (
    <div className="card max-w-md mx-auto">
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-xl font-semibold">Swap</h2>
        <button className="p-2 hover:bg-accent rounded-lg transition-colors">
          <Settings className="w-5 h-5" />
        </button>
      </div>

      {/* From */}
      <div className="space-y-4">
        <div className="bg-accent/50 rounded-lg p-4">
          <div className="flex justify-between items-center mb-2">
            <span className="text-sm text-muted-foreground">From</span>
            {balance.data && (
              <button
                onClick={handleMaxClick}
                className="text-sm text-somnia-400 hover:text-somnia-300"
              >
                Balance: {formatTokenAmount(balance.data.value, balance.data.decimals)}
              </button>
            )}
          </div>
          <div className="flex items-center space-x-3">
            <input
              type="text"
              placeholder="0.0"
              value={amountIn}
              onChange={(e) => setAmountIn(e.target.value)}
              className="flex-1 bg-transparent text-2xl font-medium placeholder:text-muted-foreground focus:outline-none"
            />
            <TokenSelector
              selectedToken={tokenIn}
              onSelect={setTokenIn}
              otherToken={tokenOut}
              label="You pay"
            />
          </div>
          {tokenIn && amountIn && (
            <div className="text-right text-sm text-muted-foreground mt-1">
              ≈ {formatUSD(parseFloat(amountIn) * 1.5)} {/* Mock USD value */}
            </div>
          )}
        </div>

        {/* Swap button */}
        <div className="flex justify-center">
          <button
            onClick={swapTokens}
            className="p-2 bg-accent hover:bg-accent/80 rounded-full transition-colors"
          >
            <ArrowUpDown className="w-5 h-5" />
          </button>
        </div>

        {/* To */}
        <div className="bg-accent/50 rounded-lg p-4">
          <div className="flex justify-between items-center mb-2">
            <span className="text-sm text-muted-foreground">To (estimated)</span>
          </div>
          <div className="flex items-center space-x-3">
            <input
              type="text"
              placeholder="0.0"
              value={amountOut}
              readOnly
              className="flex-1 bg-transparent text-2xl font-medium placeholder:text-muted-foreground focus:outline-none"
            />
            <TokenSelector
              selectedToken={tokenOut}
              onSelect={setTokenOut}
              otherToken={tokenIn}
              label="You receive"
            />
          </div>
          {tokenOut && amountOut && (
            <div className="text-right text-sm text-muted-foreground mt-1">
              ≈ {formatUSD(parseFloat(amountOut) * 1.5)} {/* Mock USD value */}
            </div>
          )}
        </div>
      </div>

      {/* Quote info */}
      {quote && (
        <div className="mt-4 p-3 bg-accent/30 rounded-lg space-y-2">
          <div className="flex justify-between text-sm">
            <span className="text-muted-foreground">Rate</span>
            <span>1 {tokenIn?.symbol} = {(parseFloat(amountOut) / parseFloat(amountIn)).toFixed(4)} {tokenOut?.symbol}</span>
          </div>
          <div className="flex justify-between text-sm">
            <span className="text-muted-foreground">Fee</span>
            <span>{quote.fee}</span>
          </div>
          <div className="flex justify-between text-sm">
            <span className="text-muted-foreground">Price Impact</span>
            <span className="text-green-400">{quote.priceImpact.toFixed(2)}%</span>
          </div>
          <div className="flex justify-between text-sm">
            <span className="text-muted-foreground">Minimum received</span>
            <span>{(parseFloat(amountOut) * (100 - slippage) / 100).toFixed(4)} {tokenOut?.symbol}</span>
          </div>
        </div>
      )}

      {error && (
        <div className="mt-4 p-3 bg-destructive/10 border border-destructive/20 rounded-lg">
          <div className="flex items-center space-x-2 text-destructive">
            <Info className="w-4 h-4" />
            <span className="text-sm">{error}</span>
          </div>
        </div>
      )}

      {/* Swap button */}
      <button
        onClick={handleSwap}
        disabled={!tokenIn || !tokenOut || !amountIn || parseFloat(amountIn) <= 0 || isLoading}
        className={clsx(
          'w-full mt-6 py-3 px-4 rounded-lg font-medium transition-all duration-200',
          'disabled:opacity-50 disabled:cursor-not-allowed',
          !isConnected
            ? 'bg-somnia-600 hover:bg-somnia-700 text-white'
            : 'button-primary'
        )}
      >
        {!isConnected ? 'Connect Wallet' : 
         isLoading ? 'Swapping...' : 
         !tokenIn || !tokenOut ? 'Select Tokens' :
         !amountIn || parseFloat(amountIn) <= 0 ? 'Enter Amount' :
         'Swap'}
      </button>
    </div>
  )
}

export default function SwapPage() {
  return (
    <div className="container mx-auto px-4 py-8">
      <div className="text-center mb-8">
        <div className="flex items-center justify-center space-x-2 mb-4">
          <Zap className="w-8 h-8 text-somnia-400" />
          <h1 className="text-4xl font-bold text-gradient">Lightning-Fast Swaps</h1>
        </div>
        <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
          Experience sub-second swaps with minimal slippage on Somnia's high-speed infrastructure
        </p>
      </div>

      <SwapCard />

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mt-12 max-w-4xl mx-auto">
        <div className="text-center p-6 bg-card/50 rounded-lg border border-border">
          <div className="text-2xl font-bold text-somnia-400">$2.4M</div>
          <div className="text-muted-foreground">24h Volume</div>
        </div>
        <div className="text-center p-6 bg-card/50 rounded-lg border border-border">
          <div className="text-2xl font-bold text-somnia-400">$12.8M</div>
          <div className="text-muted-foreground">Total TVL</div>
        </div>
        <div className="text-center p-6 bg-card/50 rounded-lg border border-border">
          <div className="text-2xl font-bold text-somnia-400">0.8s</div>
          <div className="text-muted-foreground">Avg Confirmation</div>
        </div>
      </div>
    </div>
  )
}