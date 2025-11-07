# Complete CURL Testing Commands

## Service URLs
- **API Gateway**: http://localhost:8080
- **Auth Service**: http://localhost:8081 (can be accessed directly or through gateway)
- **Protected Service**: http://localhost:8082 (should be accessed through gateway)

---

## 🧪 Test Suite

### Test 1: Health Check
```bash
curl http://localhost:8080/api/auth/health
```

---

### Test 2: Sign Up (Create New User)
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

---

### Test 3: Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "password123"
  }'
```

---

### Test 4: Access Protected Endpoint WITHOUT Token ❌
```bash
curl -v -X GET http://localhost:8080/api/protected/data
```

**Expected:** 401 Unauthorized
```json
{"error": "Authorization header is missing"}
```

---

### Test 5: Access Protected Endpoint WITH Token ✅
```bash
# Replace YOUR_TOKEN with actual token from Test 2 or 3
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer YOUR_TOKEN"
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

### Test 6: Get User Info
```bash
curl -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Expected Response:**
```json
{
  "username": "john_doe",
  "role": "USER"
}
```

---

### Test 7: Perform Protected Action
```bash
curl -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer YOUR_TOKEN" \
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

### Test 8: Invalid Token ❌
```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer invalid_token_123"
```

**Expected:** 401 Unauthorized
```json
{"error": "Token validation failed: ..."}
```

---

### Test 9: Wrong Password ❌
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "wrongpassword"
  }'
```

**Expected:** Error message

---

### Test 10: Duplicate Username ❌
```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "different@example.com",
    "password": "password123"
  }'
```

**Expected:** Error - "Username already exists"

---

## 🔄 Automated Testing Workflow

### Using Variables (Bash)
```bash
# Step 1: Sign up and extract token
RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser_'$(date +%s)'",
    "email": "test_'$(date +%s)'@example.com",
    "password": "password123"
  }')

# Extract token (requires jq)
TOKEN=$(echo $RESPONSE | jq -r '.token')
echo "Token: $TOKEN"

# Step 2: Use token to access protected resources
echo "\n--- Testing Protected Data ---"
curl -s -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer $TOKEN" | jq .

echo "\n--- Testing User Info ---"
curl -s -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer $TOKEN" | jq .

echo "\n--- Testing Protected Action ---"
curl -s -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"action": "test_action"}' | jq .
```

---

## 📋 Testing Checklist

- [ ] Health check works without authentication
- [ ] Can create new user with valid data
- [ ] Receive JWT token after signup
- [ ] Can login with created user
- [ ] Cannot access protected endpoints without token
- [ ] Can access protected endpoints with valid token
- [ ] Token includes user information (username, role)
- [ ] Invalid token is rejected
- [ ] Expired token is rejected (after 24 hours)
- [ ] Cannot create duplicate username
- [ ] Cannot create duplicate email
- [ ] Wrong password is rejected
- [ ] User context is passed to downstream services

---

## 🐛 Debugging Commands

### Check if services are running
```bash
# Check ports
lsof -i :8080  # API Gateway
lsof -i :8081  # Auth Service
lsof -i :8082  # Protected Service

# Test direct service access (bypass gateway)
curl http://localhost:8081/api/auth/health
curl http://localhost:8082/api/protected/data  # Should work without auth when accessed directly
```

### View detailed response
```bash
curl -v -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "password123"
  }'
```

### Check database connection
```bash
# If psql is installed
psql postgresql://aura_user:sIukVy9iPwzQLdNJBvVhLaSmAkXYJUgp@dpg-d42ohln5r7bs73b6to40-a/aura_db_27va -c "SELECT * FROM users;"
```

---

## 📊 Expected HTTP Status Codes

| Endpoint | Method | Auth Required | Success Code | Error Code |
|----------|--------|---------------|--------------|------------|
| /api/auth/health | GET | No | 200 | - |
| /api/auth/signup | POST | No | 200 | 400, 409 |
| /api/auth/login | POST | No | 200 | 401 |
| /api/auth/validate | POST | No | 200 | 401 |
| /api/protected/data | GET | Yes | 200 | 401 |
| /api/protected/user-info | GET | Yes | 200 | 401 |
| /api/protected/action | POST | Yes | 200 | 401 |

---

## 🎯 Token Verification

The API Gateway automatically validates JWT tokens for protected routes:

1. Extracts token from `Authorization: Bearer <token>` header
2. Validates token signature using JWT secret
3. Checks token expiration
4. Extracts user information (username, role)
5. Passes user info to downstream services via headers:
   - `X-User-Username`
   - `X-User-Role`

---

## 💡 Tips

1. **Save your token**: Copy the token value after signup/login
2. **Use jq**: Install `jq` for pretty JSON formatting: `brew install jq`
3. **Environment variables**: Store token in variable for easy reuse:
   ```bash
   export TOKEN="your_token_here"
   curl -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/protected/data
   ```
4. **Postman alternative**: You can use these curl commands directly or convert them for Postman/Insomnia
