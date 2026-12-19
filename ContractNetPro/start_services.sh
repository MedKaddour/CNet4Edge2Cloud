#!/bin/bash
# Start the manager, three contractors and Locust in the background.
# Usage: ./start_services.sh [RAND|FIFO|RR|CNET]   (default: CNET)
# Stop everything with ./kill_services.sh

set -e
cd "$(dirname "$0")"

DEPLOYMENT_TYPE="${1:-CNET}"

# Define ports for the services
MANAGER_PORT=5001
CONTRACTOR1_PORT=5002
CONTRACTOR2_PORT=5003
CONTRACTOR3_PORT=5004

# Define the path to the Python files
MANAGER_SCRIPT="Manager.py"
CONTRACTOR_SCRIPT="Contractor.py"
LOCUST_SCRIPT="locust/locustfile.py"

# Define the manager endpoint
MANAGER_ENDPOINT="127.0.0.1:$MANAGER_PORT"

mkdir -p logs

# Launch Manager
echo "Starting Manager service on port $MANAGER_PORT (strategy: $DEPLOYMENT_TYPE)..."
nohup python "$MANAGER_SCRIPT" --port "$MANAGER_PORT" --deployment-type "$DEPLOYMENT_TYPE" > logs/manager.log 2>&1 &

# Contractors register with the manager at startup: give it time to come up
sleep 3

# Launch Contractors
echo "Starting Contractor services on ports $CONTRACTOR1_PORT, $CONTRACTOR2_PORT, and $CONTRACTOR3_PORT..."
nohup python "$CONTRACTOR_SCRIPT" --port "$CONTRACTOR1_PORT" --manager "$MANAGER_ENDPOINT" > logs/contractor1.log 2>&1 &
nohup python "$CONTRACTOR_SCRIPT" --port "$CONTRACTOR2_PORT" --manager "$MANAGER_ENDPOINT" > logs/contractor2.log 2>&1 &
nohup python "$CONTRACTOR_SCRIPT" --port "$CONTRACTOR3_PORT" --manager "$MANAGER_ENDPOINT" > logs/contractor3.log 2>&1 &

# Wait a few seconds to ensure services are up
sleep 5

# Launch Locust (web UI on http://localhost:8089)
echo "Starting Locust load test..."
nohup locust -f "$LOCUST_SCRIPT" --host "http://$MANAGER_ENDPOINT" > logs/locust.log 2>&1 &

# Print the status
echo "Manager and Contractor services have been launched."
echo "Locust UI: http://localhost:8089"
echo "Logs: logs/manager.log, logs/contractor1-3.log, logs/locust.log"
