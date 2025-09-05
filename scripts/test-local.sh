#!/bin/bash

# SomniSwap Complete Local Test Script
# This script deploys, tests, and starts the full stack locally

set -e

echo "🚀 SomniSwap Complete Local Test"
echo "================================="

# Check if dependencies are installed
echo "📦 Checking dependencies..."
if ! command -v pnpm &> /dev/null; then
    echo "❌ pnpm is required but not installed. Please install pnpm first."
    exit 1
fi

# Navigate to root directory
cd "$(dirname "$0")/.."

# Install root dependencies if needed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing root dependencies..."
    pnpm install
fi

# Install contract dependencies
echo "📦 Installing contract dependencies..."
cd contracts
if [ ! -d "node_modules" ]; then
    pnpm install
fi
cd ..

# Install app dependencies
echo "📦 Installing app dependencies..."
cd app
if [ ! -d "node_modules" ]; then
    pnpm install
fi
cd ..

# Stop any existing local node
echo "🛑 Stopping any existing local node..."
./scripts/stop-local.sh

# Deploy contracts locally
echo "🏗️  Deploying contracts locally..."
./scripts/local-deploy.sh

# Wait a moment for deployment to complete
sleep 3

# Run contract tests
echo "🧪 Running contract tests..."
cd contracts

# Run basic tests
echo "Running unit tests..."
pnpm test

# Test the deployment
echo "Testing deployment..."
FACTORY_ADDRESS=$(cat deployments/localhost/SomniFactory.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
ROUTER_ADDRESS=$(cat deployments/localhost/SomniRouter.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
SOMX_ADDRESS=$(cat deployments/localhost/SOMXToken.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
MASTERCHEF_ADDRESS=$(cat deployments/localhost/MasterChef.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)

export FACTORY_ADDRESS=$FACTORY_ADDRESS
export ROUTER_ADDRESS=$ROUTER_ADDRESS
export SOMX_ADDRESS=$SOMX_ADDRESS
export MASTERCHEF_ADDRESS=$MASTERCHEF_ADDRESS

pnpm hardhat run scripts/test-deployment.ts --network localhost

cd ..

echo ""
echo "✅ All tests passed! SomniSwap is ready for testing."
echo ""
echo "🌐 Frontend Setup:"
echo "1. Start the frontend: cd app && pnpm dev"
echo "2. Open http://localhost:3000 in your browser"
echo ""
echo "🔗 MetaMask Setup:"
echo "1. Add Hardhat network:"
echo "   - Network name: Hardhat Local"
echo "   - RPC URL: http://localhost:8545"
echo "   - Chain ID: 31337"
echo "   - Currency symbol: ETH"
echo ""
echo "2. Import test account:"
echo "   Private Key: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
echo "   Address: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266"
echo ""
echo "💰 Mock Tokens Deployed:"
echo "   SOMX: $SOMX_ADDRESS"
echo "   USDC: $(cat contracts/deployments/localhost/MockUSDC.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)"
echo "   USDT: $(cat contracts/deployments/localhost/MockUSDT.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)"
echo "   WETH: $(cat contracts/deployments/localhost/MockWETH.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)"
echo ""
echo "🎯 Test Scenarios:"
echo "1. Token Swapping: Use faucet to get tokens, then swap between pairs"
echo "2. Liquidity Provision: Add liquidity to pools and receive LP tokens"
echo "3. Yield Farming: Stake LP tokens in farms to earn SOMX rewards"
echo ""
echo "To stop local deployment: ./scripts/stop-local.sh"
echo ""
echo "Happy testing! 🎉"