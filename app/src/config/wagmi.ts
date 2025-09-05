import { http, createConfig } from 'wagmi'
import { mainnet, sepolia } from 'wagmi/chains'
import { connectkit } from 'connectkit'
import { createPublicClient } from 'viem'

// Define local hardhat network
export const hardhatLocal = {
  id: 31337,
  name: 'Hardhat Local',
  network: 'hardhat',
  nativeCurrency: {
    decimals: 18,
    name: 'Ether',
    symbol: 'ETH',
  },
  rpcUrls: {
    public: { http: ['http://localhost:8545'] },
    default: { http: ['http://localhost:8545'] },
  },
  blockExplorers: {
    default: { name: 'Local Explorer', url: 'http://localhost:8545' },
  },
} as const

// Define Somnia networks
export const somniaTestnet = {
  id: 50312,
  name: 'Somnia Testnet',
  network: 'somnia-testnet',
  nativeCurrency: {
    decimals: 18,
    name: 'Somnia',
    symbol: 'SOM',
  },
  rpcUrls: {
    public: { http: ['https://rpc-testnet.somnia.network'] },
    default: { http: ['https://rpc-testnet.somnia.network'] },
  },
  blockExplorers: {
    default: { name: 'Somnia Testnet Explorer', url: 'https://testnet-explorer.somnia.network' },
  },
} as const

export const somniaMainnet = {
  id: 5031,
  name: 'Somnia',
  network: 'somnia',
  nativeCurrency: {
    decimals: 18,
    name: 'Somnia',
    symbol: 'SOM',
  },
  rpcUrls: {
    public: { http: ['https://rpc.somnia.network'] },
    default: { http: ['https://rpc.somnia.network'] },
  },
  blockExplorers: {
    default: { name: 'Somnia Explorer', url: 'https://explorer.somnia.network' },
  },
} as const

const chains = [hardhatLocal, somniaTestnet, somniaMainnet, mainnet, sepolia] as const

export const config = createConfig({
  chains,
  connectors: [connectkit()],
  transports: {
    [hardhatLocal.id]: http(),
    [somniaTestnet.id]: http(),
    [somniaMainnet.id]: http(),
    [mainnet.id]: http(),
    [sepolia.id]: http(),
  },
})

// Contract addresses
export const CONTRACT_ADDRESSES = {
  [hardhatLocal.id]: {
    factory: process.env.NEXT_PUBLIC_FACTORY_ADDRESS || '',
    router: process.env.NEXT_PUBLIC_ROUTER_ADDRESS || '',
    masterChef: process.env.NEXT_PUBLIC_MASTERCHEF_ADDRESS || '',
    somxToken: process.env.NEXT_PUBLIC_SOMX_TOKEN_ADDRESS || '',
  },
  [somniaTestnet.id]: {
    factory: process.env.NEXT_PUBLIC_FACTORY_ADDRESS || '',
    router: process.env.NEXT_PUBLIC_ROUTER_ADDRESS || '',
    masterChef: process.env.NEXT_PUBLIC_MASTERCHEF_ADDRESS || '',
    somxToken: process.env.NEXT_PUBLIC_SOMX_TOKEN_ADDRESS || '',
  },
  [somniaMainnet.id]: {
    factory: process.env.NEXT_PUBLIC_FACTORY_ADDRESS || '',
    router: process.env.NEXT_PUBLIC_ROUTER_ADDRESS || '',
    masterChef: process.env.NEXT_PUBLIC_MASTERCHEF_ADDRESS || '',
    somxToken: process.env.NEXT_PUBLIC_SOMX_TOKEN_ADDRESS || '',
  },
} as const

// Public clients
export const publicClient = createPublicClient({
  chain: hardhatLocal,
  transport: http(),
})

declare module 'wagmi' {
  interface Register {
    config: typeof config
  }
}