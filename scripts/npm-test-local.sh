#!/bin/bash

# SomniSwap Local Test with NPM
# This script demonstrates SomniSwap deployment and testing using npm

set -e

echo "🚀 SomniSwap Local Test (NPM Version)"
echo "====================================="

# Navigate to root directory
cd "$(dirname "$0")/.."

echo "📋 Verifying project structure..."
echo "✅ Root directory: $(pwd)"
echo "✅ Contracts: $(ls -la contracts/ | wc -l) items"
echo "✅ App: $(ls -la app/ | wc -l) items"
echo "✅ Scripts: $(ls -la scripts/ | wc -l) items"

echo ""
echo "📦 Installing dependencies..."

# Install contract dependencies
echo "Installing contract dependencies..."
cd contracts
if [ ! -d "node_modules" ]; then
    npm install
    echo "✅ Contract dependencies installed"
else
    echo "✅ Contract dependencies already installed"
fi

# Compile contracts
echo "🔨 Compiling contracts..."
npm run build

cd ..

# Install app dependencies  
echo "Installing app dependencies..."
cd app
if [ ! -d "node_modules" ]; then
    npm install
    echo "✅ App dependencies installed"
else
    echo "✅ App dependencies already installed"
fi
cd ..

echo ""
echo "✅ Setup completed successfully!"
echo ""
echo "🎯 Manual Testing Steps:"
echo ""
echo "1. Deploy contracts locally:"
echo "   cd contracts"
echo "   npx hardhat node --hostname 0.0.0.0 &"
echo "   npx hardhat deploy --network localhost"
echo ""
echo "2. Start the frontend:"
echo "   cd ../app"
echo "   npm run dev"
echo ""
echo "3. Set up MetaMask:"
echo "   - Network: Hardhat Local"
echo "   - RPC URL: http://localhost:8545"
echo "   - Chain ID: 31337"
echo "   - Import account: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
echo ""
echo "4. Test the DEX:"
echo "   - Open http://localhost:3000"
echo "   - Visit /faucet to get test tokens"
echo "   - Try swapping, adding liquidity, and farming!"
echo ""
echo "📄 Project is ready for demo!"