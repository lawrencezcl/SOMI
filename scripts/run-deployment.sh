#!/bin/bash

# SomniSwap Complete Deployment Script
# Run this when npm dependencies are installed

set -e

echo "🚀 SomniSwap Complete Deployment"
echo "================================"

# Navigate to contracts directory
cd contracts

echo "📦 Checking dependencies..."
if [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    npm install --no-audit --no-fund
fi

echo "🔨 Compiling contracts..."
npx hardhat compile

echo "🚀 Starting Hardhat node..."
# Start hardhat node in background
npx hardhat node --hostname 0.0.0.0 &
NODE_PID=$!
echo "Node PID: $NODE_PID"

# Wait for node to start
echo "⏳ Waiting for node to start..."
sleep 5

echo "📋 Deploying contracts..."
npx hardhat deploy --network localhost

echo "📄 Exporting addresses..."
# Export contract addresses for frontend
if [ -f "deployments/localhost/SomniFactory.json" ]; then
    FACTORY=$(cat deployments/localhost/SomniFactory.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
    ROUTER=$(cat deployments/localhost/SomniRouter.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
    MASTERCHEF=$(cat deployments/localhost/MasterChef.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
    SOMX=$(cat deployments/localhost/SOMXToken.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
    USDC=$(cat deployments/localhost/MockUSDC.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
    USDT=$(cat deployments/localhost/MockUSDT.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)
    WETH=$(cat deployments/localhost/MockWETH.json | grep -o '"address":"[^"]*"' | cut -d'"' -f4)

    # Create environment file for frontend
    cat > ../app/.env.local << EOF
NEXT_PUBLIC_CHAIN_ID=31337
NEXT_PUBLIC_FACTORY_ADDRESS=$FACTORY
NEXT_PUBLIC_ROUTER_ADDRESS=$ROUTER
NEXT_PUBLIC_MASTERCHEF_ADDRESS=$MASTERCHEF
NEXT_PUBLIC_SOMX_TOKEN_ADDRESS=$SOMX
NEXT_PUBLIC_USDC_ADDRESS=$USDC
NEXT_PUBLIC_USDT_ADDRESS=$USDT
NEXT_PUBLIC_WETH_ADDRESS=$WETH
EOF

    echo "✅ Contract addresses exported to app/.env.local"
    echo ""
    echo "📋 Deployed Contracts:"
    echo "Factory: $FACTORY"
    echo "Router: $ROUTER"
    echo "MasterChef: $MASTERCHEF"
    echo "SOMX: $SOMX"
    echo "USDC: $USDC"
    echo "USDT: $USDT"
    echo "WETH: $WETH"
fi

echo ""
echo "✅ Deployment completed!"
echo ""
echo "🎯 Next steps:"
echo "1. Start the frontend:"
echo "   cd ../app"
echo "   npm install (if not done)"
echo "   npm run dev"
echo ""
echo "2. Configure MetaMask:"
echo "   - Network: Hardhat Local"
echo "   - RPC: http://localhost:8545"
echo "   - Chain ID: 31337"
echo "   - Import account: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
echo ""
echo "3. Test the DEX:"
echo "   - Visit http://localhost:3000"
echo "   - Go to /faucet for test tokens"
echo "   - Try swapping, adding liquidity, and farming!"
echo ""
echo "To stop: kill $NODE_PID"