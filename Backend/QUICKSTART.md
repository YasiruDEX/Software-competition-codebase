# AURA Authentication System - Quick Start Guide

## Overview

This microservices-based authentication system consists of three services:
- **auth-service** (Port 8081): Handles user registration, login, and JWT token management
- **api-gateway** (Port 8080): Routes requests and validates JWT tokens
- **protected-service** (Port 8082): Example protected service requiring authentication

## Prerequisites

- Java 21 (JDK 21.0.8 or later)
- Maven 3.9+
- PostgreSQL (for production) or use H2 (for development)

## Quick Start (Development Mode with H2)

The system is pre-configured to use an in-memory H2 database for easy local development.

### 1. Build and Start All Services

```bash
cd Backend
./start-all.sh
```

This script will:
- Kill any processes on ports 8080, 8081, 8082
- Build all three services
- Start them with proper configuration
- Create log files for each service

### 2. Verify Services are Running

Check the logs:
```bash
tail -f auth-service.log
tail -f api-gateway.log
tail -f protected-service.log
```

Or check if ports are listening:
```bash
lsof -i:8080  # API Gateway
lsof -i:8081  # Auth Service
lsof -i:8082  # Protected Service
```

### 3. Test the System

#### Register a New User
```bash
curl -X POST http://localhost:8080/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123",
    "email": "test@example.com",
    "role": "USER"
  }'
```

#### Login
```bash
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123"
  }'
```

Save the token from the response.

#### Access Protected Endpoint
```bash
curl -X GET http://localhost:8080/api/hello \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 4. Stop All Services

```bash
./stop-all.sh
```

## Database Configuration

### Development Mode (H2 - Default)

The system uses H2 in-memory database by default. Data is lost when services restart.

**H2 Console Access:**
- URL: http://localhost:8081/h2-console
- JDBC URL: `jdbc:h2:mem:authdb`
- Username: `sa`
- Password: (leave empty)

### Production Mode (PostgreSQL)

To use PostgreSQL, update `Backend/auth-service/src/main/resources/application.yml`:

```yaml
spring:
  profiles:
    active: prod  # Change from 'dev' to 'prod'
```

Then create `application-prod.yml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/aura_db
    username: your_username
    password: your_password
    driver-class-name: org.postgresql.Driver
  jpa:
    hibernate:
      ddl-auto: update
    properties:
      hibernate:
        dialect: org.hibernate.dialect.PostgreSQLDialect
```

**Setup PostgreSQL:**
```bash
# Create database
createdb aura_db

# Or using psql
psql -U postgres
CREATE DATABASE aura_db;
CREATE USER aura_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE aura_db TO aura_user;
```

## Manual Service Management

### Build Individual Services

```bash
# Auth Service
cd Backend/auth-service
mvn clean package -DskipTests

# API Gateway
cd Backend/api-gateway
mvn clean package -DskipTests

# Protected Service
cd Backend/protected-service
mvn clean package -DskipTests
```

### Run Individual Services

```bash
# Auth Service (with dev profile for H2)
cd Backend/auth-service
SPRING_PROFILES_ACTIVE=dev mvn spring-boot:run

# API Gateway
cd Backend/api-gateway
mvn spring-boot:run

# Protected Service
cd Backend/protected-service
mvn spring-boot:run
```

## API Endpoints

### Auth Service (via API Gateway)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/auth/signup` | Register new user | No |
| POST | `/auth/login` | Login and get JWT | No |
| POST | `/auth/validate` | Validate JWT token | No |

### Protected Service (via API Gateway)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/api/hello` | Get welcome message | Yes |
| GET | `/api/user` | Get user info | Yes |
| GET | `/api/admin` | Admin only endpoint | Yes (ADMIN role) |

## Troubleshooting

### Port Already in Use

```bash
# Find and kill process on port
lsof -ti:8080 | xargs kill -9
lsof -ti:8081 | xargs kill -9
lsof -ti:8082 | xargs kill -9
```

### Java Version Issues

Ensure you're using Java 21:
```bash
java -version  # Should show Java 21
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
```

### Database Connection Failed

If using PostgreSQL and seeing connection errors:
1. Verify PostgreSQL is running: `pg_isready`
2. Check database exists: `psql -l | grep aura_db`
3. Verify credentials in `application.yml`

For H2 (development):
- No setup needed, it's in-memory
- Access console at http://localhost:8081/h2-console

### Build Failures

```bash
# Clean all Maven caches and rebuild
cd Backend
mvn clean install -DskipTests
```

## Architecture

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │
       ▼
┌─────────────────────┐
│   API Gateway       │  Port 8080
│  (JWT Validation)   │
└──────┬──────────────┘
       │
       ├──────────────────┐
       │                  │
       ▼                  ▼
┌─────────────┐    ┌──────────────────┐
│Auth Service │    │Protected Service │
│  Port 8081  │    │    Port 8082     │
└──────┬──────┘    └──────────────────┘
       │
       ▼
┌─────────────┐
│  Database   │
│ (H2/Postgres)│
└─────────────┘
```

## Configuration Files

- `Backend/auth-service/src/main/resources/application.yml` - Production config
- `Backend/auth-service/src/main/resources/application-dev.yml` - Development config (H2)
- `Backend/api-gateway/src/main/resources/application.yml` - Gateway config
- `Backend/protected-service/src/main/resources/application.yml` - Protected service config

## Security Notes

- JWT secret is configured in `application.yml` - **change this in production**
- Default token expiration: 24 hours
- Passwords are encrypted using BCrypt
- All endpoints except `/auth/signup` and `/auth/login` require authentication

## Support

For detailed API documentation and testing scripts, see:
- `Backend/DOCUMENTATION.md`
- `Backend/test-api.sh`
