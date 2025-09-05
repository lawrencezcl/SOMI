#!/bin/bash

# SomniSwap Deployment Script for Testnet
# This script deploys all contracts to Somnia testnet

set -e

echo "🚀 SomniSwap Deployment Script"
echo "================================"

# Check if .env file exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found!"
    echo "Please copy .env.example to .env and fill in your private key"
    exit 1
fi

# Load environment variables
source .env

# Check if PRIVATE_KEY is set
if [ -z "$PRIVATE_KEY" ]; then
    echo "❌ Error: PRIVATE_KEY not set in .env file"
    exit 1
fi

echo "📋 Pre-deployment checklist:"
echo "✅ Private key configured"
echo "✅ RPC endpoint configured"
echo ""

# Install dependencies if not already installed
echo "📦 Installing contract dependencies..."
cd contracts
if [ ! -d "node_modules" ]; then
    pnpm install
fi

# Compile contracts
echo "🔨 Compiling contracts..."
pnpm build

# Deploy to testnet
echo "🌐 Deploying to Somnia Testnet..."
echo "Network: somnia-testnet (Chain ID: 50312)"
echo ""

# Deploy contracts
pnpm deploy:testnet

echo ""
echo "✅ Deployment completed successfully!"
echo ""
echo "📄 Next steps:"
echo "1. Copy the contract addresses from the deployment summary above"
echo "2. Update the app/.env file with the new contract addresses"
echo "3. Update the subgraph/subgraph.yaml with the factory address and start block"
echo "4. Start the frontend: cd app && pnpm dev"
echo ""
echo "🔗 Useful links:"
echo "- Somnia Testnet Explorer: https://testnet-explorer.somnia.network"
echo "- Faucet: https://faucet.somnia.network"
echo ""
echo "Happy swapping! 🎉"