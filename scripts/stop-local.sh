#!/bin/bash

# Stop local Hardhat node

echo "🛑 Stopping SomniSwap local deployment..."

if [ -f "hardhat.pid" ]; then
    PID=$(cat hardhat.pid)
    if kill -0 $PID 2>/dev/null; then
        echo "Stopping Hardhat node (PID: $PID)..."
        kill $PID
        rm hardhat.pid
        echo "✅ Hardhat node stopped successfully"
    else
        echo "⚠️  Hardhat node was already stopped"
        rm hardhat.pid
    fi
else
    echo "⚠️  No hardhat.pid file found"
    # Try to kill any hardhat processes
    pkill -f "hardhat node" || echo "No hardhat processes found"
fi

echo "🏁 Local deployment stopped"