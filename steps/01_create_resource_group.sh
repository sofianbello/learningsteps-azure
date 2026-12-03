#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 1. CREATE A RESSOURCE GROUP
# ==============================================================================
# Creates a new Azure Resource Group as a logical container for all subsequently
# deployed project resources.

az group create \
  --name "$RG" \
  --location "$LOCATION"
