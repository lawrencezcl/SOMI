#!/bin/bash

# SomniSwap Vercel Deployment Script
echo "🌊 SomniSwap Vercel Deployment Preparation"
echo "=========================================="

# Navigate to app directory
cd "$(dirname "$0")/../app"

echo "📁 Current directory: $(pwd)"

# Check if we're in a git repository
if [ ! -d ".git" ]; then
    echo "📦 Initializing Git repository..."
    cd ..
    git init
    git add .
    git commit -m "Initial commit: SomniSwap DEX project"
else
    echo "✅ Git repository already exists"
fi

# Check for Vercel CLI
if command -v vercel &> /dev/null; then
    echo "✅ Vercel CLI found"
    VERCEL_CLI=true
else
    echo "📦 Vercel CLI not found. Install with: npm i -g vercel"
    VERCEL_CLI=false
fi

# Prepare package.json for production
echo "🔧 Preparing package.json for production..."
cd app

# Add build scripts if missing
if ! grep -q "\"build\":" package.json; then
    echo "Adding build script to package.json..."
    sed -i '' 's/"scripts": {/"scripts": {\
    "build": "next build",\
    "start": "next start",/' package.json
fi

# Check for required files
echo "🔍 Checking required files..."

required_files=("package.json" "next.config.js" "tailwind.config.js" "src/pages/_app.tsx" "src/pages/index.tsx")
for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file exists"
    else
        echo "❌ $file missing"
        exit 1
    fi
done

# Create production build locally to test
echo "🏗️  Testing production build..."
if npm run build 2>/dev/null; then
    echo "✅ Production build successful"
else
    echo "⚠️  Production build failed. Installing dependencies first..."
    npm install --production=false
    if npm run build; then
        echo "✅ Production build successful after dependency installation"
    else
        echo "❌ Production build failed. Check logs above."
        exit 1
    fi
fi

# Deploy with Vercel CLI if available
if [ "$VERCEL_CLI" = true ]; then
    echo "🚀 Deploying to Vercel..."
    vercel --prod
    
    if [ $? -eq 0 ]; then
        echo "✅ Deployment successful!"
        echo "🌐 Your app is now live!"
    else
        echo "❌ Deployment failed"
        exit 1
    fi
else
    echo "📋 Manual deployment instructions:"
    echo ""
    echo "1. Install Vercel CLI: npm i -g vercel"
    echo "2. Run: vercel --prod"
    echo "3. Or deploy via Vercel dashboard:"
    echo "   - Go to https://vercel.com/new"
    echo "   - Import your GitHub repository" 
    echo "   - Set root directory to 'app/'"
    echo "   - Add environment variables from .env.example"
    echo "   - Deploy!"
    echo ""
    echo "🔗 Deployment guide: $(pwd)/../DEPLOYMENT.md"
fi

echo ""
echo "🎉 SomniSwap is ready for Vercel deployment!"
echo "📚 Read DEPLOYMENT.md for detailed instructions"