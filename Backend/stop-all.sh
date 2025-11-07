#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

cd "$(dirname "$0")"

echo -e "${YELLOW}Stopping all services...${NC}"

# Stop services by PID files
if [ -f .auth-service.pid ]; then
    PID=$(cat .auth-service.pid)
    kill $PID 2>/dev/null && echo -e "${GREEN}Stopped auth-service (PID: $PID)${NC}" || echo -e "${RED}auth-service not running${NC}"
    rm .auth-service.pid
fi

if [ -f .api-gateway.pid ]; then
    PID=$(cat .api-gateway.pid)
    kill $PID 2>/dev/null && echo -e "${GREEN}Stopped api-gateway (PID: $PID)${NC}" || echo -e "${RED}api-gateway not running${NC}"
    rm .api-gateway.pid
fi

if [ -f .protected-service.pid ]; then
    PID=$(cat .protected-service.pid)
    kill $PID 2>/dev/null && echo -e "${GREEN}Stopped protected-service (PID: $PID)${NC}" || echo -e "${RED}protected-service not running${NC}"
    rm .protected-service.pid
fi

# Also kill any process on the ports
lsof -ti:8080 | xargs kill -9 2>/dev/null && echo -e "${GREEN}Killed process on port 8080${NC}"
lsof -ti:8081 | xargs kill -9 2>/dev/null && echo -e "${GREEN}Killed process on port 8081${NC}"
lsof -ti:8082 | xargs kill -9 2>/dev/null && echo -e "${GREEN}Killed process on port 8082${NC}"

echo -e "${GREEN}All services stopped.${NC}"
