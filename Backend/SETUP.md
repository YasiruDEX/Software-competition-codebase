# Setup Instructions

## Prerequisites Installation

### Install Maven

#### Option 1: Using Homebrew (Recommended for macOS)
```bash
# Install Homebrew if not already installed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Maven
brew install maven

# Verify installation
mvn -version
```

#### Option 2: Manual Installation
1. Download Maven from https://maven.apache.org/download.cgi
2. Extract the archive
3. Add Maven bin directory to your PATH:
```bash
export PATH=/path/to/maven/bin:$PATH
```

## Starting the Services

After Maven is installed, open **3 separate terminals**:

### Terminal 1: Auth Service
```bash
cd "/Users/yasiru/Documents/Sem 7/Software-design-competition/Codebase/Backend/auth-service"
mvn clean install -DskipTests
mvn spring-boot:run
```

Wait until you see: `Started AuthServiceApplication`

### Terminal 2: API Gateway
```bash
cd "/Users/yasiru/Documents/Sem 7/Software-design-competition/Codebase/Backend/api-gateway"
mvn clean install -DskipTests
mvn spring-boot:run
```

Wait until you see: `Started ApiGatewayApplication`

### Terminal 3: Protected Service
```bash
cd "/Users/yasiru/Documents/Sem 7/Software-design-competition/Codebase/Backend/protected-service"
mvn clean install -DskipTests
mvn spring-boot:run
```

Wait until you see: `Started ProtectedServiceApplication`

## Verify Services are Running

In a **4th terminal**, run:

```bash
# Check Auth Service
curl http://localhost:8081/api/auth/health

# Check API Gateway (routes to Auth Service)
curl http://localhost:8080/api/auth/health
```

You should see: `Auth Service is running`

## Quick Test

### 1. Create a User
```bash
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'
```

**Save the token from the response!**

### 2. Access Protected Endpoint
```bash
# Replace YOUR_TOKEN with the actual token from step 1
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 3. Test Without Token (Should Fail)
```bash
curl -X GET http://localhost:8080/api/protected/data
```

Expected: `{"error": "Authorization header is missing"}`

## Run Automated Tests

```bash
cd "/Users/yasiru/Documents/Sem 7/Software-design-competition/Codebase/Backend"
./test-apis.sh
```

## Troubleshooting

### Port Already in Use
If you get "Port already in use" error:

```bash
# Find process using port 8080
lsof -i :8080

# Kill the process (replace PID with actual process ID)
kill -9 PID
```

### Database Connection Issues
- Verify the PostgreSQL database is accessible
- Check the connection string in `auth-service/src/main/resources/application.yml`

### Services Not Starting
- Ensure Java 17+ is installed: `java -version`
- Ensure Maven is installed: `mvn -version`
- Check for error messages in the terminal output

## Next Steps

Once all services are running:
1. See `TESTING_GUIDE.md` for detailed curl command examples
2. See `README.md` for complete architecture documentation
