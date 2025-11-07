# Manual Testing Guide - CURL Commands

This guide provides step-by-step curl commands to test the authentication service and API Gateway.

## Prerequisites
- All three services must be running:
  - Auth Service (port 8081)
  - API Gateway (port 8080)
  - Protected Service (port 8082)

---

## Test 1: Health Check (No Authentication)

Check if the auth service is running:

```bash
curl http://localhost:8080/api/auth/health
```

**Expected Response:**
```
Auth Service is running
```

---

## Test 2: Sign Up a New User

Register a new user:

```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "password123"
  }'
```

**Expected Response:**
```json
{
  "token": "eyJhbGciOiJIUzM4NCJ9...",
  "type": "Bearer",
  "username": "john_doe",
  "email": "john@example.com",
  "role": "USER"
}
```

**Save the token** from the response for subsequent requests!

---

## Test 3: Login with Existing User

Login with the user you just created:

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "password123"
  }'
```

**Expected Response:**
```json
{
  "token": "eyJhbGciOiJIUzM4NCJ9...",
  "type": "Bearer",
  "username": "john_doe",
  "email": "john@example.com",
  "role": "USER"
}
```

---

## Test 4: Access Protected Endpoint WITHOUT Token (Should Fail)

Try to access a protected endpoint without providing a token:

```bash
curl -X GET http://localhost:8080/api/protected/data
```

**Expected Response:**
```json
{
  "error": "Authorization header is missing"
}
```

**HTTP Status:** 401 Unauthorized

---

## Test 5: Access Protected Endpoint WITH Valid Token

Access the protected endpoint with a valid token:

**Replace `YOUR_TOKEN_HERE` with the actual token from Test 2 or Test 3**

```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

**Example with actual token:**
```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqb2huX2RvZSIsInJvbGUiOiJVU0VSIiwiaWF0IjoxNzMxMDAwMDAwLCJleHAiOjE3MzEwODY0MDB9.example"
```

**Expected Response:**
```json
{
  "message": "This is protected data",
  "username": "john_doe",
  "role": "USER",
  "timestamp": 1731000000000
}
```

---

## Test 6: Get User Info with Token

Retrieve user information using a valid token:

```bash
curl -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

**Expected Response:**
```json
{
  "username": "john_doe",
  "role": "USER"
}
```

---

## Test 7: Perform an Action with Token

Perform an action on a protected endpoint:

```bash
curl -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "action": "create_resource"
  }'
```

**Expected Response:**
```json
{
  "status": "success",
  "message": "Action performed by john_doe",
  "action": "create_resource"
}
```

---

## Test 8: Access Protected Endpoint with Invalid Token (Should Fail)

Try to access protected endpoint with an invalid token:

```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer invalid_token_12345"
```

**Expected Response:**
```json
{
  "error": "Token validation failed: ..."
}
```

**HTTP Status:** 401 Unauthorized

---

## Test 9: Login with Wrong Password (Should Fail)

Try to login with incorrect password:

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "wrongpassword"
  }'
```

**Expected Response:**
```json
{
  "error": "Invalid username or password"
}
```

---

## Test 10: Try to Register with Duplicate Username (Should Fail)

Attempt to register with an already existing username:

```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "another@example.com",
    "password": "password123"
  }'
```

**Expected Response:**
```json
{
  "error": "Username already exists"
}
```

---

## Test 11: Invalid Request Format (Missing Required Fields)

Try to sign up without required fields:

```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser"
  }'
```

**Expected Response:**
```json
{
  "email": "Email is required",
  "password": "Password is required"
}
```

---

## Pretty Print with jq

If you have `jq` installed, you can format the JSON responses:

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "password123"
  }' | jq .
```

---

## Complete Testing Workflow

### Step 1: Create a user and save the token
```bash
# Sign up
RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "test123"
  }')

# Extract token (requires jq)
TOKEN=$(echo $RESPONSE | jq -r '.token')
echo "Token: $TOKEN"
```

### Step 2: Use the token to access protected resources
```bash
# Access protected data
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer $TOKEN"

# Get user info
curl -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer $TOKEN"

# Perform action
curl -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"action": "test"}'
```

---

## Testing Token Expiration

Tokens expire after 24 hours. To test expiration:
1. Get a token
2. Wait 24 hours (or modify `jwt.expiration` in application.yml to a shorter time like 60000 for 1 minute)
3. Try to use the expired token - should get "Invalid or expired token" error

---

## Debugging Tips

### Check if services are running:
```bash
# Check Auth Service
curl http://localhost:8081/api/auth/health

# Check Gateway
curl http://localhost:8080/api/auth/health

# Check Protected Service (direct access)
curl http://localhost:8082/api/protected/data
```

### View response headers:
```bash
curl -v http://localhost:8080/api/auth/health
```

### Test with verbose output:
```bash
curl -v -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "password123"
  }'
```
