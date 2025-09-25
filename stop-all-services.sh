#!/bin/bash

# Script to stop all microservices
echo "Stopping all microservices..."

if [ -f ".microservices_pids" ]; then
    echo "Found PID file, stopping services..."
    while read pid; do
        if kill -0 $pid 2>/dev/null; then
            echo "Stopping process $pid..."
            kill $pid
        else
            echo "Process $pid is not running"
        fi
    done < .microservices_pids

    # Wait for graceful shutdown
    sleep 5

    # Force kill if still running
    while read pid; do
        if kill -0 $pid 2>/dev/null; then
            echo "Force killing process $pid..."
            kill -9 $pid
        fi
    done < .microservices_pids

    rm .microservices_pids
    echo "All services stopped!"
else
    echo "No PID file found. Attempting to stop services on common ports..."
    for port in 7000 7001 7002 7003; do
        if lsof -i:$port > /dev/null 2>&1; then
            echo "Stopping process on port $port..."
            kill -9 $(lsof -ti:$port) 2>/dev/null || true
        fi
    done
    echo "Done!"
fi
