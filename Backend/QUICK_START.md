# Quick Start Guide

## 1. Start All Services

Open **3 separate terminals** and run these commands:

### Terminal 1 - Auth Service
```bash
cd "Backend/auth-service"
mvn clean install
mvn spring-boot:run
```

### Terminal 2 - API Gateway
```bash
cd "Backend/api-gateway"
mvn clean install
mvn spring-boot:run
```

### Terminal 3 - Protected Service
```bash
cd "Backend/protected-service"
mvn clean install
mvn spring-boot:run
```

Wait for all services to start successfully. You should see "Started [ServiceName]Application" in each terminal.

---

## 2. Quick Test

Open a **4th terminal** and run these commands:

### Create a user and get a token:
```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'
```

Copy the `token` value from the response.

### Access protected data with the token:
```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

Replace `YOUR_TOKEN_HERE` with the actual token.

---

## 3. Run Automated Tests

```bash
cd Backend
chmod +x test-apis.sh
./test-apis.sh
```

---

## Architecture

```
Client
  ↓
API Gateway :8080 (Token Validation)
  ↓
  ├─→ Auth Service :8081 ──→ PostgreSQL
  └─→ Protected Service :8082
```

## Services Overview

| Service | Port | Purpose |
|---------|------|---------|
| API Gateway | 8080 | Entry point, JWT validation |
| Auth Service | 8081 | User authentication, token generation |
| Protected Service | 8082 | Example protected endpoints |

## Key Features

✅ **JWT Authentication** - Secure token-based auth  
✅ **API Gateway** - Centralized routing and validation  
✅ **PostgreSQL** - Persistent user storage  
✅ **Token Validation** - Automatic validation on all protected routes  
✅ **User Context** - Username/role passed to downstream services  

## Next Steps

- See `TESTING_GUIDE.md` for detailed testing instructions
- See `README.md` for complete documentation
