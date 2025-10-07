#!/bin/bash

echo "🌐 Setting up port forwarding for demo services..."

# Function to start port forwarding in background
start_port_forward() {
    local namespace=$1
    local service=$2
    local port=$3
    local local_port=$4

    echo "🔗 Port forwarding $namespace/$service:$port to localhost:$local_port"
    kubectl port-forward -n "$namespace" "svc/$service" "$local_port:$port" &
    local pid=$!
    echo "$pid" >> /tmp/istio-demo-pids.txt
    echo "   PID: $pid"
}

# Clean up any existing port forwards
if [ -f /tmp/istio-demo-pids.txt ]; then
    echo "🛑 Cleaning up existing port forwards..."
    while read -r pid; do
        kill "$pid" 2>/dev/null || true
    done < /tmp/istio-demo-pids.txt
    rm -f /tmp/istio-demo-pids.txt
fi

# Start new port forwards
echo "🚀 Starting port forwards..."
start_port_forward "frontend" "frontend" "80" "8080"
start_port_forward "backend" "backend" "80" "8081"

echo ""
echo "✅ Port forwarding active!"
echo ""
echo "🌐 Access the services:"
echo "   Frontend: http://localhost:8080"
echo "   Backend:  http://localhost:8081"
echo ""
echo "🧪 Test the frontend UI to see authorization in action:"
echo "   Open http://localhost:8080 in your browser"
echo ""
echo "🛑 To stop port forwarding:"
echo "   ./scripts/stop-port-forward.sh"
echo "   or press Ctrl+C and run: kill \$(cat /tmp/istio-demo-pids.txt)"

# Keep the script running
wait