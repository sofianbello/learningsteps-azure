#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# FULL CRUD-TEST
# ==============================================================================

echo "# --- 0. Get Public IP ---"

learningSteps_API_IP=$(az vm show -g $RG -n $VM1_NAME -d --query publicIps -o tsv)
echo "AZURE PUBLIC IP: $learningSteps_API_IP"

echo "# --- 1. POST ---"

ENTRY_ID=$(curl -s -X 'POST' \
  "$learningSteps_API_IP:8000/entries" \
  -H 'accept: */*' \
  -H 'Content-Type: application/json' \
  -d '{
  "work": "This is an automated Message",
  "struggle": "Learning to automate everything with bash scripts",
  "intention": "Complete Weeks Project and Learn Azure CLI & Git"
  }' | jq -r '.entry.id')

echo "# --- 2. GET All Entries ---"

curl -s -X 'GET' \
  "$learningSteps_API_IP:8000/entries" \
  -H 'accept: */*' | jq

echo "# --- 3. GET one specific entry) ---"

curl -s -X 'GET' \
  "$learningSteps_API_IP:8000/entries/$ENTRY_ID" \
  -H 'accept: */*' | jq

echo "# --- 4. Patch (Specific Entry) ---"

curl -s -X 'PATCH' \
  "$learningSteps_API_IP:8000/entries/$ENTRY_ID" \
  -H 'accept: */*' \
  -H 'Content-Type: application/json' \
  -d '{
  "work": "Studied FastAPI and built my first API endpoints",
  "new": "Other Etry Type"
  }' | jq

echo "# --- Verify Patch ---"

curl -s -X 'GET' \
  "$learningSteps_API_IP:8000/entries/$ENTRY_ID" \
  -H 'accept: */*' | jq


echo "# --- 5. DELETE (Specific Entry) ---"

curl -s -X 'DELETE' \
  "$learningSteps_API_IP:8000/entries/$ENTRY_ID" \
  -H 'accept: */*' | jq

echo "# --- 6. DELETE ALL Entries ---"

curl -s -X 'DELETE' \
  "$learningSteps_API_IP:8000/entries" \
  -H 'accept: */*' | jq