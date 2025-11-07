#!/bin/bash

echo "==================================="
echo "Testing Aura Microservices"
echo "==================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test 1: Health Check
echo -e "${YELLOW}Test 1: Health Check (No Authentication Required)${NC}"
curl -s http://localhost:8080/api/auth/health
echo -e "\n"

# Test 2: Sign Up
echo -e "${YELLOW}Test 2: Sign Up New User${NC}"
SIGNUP_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser123",
    "email": "testuser123@example.com",
    "password": "password123"
  }')
echo $SIGNUP_RESPONSE | jq .
echo ""

# Extract token from signup response
TOKEN=$(echo $SIGNUP_RESPONSE | jq -r '.token')
echo -e "${GREEN}Token received: ${TOKEN:0:50}...${NC}"
echo ""

# Test 3: Try accessing protected endpoint without token
echo -e "${YELLOW}Test 3: Access Protected Data WITHOUT Token (Should Fail)${NC}"
curl -s -X GET http://localhost:8080/api/protected/data
echo -e "\n"

# Test 4: Access protected endpoint with valid token
echo -e "${YELLOW}Test 4: Access Protected Data WITH Valid Token${NC}"
curl -s -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

# Test 5: Get user info with token
echo -e "${YELLOW}Test 5: Get User Info WITH Token${NC}"
curl -s -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

# Test 6: Perform action with token
echo -e "${YELLOW}Test 6: Perform Action WITH Token${NC}"
curl -s -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "action": "test_action"
  }' | jq .
echo ""

# Test 7: Login with existing user
echo -e "${YELLOW}Test 7: Login with Existing User${NC}"
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser123",
    "password": "password123"
  }')
echo $LOGIN_RESPONSE | jq .
echo ""

# Test 8: Try with invalid token
echo -e "${YELLOW}Test 8: Access Protected Data WITH Invalid Token (Should Fail)${NC}"
curl -s -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer invalid_token_here"
echo -e "\n"

# Test 9: Try with wrong password
echo -e "${YELLOW}Test 9: Login with Wrong Password (Should Fail)${NC}"
curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser123",
    "password": "wrongpassword"
  }' | jq .
echo ""

echo -e "${GREEN}==================================="
echo "All Tests Completed!"
echo -e "===================================${NC}"
