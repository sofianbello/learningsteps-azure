#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 2. PROVISION VIRTUAL NETWORK AND SUBNETS
# ==============================================================================
# Creates an azure virtual network with two subnets. The first subnet can be directly
# created while provisioning the virtual network. Any additional subnet has to manually
# be created using `az network vnet sunet create`.

# --- 1. Create VNET with Public Subnet ---

az network vnet create \
    --name $VNET_NAME \
    --resource-group $RG \
    --address-prefix $VNET_PREFIX \
    --subnet-name $PUBLIC_SUBNET_NAME \
    --subnet-prefixes $PUBLIC_SUBNET_PREFIXES

# --- 2. Create additional Private Subnet ---

az network vnet subnet create \
    --name $PRIVATE_SUBNET_NAME \
    --resource-group $RG \
    --vnet-name $VNET_NAME \
    --address-prefixes $PRIVATE_SUBNET_PREFIXES \
    --default-outbound true