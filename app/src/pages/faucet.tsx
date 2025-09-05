'use client'

import { useState } from 'react'
import { useAccount, useWriteContract } from 'wagmi'
import { parseUnits } from 'viem'
import { Droplets, Coins } from 'lucide-react'
import toast from 'react-hot-toast'

// Mock ERC20 ABI for faucet function
const FAUCET_ABI = [
  {
    name: 'faucet',
    type: 'function',
    stateMutability: 'nonpayable',
    inputs: [{ name: 'amount', type: 'uint256' }],
    outputs: [],
  },
  {
    name: 'balanceOf',
    type: 'function',
    stateMutability: 'view',
    inputs: [{ name: 'account', type: 'address' }],
    outputs: [{ name: '', type: 'uint256' }],
  },
] as const

const MOCK_TOKENS = [
  {
    address: process.env.NEXT_PUBLIC_SOMX_TOKEN_ADDRESS || '',
    name: 'SomniSwap Token',
    symbol: 'SOMX',
    decimals: 18,
  },
  {
    address: process.env.NEXT_PUBLIC_USDC_ADDRESS || '',
    name: 'USD Coin',
    symbol: 'USDC',
    decimals: 6,
  },
  {
    address: process.env.NEXT_PUBLIC_USDT_ADDRESS || '',
    name: 'Tether USD',
    symbol: 'USDT',
    decimals: 6,
  },
  {
    address: process.env.NEXT_PUBLIC_WETH_ADDRESS || '',
    name: 'Wrapped Ethereum',
    symbol: 'WETH',
    decimals: 18,
  },
]

export default function FaucetPage() {
  const { address, isConnected } = useAccount()
  const { writeContract } = useWriteContract()
  const [isLoading, setIsLoading] = useState<string | null>(null)

  const handleFaucet = async (token: typeof MOCK_TOKENS[0]) => {
    if (!isConnected || !address) {
      toast.error('Please connect your wallet')
      return
    }

    setIsLoading(token.symbol)

    try {
      const amount = token.symbol === 'USDC' || token.symbol === 'USDT' 
        ? parseUnits('1000', token.decimals) // 1000 USDC/USDT
        : parseUnits('100', token.decimals)   // 100 SOMX/WETH

      await writeContract({
        address: token.address as `0x${string}`,
        abi: FAUCET_ABI,
        functionName: 'faucet',
        args: [amount],
      })

      toast.success(`${token.symbol} tokens sent to your wallet!`)
    } catch (error: any) {
      console.error('Faucet error:', error)
      toast.error(error.message || 'Failed to get tokens from faucet')
    } finally {
      setIsLoading(null)
    }
  }

  return (
    <div className="container mx-auto px-4 py-8">
      <div className="text-center mb-8">
        <div className="flex items-center justify-center space-x-2 mb-4">
          <Droplets className="w-8 h-8 text-somnia-400" />
          <h1 className="text-4xl font-bold text-gradient">Token Faucet</h1>
        </div>
        <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
          Get test tokens for SomniSwap testing on localhost
        </p>
      </div>

      {!isConnected ? (
        <div className="text-center">
          <div className="card max-w-md mx-auto">
            <p className="mb-4">Please connect your wallet to use the faucet</p>
          </div>
        </div>
      ) : (
        <div className="max-w-4xl mx-auto">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {MOCK_TOKENS.filter(token => token.address).map((token) => (
              <div key={token.address} className="card">
                <div className="flex items-center justify-between mb-4">
                  <div className="flex items-center space-x-3">
                    <div className="w-12 h-12 rounded-full bg-gradient-to-r from-somnia-400 to-blue-500 flex items-center justify-center">
                      <Coins className="w-6 h-6 text-white" />
                    </div>
                    <div>
                      <h3 className="text-lg font-semibold">{token.name}</h3>
                      <p className="text-muted-foreground">{token.symbol}</p>
                    </div>
                  </div>
                </div>

                <div className="space-y-2 mb-4">
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Amount per request:</span>
                    <span>
                      {token.symbol === 'USDC' || token.symbol === 'USDT' ? '1,000' : '100'} {token.symbol}
                    </span>
                  </div>
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Contract:</span>
                    <span className="font-mono text-xs">
                      {token.address.slice(0, 6)}...{token.address.slice(-4)}
                    </span>
                  </div>
                </div>

                <button
                  onClick={() => handleFaucet(token)}
                  disabled={isLoading === token.symbol}
                  className="w-full button-primary disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isLoading === token.symbol ? 'Requesting...' : `Get ${token.symbol}`}
                </button>
              </div>
            ))}
          </div>

          <div className="mt-12 card">
            <h3 className="text-xl font-semibold mb-4">Testing Instructions</h3>
            <div className="space-y-4 text-muted-foreground">
              <div>
                <strong className="text-foreground">1. Get Test Tokens:</strong>
                <p>Click the buttons above to receive test tokens in your wallet</p>
              </div>
              <div>
                <strong className="text-foreground">2. Start Swapping:</strong>
                <p>Go to the Swap page and trade between different tokens</p>
              </div>
              <div>
                <strong className="text-foreground">3. Provide Liquidity:</strong>
                <p>Add liquidity to pools on the Pools page to earn trading fees</p>
              </div>
              <div>
                <strong className="text-foreground">4. Farm Rewards:</strong>
                <p>Stake your LP tokens in farms to earn SOMX rewards</p>
              </div>
            </div>
          </div>

          <div className="mt-8 p-4 bg-somnia-500/10 border border-somnia-500/20 rounded-lg">
            <div className="flex items-start space-x-2">
              <div className="w-2 h-2 bg-somnia-400 rounded-full mt-2"></div>
              <div className="text-sm">
                <strong>Note:</strong> This faucet only works on localhost (Chain ID: 31337). 
                Make sure you're connected to the Hardhat Local network.
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}