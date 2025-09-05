import { formatUnits, parseUnits } from 'viem'
import { Token } from '../types'

// Format token amount with proper decimals
export function formatTokenAmount(
  amount: string | bigint,
  decimals: number = 18,
  displayDecimals: number = 4
): string {
  const formatted = formatUnits(BigInt(amount), decimals)
  const num = parseFloat(formatted)
  
  if (num === 0) return '0'
  if (num < 0.0001) return '<0.0001'
  
  return num.toLocaleString(undefined, {
    minimumFractionDigits: 0,
    maximumFractionDigits: displayDecimals,
  })
}

// Parse token amount to bigint
export function parseTokenAmount(amount: string, decimals: number = 18): bigint {
  try {
    return parseUnits(amount, decimals)
  } catch {
    return BigInt(0)
  }
}

// Format USD value
export function formatUSD(value: number | string): string {
  const num = typeof value === 'string' ? parseFloat(value) : value
  
  if (num === 0) return '$0.00'
  if (num < 0.01) return '<$0.01'
  
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(num)
}

// Format percentage
export function formatPercentage(value: number, decimals: number = 2): string {
  return `${value.toFixed(decimals)}%`
}

// Format large numbers with suffixes
export function formatLargeNumber(value: number): string {
  if (value >= 1e9) {
    return `${(value / 1e9).toFixed(2)}B`
  } else if (value >= 1e6) {
    return `${(value / 1e6).toFixed(2)}M`
  } else if (value >= 1e3) {
    return `${(value / 1e3).toFixed(2)}K`
  }
  return value.toFixed(2)
}

// Shorten address
export function shortenAddress(address: string, chars: number = 4): string {
  if (!address) return ''
  return `${address.slice(0, chars + 2)}...${address.slice(-chars)}`
}

// Shorten tx hash
export function shortenTxHash(hash: string, chars: number = 6): string {
  if (!hash) return ''
  return `${hash.slice(0, chars + 2)}...${hash.slice(-chars)}`
}

// Calculate price impact
export function calculatePriceImpact(
  amountIn: string,
  amountOut: string,
  reserveIn: string,
  reserveOut: string
): number {
  const amountInBig = parseFloat(amountIn)
  const amountOutBig = parseFloat(amountOut)
  const reserveInBig = parseFloat(reserveIn)
  const reserveOutBig = parseFloat(reserveOut)
  
  if (amountInBig === 0 || reserveInBig === 0 || reserveOutBig === 0) {
    return 0
  }
  
  const priceBeforeSwap = reserveOutBig / reserveInBig
  const priceAfterSwap = amountOutBig / amountInBig
  
  return ((priceBeforeSwap - priceAfterSwap) / priceBeforeSwap) * 100
}

// Get price impact color
export function getPriceImpactColor(priceImpact: number): string {
  if (priceImpact < 1) return 'text-green-400'
  if (priceImpact < 3) return 'text-yellow-400'
  if (priceImpact < 5) return 'text-orange-400'
  return 'text-red-400'
}

// Validate address
export function isValidAddress(address: string): boolean {
  return /^0x[a-fA-F0-9]{40}$/.test(address)
}

// Get explorer URL
export function getExplorerUrl(chainId: number, hash: string, type: 'tx' | 'address' = 'tx'): string {
  const baseUrls: Record<number, string> = {
    50312: 'https://testnet-explorer.somnia.network',
    5031: 'https://explorer.somnia.network',
    1: 'https://etherscan.io',
    11155111: 'https://sepolia.etherscan.io',
  }
  
  const baseUrl = baseUrls[chainId]
  if (!baseUrl) return ''
  
  return `${baseUrl}/${type}/${hash}`
}

// Debounce function
export function debounce<T extends (...args: any[]) => any>(
  func: T,
  wait: number
): (...args: Parameters<T>) => void {
  let timeout: NodeJS.Timeout
  
  return (...args: Parameters<T>) => {
    clearTimeout(timeout)
    timeout = setTimeout(() => func(...args), wait)
  }
}

// Sleep utility
export function sleep(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms))
}

// Generate random ID
export function generateId(): string {
  return Math.random().toString(36).substr(2, 9)
}

// Token list utilities
export function findTokenByAddress(tokens: Token[], address: string): Token | undefined {
  return tokens.find(token => token.address.toLowerCase() === address.toLowerCase())
}

export function findTokenBySymbol(tokens: Token[], symbol: string): Token | undefined {
  return tokens.find(token => token.symbol.toLowerCase() === symbol.toLowerCase())
}

// Sort tokens alphabetically
export function sortTokens(tokenA: Token, tokenB: Token): [Token, Token] {
  return tokenA.address.toLowerCase() < tokenB.address.toLowerCase() 
    ? [tokenA, tokenB] 
    : [tokenB, tokenA]
}

// Calculate APR from rewards
export function calculateAPR(
  rewardsPerSecond: number,
  totalStaked: number,
  tokenPrice: number,
  rewardTokenPrice: number
): number {
  if (totalStaked === 0 || tokenPrice === 0) return 0
  
  const rewardsPerYear = rewardsPerSecond * 365 * 24 * 60 * 60
  const rewardValuePerYear = rewardsPerYear * rewardTokenPrice
  const totalStakedValue = totalStaked * tokenPrice
  
  return (rewardValuePerYear / totalStakedValue) * 100
}

// Check if amounts are equal (with tolerance for floating point precision)
export function amountsEqual(a: string, b: string, tolerance: number = 1e-6): boolean {
  return Math.abs(parseFloat(a) - parseFloat(b)) < tolerance
}

// Format time duration
export function formatDuration(seconds: number): string {
  const days = Math.floor(seconds / (24 * 3600))
  const hours = Math.floor((seconds % (24 * 3600)) / 3600)
  const minutes = Math.floor((seconds % 3600) / 60)
  
  if (days > 0) return `${days}d ${hours}h`
  if (hours > 0) return `${hours}h ${minutes}m`
  return `${minutes}m`
}

// Get time ago string
export function timeAgo(timestamp: number): string {
  const now = Date.now() / 1000
  const diff = now - timestamp
  
  if (diff < 60) return 'just now'
  if (diff < 3600) return `${Math.floor(diff / 60)}m ago`
  if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`
  return `${Math.floor(diff / 86400)}d ago`
}