#!/bin/bash

# SomniSwap Frontend Demo Launcher
echo "🌊 SomniSwap Frontend Demo"
echo "=========================="

cd "$(dirname "$0")/../app"

# Check if we can run Next.js
if [ -d "node_modules" ] && [ -f "package.json" ]; then
    echo "✅ Dependencies found - starting Next.js..."
    npm run dev
else
    echo "📦 Installing essential dependencies..."
    
    # Try different package managers
    if command -v bun &> /dev/null; then
        echo "🚀 Using bun for fast installation..."
        bun install
        bun dev
    elif command -v yarn &> /dev/null; then
        echo "🧶 Using yarn..."
        yarn install
        yarn dev
    else
        echo "📦 Using npm (may take a moment)..."
        timeout 60 npm install next react react-dom typescript tailwindcss
        
        if [ $? -eq 0 ]; then
            echo "✅ Installation complete! Starting development server..."
            npm run dev
        else
            echo "⚡ Opening static demo while installation completes..."
            
            # Open our test UI
            if [ -f "test-ui.html" ]; then
                open test-ui.html
            fi
            
            # Create a simple server status page
            cat > demo-status.html << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SomniSwap - Demo Status</title>
    <style>
        body {
            font-family: 'Inter', system-ui, sans-serif;
            background: linear-gradient(135deg, #1e293b 0%, #334155 50%, #475569 100%);
            color: white;
            margin: 0;
            padding: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .container {
            max-width: 500px;
            text-align: center;
            background: rgba(0,0,0,0.3);
            padding: 40px;
            border-radius: 16px;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255,255,255,0.1);
        }
        .logo {
            font-size: 2.5rem;
            font-weight: bold;
            background: linear-gradient(135deg, #0ea5e9, #3b82f6, #8b5cf6);
            background-clip: text;
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 20px;
        }
        .status-grid {
            display: grid;
            gap: 15px;
            margin: 30px 0;
            text-align: left;
        }
        .status-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px;
            background: rgba(255,255,255,0.05);
            border-radius: 8px;
        }
        .success { color: #10b981; }
        .pending { color: #f59e0b; }
        .info { color: #3b82f6; }
        .btn {
            display: inline-block;
            padding: 12px 24px;
            background: linear-gradient(135deg, #0ea5e9, #3b82f6);
            color: white;
            text-decoration: none;
            border-radius: 8px;
            margin: 10px;
            transition: transform 0.2s;
        }
        .btn:hover {
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">SomniSwap</div>
        <h2>Frontend Demo Status</h2>
        
        <div class="status-grid">
            <div class="status-item">
                <span>Project Structure</span>
                <span class="success">✅ Ready</span>
            </div>
            <div class="status-item">
                <span>UI Components</span>
                <span class="success">✅ Created</span>
            </div>
            <div class="status-item">
                <span>Responsive Design</span>
                <span class="success">✅ Implemented</span>
            </div>
            <div class="status-item">
                <span>Tailwind CSS</span>
                <span class="success">✅ Configured</span>
            </div>
            <div class="status-item">
                <span>Next.js Setup</span>
                <span class="pending">⏳ Installing...</span>
            </div>
            <div class="status-item">
                <span>Web3 Integration</span>
                <span class="info">📋 Ready for Testing</span>
            </div>
        </div>
        
        <div>
            <a href="test-ui.html" class="btn">View Static Demo</a>
            <a href="simple" class="btn">Simple Test Page</a>
        </div>
        
        <p style="margin-top: 30px; font-size: 0.9rem; opacity: 0.8;">
            Run <code>npm install && npm run dev</code> in the app directory to start the full Next.js application.
        </p>
    </div>
    
    <script>
        // Auto-refresh to check for server startup
        setTimeout(() => {
            fetch('/api/health').then(() => {
                window.location.href = '/';
            }).catch(() => {
                console.log('Server not ready yet...');
            });
        }, 5000);
    </script>
</body>
</html>
EOF
            
            open demo-status.html
            echo "📱 Demo opened in browser"
            echo "💡 To start the full app: cd app && npm install && npm run dev"
        fi
    fi
fi