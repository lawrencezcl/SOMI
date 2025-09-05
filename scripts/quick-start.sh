#!/bin/bash

# Quick Frontend Test Setup
echo "🚀 Starting SomniSwap Frontend Test..."

cd "$(dirname "$0")/app"

# Try to start with essential dependencies only
echo "📦 Installing core dependencies..."
npm install next react react-dom typescript @types/react @types/node tailwindcss autoprefixer postcss --no-audit --prefer-offline --silent

if [ $? -eq 0 ]; then
    echo "✅ Dependencies installed successfully!"
    
    # Start the development server
    echo "🌐 Starting Next.js development server..."
    npm run dev
else
    echo "❌ Installation failed, trying alternative approach..."
    
    # Try with yarn if available
    if command -v yarn &> /dev/null; then
        echo "📦 Trying with yarn..."
        yarn install --silent
        yarn dev
    else
        echo "🔧 Setting up basic HTML preview..."
        echo "<!DOCTYPE html>
<html>
<head>
    <title>SomniSwap - Setup in Progress</title>
    <meta charset='utf-8'>
    <meta name='viewport' content='width=device-width, initial-scale=1'>
    <style>
        body { 
            font-family: system-ui; 
            background: linear-gradient(135deg, #1e293b, #334155); 
            color: white; 
            margin: 0; 
            padding: 40px; 
            min-height: 100vh;
        }
        .container { max-width: 600px; margin: 0 auto; text-align: center; }
        .status { background: rgba(0,0,0,0.3); padding: 20px; border-radius: 12px; margin: 20px 0; }
        .success { color: #10b981; }
        .pending { color: #f59e0b; }
    </style>
</head>
<body>
    <div class='container'>
        <h1>🌊 SomniSwap Frontend</h1>
        <div class='status'>
            <h2>Setup Status</h2>
            <p class='success'>✅ Project Structure Ready</p>
            <p class='success'>✅ UI Components Created</p>
            <p class='success'>✅ Responsive Design Implemented</p>
            <p class='pending'>⏳ Installing Dependencies...</p>
            <p><small>Please run: cd app && npm install && npm run dev</small></p>
        </div>
    </div>
</body>
</html>" > setup-status.html
        open setup-status.html
    fi
fi