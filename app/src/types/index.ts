export interface Token {
  address: string
  name: string
  symbol: string
  decimals: number
  logoURI?: string
  chainId: number
}

export interface Pool {
  id: string
  token0: Token
  token1: Token
  isStable: boolean
  reserve0: string
  reserve1: string
  totalSupply: string
  fee: number
  amplification?: number
  volume24h: string
  tvl: string
  apr: number
  pairAddress: string
}

export interface Route {
  from: string
  to: string
  stable: boolean
  pair: string
}

export interface SwapQuote {
  amountIn: string
  amountOut: string
  route: Route[]
  priceImpact: number
  fee: string
}

export interface LiquidityPosition {
  pool: Pool
  lpTokenBalance: string
  share: number
  value: string
  token0Amount: string
  token1Amount: string
}

export interface FarmPosition {
  pid: number
  pool: Pool
  stakedAmount: string
  pendingRewards: string
  apr: number
}

export interface UserStats {
  totalValueLocked: string
  totalFarmValue: string
  totalPendingRewards: string
  positions: LiquidityPosition[]
  farms: FarmPosition[]
}

export interface PriceData {
  token: string
  price: number
  change24h: number
}

export interface VolumeData {
  timestamp: number
  volume: number
}

export interface TVLData {
  timestamp: number
  tvl: number
}

export interface AnalyticsData {
  totalTVL: string
  totalVolume24h: string
  totalFees24h: string
  uniqueUsers24h: number
  totalPairs: number
  priceData: PriceData[]
  volumeChart: VolumeData[]
  tvlChart: TVLData[]
}

export interface TransactionStatus {
  hash?: string
  status: 'pending' | 'success' | 'error'
  message?: string
}

// Enums
export enum TransactionType {
  SWAP = 'swap',
  ADD_LIQUIDITY = 'add_liquidity',
  REMOVE_LIQUIDITY = 'remove_liquidity',
  STAKE = 'stake',
  UNSTAKE = 'unstake',
  HARVEST = 'harvest',
  APPROVE = 'approve'
}

export enum PoolType {
  VOLATILE = 'volatile',
  STABLE = 'stable'
}