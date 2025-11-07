# Transformer Management Service

## Overview

The Transformer Management Service is a RESTful API service for managing electrical transformer data. It provides full CRUD (Create, Read, Update, Delete) operations for transformer records.

## Service Details

- **Port**: 8083
- **Base URL**: `http://localhost:8083`
- **Database**: H2 (in-memory)
- **H2 Console**: `http://localhost:8083/h2-console`

## Transformer Data Model

Each transformer has the following fields:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | Long | Auto-generated | Unique identifier |
| poleNo | String | Yes | Pole number (text) |
| location | String | Yes | Physical location (text) |
| type | String | Yes | Transformer type (text) |
| region | String | Yes | Geographic region (text) |
| addedDate | Date | Auto-generated | Date when transformer was added |

## API Endpoints

### 1. Add Transformer
**POST** `/transformers`

Create a new transformer record.

**Request Body:**
```json
{
  "poleNo": "POLE-001",
  "location": "Colombo Fort",
  "type": "Distribution",
  "region": "Western"
}
```

**Optional**: Include `addedDate` field (format: YYYY-MM-DD)

**Response:**
```json
{
  "message": "Transformer added successfully",
  "transformer": {
    "id": 1,
    "poleNo": "POLE-001",
    "location": "Colombo Fort",
    "type": "Distribution",
    "region": "Western",
    "addedDate": "2025-11-07"
  }
}
```

**cURL Example:**
```bash
curl -X POST http://localhost:8083/transformers \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-001",
    "location": "Colombo Fort",
    "type": "Distribution",
    "region": "Western"
  }'
```

### 2. Get All Transformers
**GET** `/transformers`

Retrieve all transformer records.

**Response:**
```json
[
  {
    "id": 1,
    "poleNo": "POLE-001",
    "location": "Colombo Fort",
    "type": "Distribution",
    "region": "Western",
    "addedDate": "2025-11-07"
  },
  ...
]
```

**cURL Example:**
```bash
curl -X GET http://localhost:8083/transformers
```

### 3. Get Transformer by ID
**GET** `/transformers/{id}`

Retrieve a specific transformer by its ID.

**Response:**
```json
{
  "id": 1,
  "poleNo": "POLE-001",
  "location": "Colombo Fort",
  "type": "Distribution",
  "region": "Western",
  "addedDate": "2025-11-07"
}
```

**cURL Example:**
```bash
curl -X GET http://localhost:8083/transformers/1
```

### 4. Get Transformers by Region
**GET** `/transformers/region/{region}`

Retrieve all transformers in a specific region.

**cURL Example:**
```bash
curl -X GET http://localhost:8083/transformers/region/Western
```

### 5. Get Transformers by Pole Number
**GET** `/transformers/pole/{poleNo}`

Retrieve transformers by pole number.

**cURL Example:**
```bash
curl -X GET http://localhost:8083/transformers/pole/POLE-001
```

### 6. Get Transformers by Type
**GET** `/transformers/type/{type}`

Retrieve all transformers of a specific type.

**cURL Example:**
```bash
curl -X GET http://localhost:8083/transformers/type/Distribution
```

### 7. Update Transformer
**PUT** `/transformers/{id}`

Update an existing transformer record.

**Request Body:**
```json
{
  "poleNo": "POLE-001-UPDATED",
  "location": "Colombo Fort - Updated",
  "type": "Distribution",
  "region": "Western Province"
}
```

**Response:**
```json
{
  "message": "Transformer updated successfully",
  "transformer": {
    "id": 1,
    "poleNo": "POLE-001-UPDATED",
    "location": "Colombo Fort - Updated",
    "type": "Distribution",
    "region": "Western Province",
    "addedDate": "2025-11-07"
  }
}
```

**cURL Example:**
```bash
curl -X PUT http://localhost:8083/transformers/1 \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-001-UPDATED",
    "location": "Colombo Fort - Updated",
    "type": "Distribution",
    "region": "Western Province"
  }'
```

### 8. Delete Transformer
**DELETE** `/transformers/{id}`

Delete a transformer record.

**Response:**
```json
{
  "message": "Transformer deleted successfully"
}
```

**cURL Example:**
```bash
curl -X DELETE http://localhost:8083/transformers/1
```

## Quick Test Guide

### 1. Start the Service

```bash
cd Backend/transformer-service
mvn spring-boot:run
```

Wait for the message: "Started TransformerServiceApplication"

### 2. Test with cURL Commands

#### Add Some Transformers:
```bash
# Transformer 1
curl -X POST http://localhost:8083/transformers \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-001",
    "location": "Colombo Fort",
    "type": "Distribution",
    "region": "Western"
  }'

# Transformer 2
curl -X POST http://localhost:8083/transformers \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-002",
    "location": "Kandy City",
    "type": "Power",
    "region": "Central"
  }'

# Transformer 3
curl -X POST http://localhost:8083/transformers \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-003",
    "location": "Galle Road",
    "type": "Distribution",
    "region": "Southern"
  }'
```

#### View All Transformers:
```bash
curl -X GET http://localhost:8083/transformers
```

#### View by Region:
```bash
curl -X GET http://localhost:8083/transformers/region/Western
```

#### View by Type:
```bash
curl -X GET http://localhost:8083/transformers/type/Distribution
```

#### Update a Transformer:
```bash
curl -X PUT http://localhost:8083/transformers/1 \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-001-UPDATED",
    "location": "Colombo Fort - New Location",
    "type": "Distribution",
    "region": "Western Province"
  }'
```

#### Delete a Transformer:
```bash
curl -X DELETE http://localhost:8083/transformers/3
```

### 3. Run Automated Tests

Use the provided test script:

```bash
cd Backend
./test-transformer-service.sh
```

This will run a comprehensive test suite covering all endpoints.

## Error Handling

The service provides appropriate HTTP status codes and error messages:

- **200 OK**: Successful GET/PUT/DELETE
- **201 Created**: Successful POST
- **404 Not Found**: Transformer ID doesn't exist
- **400 Bad Request**: Invalid request data (validation errors)

Example error response:
```json
{
  "error": "Transformer not found with id: 999"
}
```

## H2 Database Console

Access the H2 console to view/query data directly:

1. Open: `http://localhost:8083/h2-console`
2. Settings:
   - JDBC URL: `jdbc:h2:mem:transformerdb`
   - Username: `sa`
   - Password: (leave empty)
3. Click "Connect"

## Integration with API Gateway

To route requests through the API Gateway (port 8080), update the gateway configuration to include:

```yaml
- id: transformer-service
  uri: http://localhost:8083
  predicates:
    - Path=/transformers/**
```

Then access via: `http://localhost:8080/transformers/**`

## Testing with Postman

Import this collection or use these settings:

1. **Add Transformer**
   - Method: POST
   - URL: `http://localhost:8083/transformers`
   - Headers: `Content-Type: application/json`
   - Body: Raw JSON with transformer data

2. **Get All**
   - Method: GET
   - URL: `http://localhost:8083/transformers`

3. **Update**
   - Method: PUT
   - URL: `http://localhost:8083/transformers/1`
   - Headers: `Content-Type: application/json`
   - Body: Raw JSON with updated data

4. **Delete**
   - Method: DELETE
   - URL: `http://localhost:8083/transformers/1`

## Troubleshooting

### Port Already in Use
```bash
lsof -ti:8083 | xargs kill -9
```

### Service Not Starting
Check if Java 21 is being used:
```bash
java -version
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
```

### Build Issues
```bash
cd transformer-service
mvn clean install -DskipTests
```

## Architecture

```
┌─────────────────────┐
│   REST Client       │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ TransformerController│
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ TransformerService  │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│TransformerRepository│
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   H2 Database       │
│  (In-Memory)        │
└─────────────────────┘
```

## Future Enhancements

1. Add authentication/authorization
2. Implement pagination for large datasets
3. Add search functionality (by location, date range, etc.)
4. Export data to CSV/Excel
5. Add audit logging
6. Implement data validation rules
7. Add support for PostgreSQL (production)
