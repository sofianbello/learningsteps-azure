#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 3. CONFIGURE NETWORK SECURITY GROUPS (NSGs)
# ==============================================================================
# Creates 2 NSGs with respective sets of rules for the private and public subnet.
# Then assigns subnets to respective nsg.
#
# Public Rules:
# Allow TCP 22 only from ADMIN-Public-IP
# Allow any to TCP 8000 as this is the Port the LearningStepsAPI (uvicorn) listens to.
# Deny all other
#
# Private Rules:
# Allow 22 and 5432 in Private Subnet
# Deny all other

ADMIN_IP=$(curl -4 -s https://api.ipify.org)

if [ -z "$ADMIN_IP" ]; then
  echo "Error: Public IP not found"
  exit 1
fi

# --- 1. Create NSGs ---
az network nsg create \
  --resource-group $RG \
  --name "$PUBLIC_NSG_NAME"

az network nsg create \
  --resource-group $RG \
  --name "$PRIVATE_NSG_NAME"

# --- 2. Public Rules ---

az network nsg rule create \
  --resource-group $RG \
  --name allow-ssh-from-my-ip \
  --priority 100 \
  --nsg-name "$PUBLIC_NSG_NAME" \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes "$ADMIN_IP/32" \
  --destination-port-ranges 22

az network nsg rule create \
  --resource-group $RG \
  --name allow-api-8000 \
  --priority 110 \
  --nsg-name "$PUBLIC_NSG_NAME" \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes "*" \
  --destination-port-ranges 8000 # Port for uvicorn

# --- 3. Private Rules ---

az network nsg rule create \
  --name allow-postgresql-from-jumpbox \
  --resource-group $RG \
  --priority 100 \
  --nsg-name "$PRIVATE_NSG_NAME" \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes $VM1_PRIVATE_IP \
  --destination-address-prefixes "*" \
  --destination-port-ranges 5432

az network nsg rule create \
  --name allow-ssh-from-jumpbox \
  --resource-group $RG \
  --priority 110 \
  --nsg-name "$PRIVATE_NSG_NAME" \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes $VM1_PRIVATE_IP \
  --destination-address-prefixes "*" \
  --destination-port-ranges 22

az network nsg rule create \
  --name deny-all-other \
  --resource-group $RG \
  --priority 120 \
  --nsg-name "$PRIVATE_NSG_NAME" \
  --direction Inbound \
  --access Deny \
  --protocol "*" \
  --source-address-prefixes "*" \
  --destination-address-prefixes "*" \
  --destination-port-ranges "*"


# --- 4. Attach NSGs to subnets ---

az network vnet subnet update \
  --resource-group $RG \
  --vnet-name $VNET_NAME \
  --name $PUBLIC_SUBNET_NAME \
  --nsg $PUBLIC_NSG_NAME
  
az network vnet subnet update \
  --resource-group $RG \
  --vnet-name $VNET_NAME \
  --name $PRIVATE_SUBNET_NAME \
  --nsg $PRIVATE_NSG_NAME

# --- List newly created NSGs with rules ---

for NSG in $(az network nsg list -g "$RG" --query "[].name" -o tsv); do
  echo "=== $NSG"
  az network nsg rule list -g "$RG" --nsg-name "$NSG" --output table
done

echo
echo "Admin IP:$ADMIN_IP | FastAPI private: $VM1_PRIVATE_IP | PostgreSQL private: $VM2_PRIVATE_IP"