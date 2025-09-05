# SomniSwap — High‑Speed DEX on Somnia

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![TypeScript](https://img.shields.io/badge/TypeScript-007ACC?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![Solidity](https://img.shields.io/badge/Solidity-363636?logo=solidity&logoColor=white)](https://soliditylang.org/)

**Tagline:** Near‑instant swaps, low slippage, yield‑boosted liquidity — fully on Somnia.

## 🚀 Quick Start

```bash
# Clone and install dependencies
git clone https://github.com/somniswap/somniswap
cd somniswap

# Run setup script
./scripts/setup.sh

# Update .env with your private key
vim .env

# Deploy contracts to testnet
./scripts/deploy.sh

# Start frontend development server
pnpm dev

# Run tests
pnpm test
```

## 🌟 Features

- **⚡ Lightning Fast**: Sub-second confirmation times on Somnia
- **💧 Dual Pool Types**: Volatile (x*y=k) and StableSwap (amplified curve)
- **🧠 Smart Router**: Auto-routes via optimal paths with multi-hop support
- **🌾 Yield Farming**: LP rewards via MasterChef with SOMX token incentives
- **📊 Real-time Analytics**: Comprehensive TVL, volume, and APR tracking
- **⛽ Gasless UX**: Optional Account Abstraction for sponsored transactions

## 🏗️ Architecture

### Smart Contracts

- **SomniFactory**: Creates and indexes all pools
- **SomniPairVolatile**: Constant product AMM (x*y=k)
- **SomniPairStable**: Amplified invariant for stable assets
- **SomniRouter**: Swap routing and liquidity management
- **MasterChef**: LP token staking and reward distribution
- **Rewarder**: Secondary reward stream support

### Pool Types

1. **Volatile Pools**: For uncorrelated assets (e.g., SOMI/USDC)
2. **Stable Pools**: For correlated assets (e.g., USDC/USDT) with minimal slippage

### Fee Structure

- **Volatile Pools**: 0.2% - 0.3%
- **Stable Pools**: 0.01% - 0.05%
- **Protocol Fee**: 0-10% of swap fees (governance controlled)

## 📁 Project Structure

```
somniswap/
├── contracts/           # Smart contracts
│   ├── src/            # Contract source files
│   ├── test/           # Contract tests
│   ├── deploy/         # Deployment scripts
│   └── scripts/        # Utility scripts
├── app/                # Next.js frontend
├── subgraph/           # The Graph protocol indexing
├── packages/
│   └── ui/             # Shared UI components
└── README.md
```

## 🔧 Development

### Prerequisites

- Node.js 18+
- pnpm
- Git

### Environment Setup

1. Copy environment file:
```bash
cp .env.example .env
```

2. Fill in your private key and RPC endpoints:
```env
PRIVATE_KEY=your_private_key_here
SOMNIA_TESTNET_RPC=https://rpc-testnet.somnia.network
SOMNIA_MAINNET_RPC=https://rpc.somnia.network
```

### Contract Development

```bash
# Install dependencies
pnpm -C contracts install

# Compile contracts
pnpm -C contracts build

# Run tests
pnpm -C contracts test

# Deploy to testnet
pnpm -C contracts deploy:testnet
```

### Frontend Development

```bash
# Install dependencies
pnpm -C app install

# Start development server
pnpm -C app dev

# Build for production
pnpm -C app build
```

### Subgraph Development

```bash
# Install dependencies
pnpm -C subgraph install

# Generate types
pnpm -C subgraph codegen

# Build subgraph
pnpm -C subgraph build

# Deploy to hosted service
pnpm -C subgraph deploy
```

## 🌐 Network Information

### Somnia Testnet
- **Chain ID**: 50312
- **RPC**: https://rpc-testnet.somnia.network
- **Explorer**: https://testnet-explorer.somnia.network

### Somnia Mainnet
- **Chain ID**: 5031
- **RPC**: https://rpc.somnia.network
- **Explorer**: https://explorer.somnia.network

## 📋 Deployed Contracts

### Testnet (Chain ID: 50312)
```
Factory: TBD
Router: TBD
MasterChef: TBD
SOMX Token: TBD
```

### Mainnet (Chain ID: 5031)
```
Factory: TBD
Router: TBD
MasterChef: TBD
SOMX Token: TBD
```

## 🎯 User Guide

### Swapping Tokens

1. Connect your wallet to Somnia network
2. Select tokens to swap
3. Enter amount and review quote
4. Confirm transaction
5. Receive tokens in <1 second

### Providing Liquidity

1. Choose a trading pair
2. Deposit both tokens in equal value
3. Receive LP tokens representing your share
4. Optionally stake LP tokens for additional rewards

### Yield Farming

1. Provide liquidity to eligible pools
2. Stake your LP tokens in the farm
3. Earn SOMX rewards over time
4. Harvest rewards anytime

## 🔒 Security

- **Audited Math**: Battle-tested AMM formulas
- **Reentrancy Protection**: All state-changing functions protected
- **Oracle Safety**: Internal TWAP for manipulation resistance
- **Circuit Breakers**: Emergency pause functionality
- **Timelock**: Critical parameter changes require time delay

## 🧪 Testing

```bash
# Run all tests
pnpm test

# Run specific test file
pnpm -C contracts test:unit test/SomniFactory.test.ts

# Run integration tests
pnpm -C contracts test:integration

# Generate coverage report
pnpm -C contracts coverage
```

## 📊 Analytics

Access real-time DEX analytics:
- Total Value Locked (TVL)
- 24h Trading Volume
- Fee Revenue
- Top Trading Pairs
- Liquidity Provider APRs

## 🚨 Risks & Disclaimers

- **Smart Contract Risk**: Code is unaudited for hackathon purposes
- **Impermanent Loss**: LP positions subject to impermanent loss
- **Testnet Only**: Demo version for hackathon submission
- **No Investment Advice**: Educational purposes only

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Somnia Network** for providing high-speed infrastructure
- **Uniswap** and **Curve** for AMM inspiration
- **The Graph** for indexing infrastructure
- **OpenZeppelin** for secure contract libraries

## 📞 Support

- **Documentation**: [docs.somniswap.com](https://docs.somniswap.com)
- **Discord**: [discord.gg/somniswap](https://discord.gg/somniswap)
- **Twitter**: [@SomniSwap](https://twitter.com/SomniSwap)
- **Email**: hello@somniswap.com

---

**Built with ❤️ for the Somnia Hackathon**