#!/bin/bash

# SomniSwap Local Deployment Script
# This script deploys all contracts to local Hardhat network for testing

set -e

echo "🏠 SomniSwap Local Deployment"
echo "==============================="

# Navigate to contracts directory
cd contracts

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing contract dependencies..."
    pnpm install
fi

# Compile contracts
echo "🔨 Compiling contracts..."
pnpm build

# Start local hardhat node in background if not running
echo "🚀 Starting local Hardhat node..."
pnpm hardhat node --hostname 0.0.0.0 &
HARDHAT_PID=$!

# Wait for node to start
echo "⏳ Waiting for Hardhat node to start..."
sleep 5

# Deploy contracts to local network
echo "📋 Deploying contracts to local network..."
pnpm hardhat deploy --network localhost

# Export contract addresses to environment file
echo "📝 Exporting contract addresses..."
node -e "
const fs = require('fs');
const deployments = JSON.parse(fs.readFileSync('deployments/localhost/.chainId', 'utf8'));
if (deployments) {
  const addresses = {};
  try {
    addresses.factory = JSON.parse(fs.readFileSync('deployments/localhost/SomniFactory.json')).address;
    addresses.router = JSON.parse(fs.readFileSync('deployments/localhost/SomniRouter.json')).address;
    addresses.masterChef = JSON.parse(fs.readFileSync('deployments/localhost/MasterChef.json')).address;
    addresses.somx = JSON.parse(fs.readFileSync('deployments/localhost/SOMXToken.json')).address;
    addresses.usdc = JSON.parse(fs.readFileSync('deployments/localhost/MockUSDC.json')).address;
    addresses.usdt = JSON.parse(fs.readFileSync('deployments/localhost/MockUSDT.json')).address;
    addresses.weth = JSON.parse(fs.readFileSync('deployments/localhost/MockWETH.json')).address;
    
    const envContent = \`NEXT_PUBLIC_CHAIN_ID=31337
NEXT_PUBLIC_FACTORY_ADDRESS=\${addresses.factory}
NEXT_PUBLIC_ROUTER_ADDRESS=\${addresses.router}
NEXT_PUBLIC_MASTERCHEF_ADDRESS=\${addresses.masterChef}
NEXT_PUBLIC_SOMX_TOKEN_ADDRESS=\${addresses.somx}
NEXT_PUBLIC_USDC_ADDRESS=\${addresses.usdc}
NEXT_PUBLIC_USDT_ADDRESS=\${addresses.usdt}
NEXT_PUBLIC_WETH_ADDRESS=\${addresses.weth}\`;
    
    fs.writeFileSync('../app/.env.local', envContent);
    console.log('✅ Contract addresses exported to app/.env.local');
  } catch (e) {
    console.log('⚠️  Could not export all addresses:', e.message);
  }
}
"

# Save the PID for cleanup
echo $HARDHAT_PID > ../hardhat.pid

echo ""
echo "✅ Local deployment completed!"
echo ""
echo "🔗 Network Details:"
echo "- Network: Hardhat Local"
echo "- RPC URL: http://localhost:8545"
echo "- Chain ID: 31337"
echo ""
echo "💰 Test Accounts (with 10,000 ETH each):"
echo "Account #0: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266"
echo "Private Key: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
echo ""
echo "Account #1: 0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
echo "Private Key: 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d"
echo ""
echo "🎯 Next Steps:"
echo "1. Import test account into MetaMask"
echo "2. Add localhost network to MetaMask (RPC: http://localhost:8545)"
echo "3. Start the frontend: cd ../app && pnpm dev"
echo "4. Open http://localhost:3000 in your browser"
echo ""
echo "To stop the local node: ./scripts/stop-local.sh"