#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/helpers/_load_variables.sh"
# ==============================================================================
# REMOVE RESOURCE GROUP & ALL RESOURCES (CLEANUP)
# ==============================================================================
# Fully removes the entire resource group (--no-wait) no questions asked
# (--yes) to avoid orphans and additional costs.

az group delete \
  --name "$RG" \
  --yes \
  --no-wait

ssh-keygen -R "$VM2_PRIVATE_IP"