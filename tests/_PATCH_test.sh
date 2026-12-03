#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 7. CRUD API TEST
# ==============================================================================

echo "# --- 0. Get Public IP ---"

learningSteps_API_IP=$(az vm show -g $RG -n $VM1_NAME -d --query publicIps -o tsv)
echo "AZURE PUBLIC IP: $learningSteps_API_IP"

echo "# --- 1. POST ---"

curl -s -X 'POST' \
  "$learningSteps_API_IP:8000/entries" \
  -H 'accept: */*' \
  -H 'Content-Type: application/json' \
  -d '{
  "work": "This is an automated Message 1",
  "struggle": "Learning to automate everything with bash scripts",
  "intention": "Complete Weeks Project and Learn Azure CLI & Git"
  }' | jq -r '.entry.id'

curl -s -X 'POST' \
  "$learningSteps_API_IP:8000/entries" \
  -H 'accept: */*' \
  -H 'Content-Type: application/json' \
  -d '{
  "work": "This is an automated Message 2./",
  "struggle": "Learning to automate everything with bash scripts",
  "intention": "Complete Weeks Project and Learn Azure CLI & Git"
  }' | jq -r '.entry.id'


curl -s -X 'POST' \
  "$learningSteps_API_IP:8000/entries" \
  -H 'accept: */*' \
  -H 'Content-Type: application/json' \
  -d '{
  "work": "This is an automated Message 3",
  "struggle": "Learning to automate everything with bash scripts",
  "intention": "Complete Weeks Project and Learn Azure CLI & Git"
  }' | jq -r '.entry.id'

echo "# --- 2. Reboot ---"

az vm restart \
  --resource-group $RG \
  --name $VM1_NAME 

echo "# --- 3. GET All Entries ---"

curl -sS -X 'GET' \
  "$learningSteps_API_IP:8000/entries" \
  --retry-connrefused \
  --retry 3 \
  -H 'accept: */*' | jq
