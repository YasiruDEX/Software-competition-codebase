#!/bin/bash

# Set JAVA_HOME to Java 21
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
echo "Using Java: $JAVA_HOME"
$JAVA_HOME/bin/java -version

# Navigate to Backend directory
cd "$(dirname "$0")"

# Build auth-service
echo ""
echo "================================================"
echo "Building auth-service..."
echo "================================================"
cd auth-service
mvn clean package -DskipTests
AUTH_STATUS=$?
cd ..

# Build api-gateway
echo ""
echo "================================================"
echo "Building api-gateway..."
echo "================================================"
cd api-gateway
mvn clean package -DskipTests
GATEWAY_STATUS=$?
cd ..

# Build protected-service
echo ""
echo "================================================"
echo "Building protected-service..."
echo "================================================"
cd protected-service
mvn clean package -DskipTests
PROTECTED_STATUS=$?
cd ..

# Summary
echo ""
echo "================================================"
echo "Build Summary"
echo "================================================"
echo "auth-service:      $([ $AUTH_STATUS -eq 0 ] && echo '✅ SUCCESS' || echo '❌ FAILED')"
echo "api-gateway:       $([ $GATEWAY_STATUS -eq 0 ] && echo '✅ SUCCESS' || echo '❌ FAILED')"
echo "protected-service: $([ $PROTECTED_STATUS -eq 0 ] && echo '✅ SUCCESS' || echo '❌ FAILED')"
echo "================================================"

# Exit with error if any build failed
if [ $AUTH_STATUS -ne 0 ] || [ $GATEWAY_STATUS -ne 0 ] || [ $PROTECTED_STATUS -ne 0 ]; then
    exit 1
fi
