#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Set JAVA_HOME to Java 21
export JAVA_HOME=$(/usr/libexec/java_home -v 21 2>/dev/null)
if [ -z "$JAVA_HOME" ]; then
    echo -e "${RED}Java 21 not found. Please install Java 21.${NC}"
    exit 1
fi

echo -e "${GREEN}Using Java: $JAVA_HOME${NC}"
$JAVA_HOME/bin/java -version

# Navigate to Backend directory
cd "$(dirname "$0")"

# Kill any processes on the required ports
echo -e "\n${YELLOW}Checking for processes on ports 8080, 8081, 8082...${NC}"
lsof -ti:8080 | xargs kill -9 2>/dev/null && echo "Killed process on port 8080"
lsof -ti:8081 | xargs kill -9 2>/dev/null && echo "Killed process on port 8081"
lsof -ti:8082 | xargs kill -9 2>/dev/null && echo "Killed process on port 8082"

# Build all services
echo -e "\n${YELLOW}================================================${NC}"
echo -e "${YELLOW}Building all services...${NC}"
echo -e "${YELLOW}================================================${NC}"

cd auth-service
echo -e "\n${YELLOW}Building auth-service...${NC}"
mvn clean package -DskipTests -q
AUTH_STATUS=$?
cd ..

cd api-gateway
echo -e "\n${YELLOW}Building api-gateway...${NC}"
mvn clean package -DskipTests -q
GATEWAY_STATUS=$?
cd ..

cd protected-service
echo -e "\n${YELLOW}Building protected-service...${NC}"
mvn clean package -DskipTests -q
PROTECTED_STATUS=$?
cd ..

# Check build status
echo -e "\n${YELLOW}================================================${NC}"
echo -e "${YELLOW}Build Summary${NC}"
echo -e "${YELLOW}================================================${NC}"
if [ $AUTH_STATUS -eq 0 ]; then
    echo -e "auth-service:      ${GREEN}✅ SUCCESS${NC}"
else
    echo -e "auth-service:      ${RED}❌ FAILED${NC}"
fi

if [ $GATEWAY_STATUS -eq 0 ]; then
    echo -e "api-gateway:       ${GREEN}✅ SUCCESS${NC}"
else
    echo -e "api-gateway:       ${RED}❌ FAILED${NC}"
fi

if [ $PROTECTED_STATUS -eq 0 ]; then
    echo -e "protected-service: ${GREEN}✅ SUCCESS${NC}"
else
    echo -e "protected-service: ${RED}❌ FAILED${NC}"
fi

# Exit if any build failed
if [ $AUTH_STATUS -ne 0 ] || [ $GATEWAY_STATUS -ne 0 ] || [ $PROTECTED_STATUS -ne 0 ]; then
    echo -e "\n${RED}Build failed. Please fix the errors before starting services.${NC}"
    exit 1
fi

# Start services
echo -e "\n${YELLOW}================================================${NC}"
echo -e "${YELLOW}Starting all services...${NC}"
echo -e "${YELLOW}================================================${NC}"

# Start auth-service
echo -e "\n${GREEN}Starting auth-service on port 8081 (using H2 database)...${NC}"
cd auth-service
SPRING_PROFILES_ACTIVE=dev mvn spring-boot:run > ../auth-service.log 2>&1 &
AUTH_PID=$!
cd ..

# Wait a bit for auth-service to start
sleep 5

# Start api-gateway
echo -e "${GREEN}Starting api-gateway on port 8080...${NC}"
cd api-gateway
mvn spring-boot:run > ../api-gateway.log 2>&1 &
GATEWAY_PID=$!
cd ..

# Wait a bit for api-gateway to start
sleep 5

# Start protected-service
echo -e "${GREEN}Starting protected-service on port 8082...${NC}"
cd protected-service
mvn spring-boot:run > ../protected-service.log 2>&1 &
PROTECTED_PID=$!
cd ..

echo -e "\n${YELLOW}================================================${NC}"
echo -e "${GREEN}All services started!${NC}"
echo -e "${YELLOW}================================================${NC}"
echo -e "auth-service:      ${GREEN}http://localhost:8081${NC} (PID: $AUTH_PID)"
echo -e "api-gateway:       ${GREEN}http://localhost:8080${NC} (PID: $GATEWAY_PID)"
echo -e "protected-service: ${GREEN}http://localhost:8082${NC} (PID: $PROTECTED_PID)"
echo -e "\n${YELLOW}Logs:${NC}"
echo -e "  auth-service:      tail -f auth-service.log"
echo -e "  api-gateway:       tail -f api-gateway.log"
echo -e "  protected-service: tail -f protected-service.log"
echo -e "\n${YELLOW}To stop all services:${NC}"
echo -e "  kill $AUTH_PID $GATEWAY_PID $PROTECTED_PID"
echo -e "  or run: ./stop-all.sh"
echo -e "${YELLOW}================================================${NC}"

# Save PIDs to file
echo "$AUTH_PID" > .auth-service.pid
echo "$GATEWAY_PID" > .api-gateway.pid
echo "$PROTECTED_PID" > .protected-service.pid
