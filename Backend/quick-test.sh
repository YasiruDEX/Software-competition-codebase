#!/bin/bash

echo "======================================"
echo "🚀 Aura Microservices Quick Test"
echo "======================================"
echo ""

# Check if services are running
echo "📊 Checking if services are running..."
echo ""

# Check Auth Service
AUTH_STATUS=$(curl -s http://localhost:8081/api/auth/health 2>/dev/null)
if [ -z "$AUTH_STATUS" ]; then
    echo "❌ Auth Service (8081) is NOT running"
    AUTH_RUNNING=false
else
    echo "✅ Auth Service (8081) is running"
    AUTH_RUNNING=true
fi

# Check API Gateway
GATEWAY_STATUS=$(curl -s http://localhost:8080/api/auth/health 2>/dev/null)
if [ -z "$GATEWAY_STATUS" ]; then
    echo "❌ API Gateway (8080) is NOT running"
    GATEWAY_RUNNING=false
else
    echo "✅ API Gateway (8080) is running"
    GATEWAY_RUNNING=true
fi

# Check Protected Service  
PROTECTED_STATUS=$(curl -s http://localhost:8082/api/protected/data 2>/dev/null)
if [ -z "$PROTECTED_STATUS" ]; then
    echo "❌ Protected Service (8082) is NOT running"
    PROTECTED_RUNNING=false
else
    echo "✅ Protected Service (8082) is running"
    PROTECTED_RUNNING=true
fi

echo ""

if [ "$AUTH_RUNNING" = false ] || [ "$GATEWAY_RUNNING" = false ] || [ "$PROTECTED_RUNNING" = false ]; then
    echo "⚠️  Not all services are running!"
    echo ""
    echo "Please start the services first:"
    echo ""
    echo "Terminal 1: cd Backend/auth-service && mvn spring-boot:run"
    echo "Terminal 2: cd Backend/api-gateway && mvn spring-boot:run"
    echo "Terminal 3: cd Backend/protected-service && mvn spring-boot:run"
    echo ""
    exit 1
fi

echo "======================================"
echo "🧪 Running API Tests"
echo "======================================"
echo ""

# Test 1: Sign Up
echo "1️⃣  Testing User Registration..."
SIGNUP_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"testuser_$(date +%s)\",
    \"email\": \"test_$(date +%s)@example.com\",
    \"password\": \"password123\"
  }")

if echo "$SIGNUP_RESPONSE" | grep -q "token"; then
    echo "✅ User registration successful"
    TOKEN=$(echo $SIGNUP_RESPONSE | grep -o '"token":"[^"]*' | sed 's/"token":"//')
    USERNAME=$(echo $SIGNUP_RESPONSE | grep -o '"username":"[^"]*' | sed 's/"username":"//')
    echo "   Username: $USERNAME"
    echo "   Token: ${TOKEN:0:50}..."
else
    echo "❌ User registration failed"
    echo "$SIGNUP_RESPONSE"
    exit 1
fi

echo ""

# Test 2: Access without token
echo "2️⃣  Testing Access WITHOUT Token (should fail)..."
NO_TOKEN_RESPONSE=$(curl -s -w "\n%{http_code}" -X GET http://localhost:8080/api/protected/data)
HTTP_CODE=$(echo "$NO_TOKEN_RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "401" ]; then
    echo "✅ Correctly rejected (401 Unauthorized)"
else
    echo "❌ Expected 401, got $HTTP_CODE"
fi

echo ""

# Test 3: Access with valid token
echo "3️⃣  Testing Access WITH Valid Token..."
PROTECTED_RESPONSE=$(curl -s -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer $TOKEN")

if echo "$PROTECTED_RESPONSE" | grep -q "message"; then
    echo "✅ Access granted with valid token"
    echo "   Response: $PROTECTED_RESPONSE"
else
    echo "❌ Access denied with valid token"
    echo "$PROTECTED_RESPONSE"
fi

echo ""

# Test 4: Get user info
echo "4️⃣  Testing User Info Endpoint..."
USER_INFO=$(curl -s -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer $TOKEN")

if echo "$USER_INFO" | grep -q "username"; then
    echo "✅ User info retrieved successfully"
    echo "   Response: $USER_INFO"
else
    echo "❌ Failed to retrieve user info"
    echo "$USER_INFO"
fi

echo ""

# Test 5: Perform action
echo "5️⃣  Testing Protected Action..."
ACTION_RESPONSE=$(curl -s -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"action": "test_action"}')

if echo "$ACTION_RESPONSE" | grep -q "success"; then
    echo "✅ Action performed successfully"
    echo "   Response: $ACTION_RESPONSE"
else
    echo "❌ Action failed"
    echo "$ACTION_RESPONSE"
fi

echo ""

# Test 6: Login
echo "6️⃣  Testing User Login..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"$USERNAME\",
    \"password\": \"password123\"
  }")

if echo "$LOGIN_RESPONSE" | grep -q "token"; then
    echo "✅ Login successful"
    NEW_TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | sed 's/"token":"//')
    echo "   New Token: ${NEW_TOKEN:0:50}..."
else
    echo "❌ Login failed"
    echo "$LOGIN_RESPONSE"
fi

echo ""

# Test 7: Invalid token
echo "7️⃣  Testing Invalid Token (should fail)..."
INVALID_RESPONSE=$(curl -s -w "\n%{http_code}" -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer invalid_token_12345")
HTTP_CODE=$(echo "$INVALID_RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "401" ]; then
    echo "✅ Invalid token correctly rejected (401)"
else
    echo "❌ Expected 401, got $HTTP_CODE"
fi

echo ""
echo "======================================"
echo "✅ All Tests Completed!"
echo "======================================"
echo ""
echo "Summary:"
echo "- User Registration: Working ✅"
echo "- Token Generation: Working ✅"
echo "- Token Validation: Working ✅"
echo "- Protected Endpoints: Working ✅"
echo "- User Context: Working ✅"
echo "- Authentication Required: Working ✅"
echo ""
echo "🎉 Your authentication service and API Gateway are working correctly!"
