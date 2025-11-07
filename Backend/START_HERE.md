# 🏁 START HERE - Aura Microservices

## 📖 Quick Navigation

| Document | Purpose |
|----------|---------|
| **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** | Complete project overview |
| **[SETUP.md](SETUP.md)** | Installation and setup instructions |
| **[QUICK_START.md](QUICK_START.md)** | Get started in 5 minutes |
| **[CURL_COMMANDS.md](CURL_COMMANDS.md)** | All curl commands for testing |
| **[TESTING_GUIDE.md](TESTING_GUIDE.md)** | Detailed testing instructions |
| **[README.md](README.md)** | Full documentation |

---

## 🚀 Quick Start (3 Steps)

### Step 1: Install Maven
```bash
brew install maven
```

### Step 2: Start Services (3 terminals)

**Terminal 1:**
```bash
cd "Backend/auth-service"
mvn clean install -DskipTests
mvn spring-boot:run
```

**Terminal 2:**
```bash
cd "Backend/api-gateway"
mvn clean install -DskipTests
mvn spring-boot:run
```

**Terminal 3:**
```bash
cd "Backend/protected-service"
mvn clean install -DskipTests
mvn spring-boot:run
```

### Step 3: Test (Terminal 4)
```bash
cd Backend
./quick-test.sh
```

---

## 🏗️ What's Included

✅ **Authentication Service** - User registration, login, JWT tokens  
✅ **API Gateway** - Centralized routing with token validation  
✅ **Protected Service** - Example authenticated endpoints  
✅ **PostgreSQL Integration** - Persistent user storage  
✅ **Complete Tests** - Automated testing scripts  
✅ **Full Documentation** - Everything you need to know  

---

## 🎯 Test it NOW

Once services are running, try this:

```bash
# 1. Create a user
curl -X POST http://localhost:8080/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "demo",
    "email": "demo@example.com",
    "password": "password123"
  }'

# 2. Copy the token from response, then:
curl -X GET http://localhost:8080/api/protected/data \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

---

## 📊 Architecture

```
Client Request
      ↓
API Gateway :8080 (JWT Validation)
      ↓
      ├─→ Auth Service :8081 → PostgreSQL
      └─→ Protected Service :8082
```

---

## 🔑 Key Features

- **JWT Authentication** - Secure token-based auth
- **Token Validation** - Automatic validation in gateway
- **User Context** - Username/role passed to services
- **Role-Based Access** - User roles included in tokens
- **Secure Passwords** - BCrypt encryption
- **RESTful APIs** - Clean API design

---

## 📝 API Endpoints

### Public (No Auth)
- `POST /api/auth/signup` - Register
- `POST /api/auth/login` - Login
- `GET /api/auth/health` - Health check

### Protected (Requires Token)
- `GET /api/protected/data` - Get data
- `GET /api/protected/user-info` - Get user info
- `POST /api/protected/action` - Perform action

---

## 🛠️ Tech Stack

- Java 21
- Spring Boot 3.2.0
- Spring Cloud Gateway
- Spring Security
- PostgreSQL
- JWT (jjwt 0.12.3)

---

## ✅ Success Checklist

- [ ] Maven installed
- [ ] All 3 services running
- [ ] Can create new user
- [ ] Receive JWT token
- [ ] Can access protected endpoints with token
- [ ] Cannot access without token

---

## 🆘 Need Help?

1. **Services won't start?**
   - Check Java version: `java -version` (need 17+)
   - Check Maven: `mvn -version`
   - Check ports: `lsof -i :8080`

2. **Database issues?**
   - Connection string in `auth-service/src/main/resources/application.yml`

3. **Token not working?**
   - Check JWT secret matches in both services
   - Verify token format: `Bearer <token>`

---

## 📚 Learn More

- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Full project details
- **[CURL_COMMANDS.md](CURL_COMMANDS.md)** - All test commands
- **[TESTING_GUIDE.md](TESTING_GUIDE.md)** - Testing examples

---

**🎉 Ready? Start with [SETUP.md](SETUP.md) or run `./quick-test.sh` if services are already running!**
