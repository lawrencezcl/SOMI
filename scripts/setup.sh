#!/bin/bash

# SomniSwap Development Setup Script
# This script sets up the entire development environment

set -e

echo "🛠️  SomniSwap Development Setup"
echo "================================"

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    echo "❌ Error: Please run this script from the SomniSwap root directory"
    exit 1
fi

# Install root dependencies
echo "📦 Installing root dependencies..."
pnpm install

# Install contract dependencies
echo "📦 Installing contract dependencies..."
cd contracts
pnpm install
cd ..

# Install app dependencies
echo "📦 Installing frontend dependencies..."
cd app
pnpm install
cd ..

# Install subgraph dependencies
echo "📦 Installing subgraph dependencies..."
cd subgraph
pnpm install
cd ..

# Create .env files if they don't exist
if [ ! -f .env ]; then
    echo "📄 Creating .env file..."
    cp .env.example .env
    echo "⚠️  Please update .env with your private key and RPC endpoints"
fi

if [ ! -f app/.env.local ]; then
    echo "📄 Creating app/.env.local file..."
    cat > app/.env.local << EOF
NEXT_PUBLIC_CHAIN_ID=50312
NEXT_PUBLIC_APP_NAME=SomniSwap
NEXT_PUBLIC_APP_DESCRIPTION="High-Speed DEX on Somnia"
NEXT_PUBLIC_FACTORY_ADDRESS=
NEXT_PUBLIC_ROUTER_ADDRESS=
NEXT_PUBLIC_MASTERCHEF_ADDRESS=
NEXT_PUBLIC_SOMX_TOKEN_ADDRESS=
EOF
    echo "⚠️  Please update app/.env.local with deployed contract addresses after deployment"
fi

echo ""
echo "✅ Development environment setup completed!"
echo ""
echo "📋 Next steps:"
echo "1. Update .env with your private key"
echo "2. Run deployment: ./scripts/deploy.sh"
echo "3. Update app/.env.local with contract addresses"
echo "4. Start development: pnpm dev"
echo ""
echo "🔗 Useful commands:"
echo "- pnpm build          # Build all packages"
echo "- pnpm test           # Run contract tests"
echo "- pnpm deploy:testnet # Deploy to testnet"
echo "- pnpm dev            # Start frontend development server"
echo ""
echo "Happy coding! 🚀"