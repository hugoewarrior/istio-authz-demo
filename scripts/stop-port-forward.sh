#!/bin/bash

echo "🛑 Stopping port forwards..."

if [ -f /tmp/istio-demo-pids.txt ]; then
    while read -r pid; do
        if kill "$pid" 2>/dev/null; then
            echo "✅ Stopped process $pid"
        else
            echo "⚠️  Process $pid not found (may have already stopped)"
        fi
    done < /tmp/istio-demo-pids.txt
    rm -f /tmp/istio-demo-pids.txt
    echo "✅ All port forwards stopped"
else
    echo "ℹ️  No active port forwards found"
fi