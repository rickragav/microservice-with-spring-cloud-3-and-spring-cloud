#!/bin/bash

# Script to run all microservices
echo "Starting all microservices..."

# Function to check if a port is in use
check_port() {
    lsof -i:$1 > /dev/null 2>&1
}

# Kill any existing processes on common Spring Boot ports
echo "Checking for existing processes..."
for port in 7000 7001 7002 7003; do
    if check_port $port; then
        echo "Port $port is in use. Killing existing process..."
        kill -9 $(lsof -ti:$port) 2>/dev/null || true
    fi
done

# Wait a moment for processes to be killed
sleep 2

# Start all microservices in background
echo "Starting Product Composite Service..."
java -jar microservices/product-composite-service/build/libs/product-composite-service-1.0.0-SNAPSHOT.jar &
COMPOSITE_PID=$!

echo "Starting Product Service..."
java -jar microservices/product-service/build/libs/product-service-1.0.0-SNAPSHOT.jar &
PRODUCT_PID=$!

echo "Starting Recommendation Service..."
java -jar microservices/recommendation-service/build/libs/recommendation-service-1.0.0-SNAPSHOT.jar &
RECOMMENDATION_PID=$!

echo "Starting Review Service..."
java -jar microservices/review-service/build/libs/review-service-1.0.0-SNAPSHOT.jar &
REVIEW_PID=$!

# Store PIDs for later reference
echo "Process IDs:"
echo "Product Composite Service PID: $COMPOSITE_PID"
echo "Product Service PID: $PRODUCT_PID"
echo "Recommendation Service PID: $RECOMMENDATION_PID"
echo "Review Service PID: $REVIEW_PID"

# Save PIDs to a file for easy stopping later
echo "$COMPOSITE_PID" > .microservices_pids
echo "$PRODUCT_PID" >> .microservices_pids
echo "$RECOMMENDATION_PID" >> .microservices_pids
echo "$REVIEW_PID" >> .microservices_pids

echo ""
echo "All microservices started!"
echo "To stop all services, run: ./stop-all-services.sh"
echo "Or manually kill processes using the PIDs shown above"
echo ""
echo "Waiting for services to start up (this may take a few moments)..."

# Wait a bit and check if services are still running
sleep 10

echo "Checking service status..."
for pid in $COMPOSITE_PID $PRODUCT_PID $RECOMMENDATION_PID $REVIEW_PID; do
    if kill -0 $pid 2>/dev/null; then
        echo "Process $pid is running"
    else
        echo "Warning: Process $pid may have failed to start"
    fi
done

echo ""
echo "Setup complete! Check the logs above for any startup errors."
