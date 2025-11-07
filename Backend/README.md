# Aura Microservices - Authentication & API Gateway

This project contains three Spring Boot microservices:
1. **Auth Service** (Port 8081) - Handles user authentication and JWT token management
2. **API Gateway** (Port 8080) - Routes requests and validates JWT tokens
3. **Protected Service** (Port 8082) - Example service with protected endpoints

## Prerequisites

- Java 17 or higher
- Maven 3.6+
- PostgreSQL database (already configured)

## Project Structure

```
Backend/
├── auth-service/          # Authentication service
├── api-gateway/           # API Gateway with JWT validation
└── protected-service/     # Example protected service
```

## Setup & Running

### 1. Start Auth Service
```bash
cd auth-service
mvn clean install
mvn spring-boot:run
```

### 2. Start API Gateway
```bash
cd api-gateway
mvn clean install
mvn spring-boot:run
```

### 3. Start Protected Service
```bash
cd protected-service
mvn clean install
mvn spring-boot:run
```

## API Endpoints

### Auth Service (via Gateway: http://localhost:8080)

#### Sign Up
```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'
```

#### Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123"
  }'
```

#### Health Check (No Auth Required)
```bash
curl http://localhost:8080/api/auth/health
```

### Protected Service (via Gateway: http://localhost:8080)

#### Get Protected Data (Requires Authentication)
```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

#### Get User Info (Requires Authentication)
```bash
curl -X GET http://localhost:8080/api/protected/user-info \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

#### Perform Action (Requires Authentication)
```bash
curl -X POST http://localhost:8080/api/protected/action \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "action": "test_action"
  }'
```

## Testing Flow

1. **Sign up a new user**:
```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "secure123"
  }'
```

2. **Login and get token**:
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "secure123"
  }'
```

Save the token from the response.

3. **Access protected endpoint with token**:
```bash
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer eyJhbGciOiJIUzM4NCJ9..."
```

4. **Try without token (should fail)**:
```bash
curl -X GET http://localhost:8080/api/protected/data
```

## Features

- ✅ JWT-based authentication
- ✅ Token validation in API Gateway
- ✅ PostgreSQL database integration
- ✅ Password encryption (BCrypt)
- ✅ User registration and login
- ✅ Protected routes
- ✅ User information passed to downstream services
- ✅ Token expiration (24 hours)
- ✅ Role-based access information

## Database Configuration

The auth service is configured to connect to your PostgreSQL database:
- Host: dpg-d42ohln5r7bs73b6to40-a
- Database: aura_db_27va
- User: aura_user

The `users` table will be created automatically when you start the auth service.

## Architecture

```
Client Request → API Gateway (8080) → JWT Validation → Downstream Services
                     ↓
              Auth Service (8081) ← PostgreSQL Database
                     ↓
           Protected Service (8082)
```

## Token Validation

The API Gateway validates JWT tokens for all routes except:
- `/api/auth/signup`
- `/api/auth/login`
- `/api/auth/health`

Valid tokens include user information in headers (`X-User-Username`, `X-User-Role`) passed to downstream services.
