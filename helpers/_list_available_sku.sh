#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/_load_variables.sh"
# ==============================================================================
# 0. LIST AVAILABLE SKUs IN CURRENT SUBSCRIPTION
# ==============================================================================
# Use --size to filter for specific SKUs.
# Use --all to also display unavailable SKU with restriction reason

az vm list-skus \
  --location $LOCATION \
  --resource-type virtualMachines \
  --size ${VM_SIZE:0:10} \
  --query "[].{name:name, restrictions:restrictions[0].reasonCode, vCPUs:capabilities[?name=='vCPUs'].value | [0], MemoryGB:capabilities[?name=='MemoryGB'].value | [0]}" \
  --output table