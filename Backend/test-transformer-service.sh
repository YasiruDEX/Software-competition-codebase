#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

BASE_URL="http://localhost:8083"

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Transformer Service API Test${NC}"
echo -e "${YELLOW}========================================${NC}"

# Test 1: Add Transformer
echo -e "\n${GREEN}1. Adding Transformer 1...${NC}"
curl -X POST "${BASE_URL}/transformers" \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-001",
    "location": "Colombo Fort",
    "type": "Distribution",
    "region": "Western"
  }' && echo ""

sleep 1

# Test 2: Add Another Transformer
echo -e "\n${GREEN}2. Adding Transformer 2...${NC}"
curl -X POST "${BASE_URL}/transformers" \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-002",
    "location": "Kandy City",
    "type": "Power",
    "region": "Central"
  }' && echo ""

sleep 1

# Test 3: Add Third Transformer
echo -e "\n${GREEN}3. Adding Transformer 3...${NC}"
curl -X POST "${BASE_URL}/transformers" \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-003",
    "location": "Galle Road",
    "type": "Distribution",
    "region": "Southern"
  }' && echo ""

sleep 1

# Test 4: Add Fourth Transformer (same region as first)
echo -e "\n${GREEN}4. Adding Transformer 4...${NC}"
curl -X POST "${BASE_URL}/transformers" \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-004",
    "location": "Mount Lavinia",
    "type": "Power",
    "region": "Western"
  }' && echo ""

sleep 1

# Test 5: Get All Transformers
echo -e "\n${GREEN}5. Getting All Transformers...${NC}"
curl -X GET "${BASE_URL}/transformers" && echo ""

sleep 1

# Test 6: Get Transformer by ID
echo -e "\n${GREEN}6. Getting Transformer by ID (ID=1)...${NC}"
curl -X GET "${BASE_URL}/transformers/1" && echo ""

sleep 1

# Test 7: Get Transformers by Region
echo -e "\n${GREEN}7. Getting Transformers by Region (Western)...${NC}"
curl -X GET "${BASE_URL}/transformers/region/Western" && echo ""

sleep 1

# Test 8: Get Transformers by Type
echo -e "\n${GREEN}8. Getting Transformers by Type (Distribution)...${NC}"
curl -X GET "${BASE_URL}/transformers/type/Distribution" && echo ""

sleep 1

# Test 9: Get Transformers by Pole Number
echo -e "\n${GREEN}9. Getting Transformers by Pole Number (POLE-002)...${NC}"
curl -X GET "${BASE_URL}/transformers/pole/POLE-002" && echo ""

sleep 1

# Test 10: Update Transformer
echo -e "\n${GREEN}10. Updating Transformer (ID=1)...${NC}"
curl -X PUT "${BASE_URL}/transformers/1" \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-001-UPDATED",
    "location": "Colombo Fort - Updated Location",
    "type": "Distribution",
    "region": "Western Province"
  }' && echo ""

sleep 1

# Test 11: Verify Update
echo -e "\n${GREEN}11. Verifying Update (Get ID=1)...${NC}"
curl -X GET "${BASE_URL}/transformers/1" && echo ""

sleep 1

# Test 12: Delete Transformer
echo -e "\n${GREEN}12. Deleting Transformer (ID=3)...${NC}"
curl -X DELETE "${BASE_URL}/transformers/3" && echo ""

sleep 1

# Test 13: Verify Deletion
echo -e "\n${GREEN}13. Verifying Deletion (Get All Transformers)...${NC}"
curl -X GET "${BASE_URL}/transformers" && echo ""

sleep 1

# Test 14: Try to Get Deleted Transformer (should fail)
echo -e "\n${GREEN}14. Trying to Get Deleted Transformer (ID=3) - Should Fail...${NC}"
curl -X GET "${BASE_URL}/transformers/3" && echo ""

sleep 1

# Test 15: Add Transformer with Custom Date
echo -e "\n${GREEN}15. Adding Transformer with Custom Date...${NC}"
curl -X POST "${BASE_URL}/transformers" \
  -H "Content-Type: application/json" \
  -d '{
    "poleNo": "POLE-005",
    "location": "Jaffna",
    "type": "Distribution",
    "region": "Northern",
    "addedDate": "2024-01-15"
  }' && echo ""

sleep 1

# Test 16: Get Transformers by Region (Northern)
echo -e "\n${GREEN}16. Getting Transformers by Region (Northern)...${NC}"
curl -X GET "${BASE_URL}/transformers/region/Northern" && echo ""

echo -e "\n${YELLOW}========================================${NC}"
echo -e "${YELLOW}Test Complete!${NC}"
echo -e "${YELLOW}========================================${NC}"
