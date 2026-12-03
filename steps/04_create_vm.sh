#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 4. DEPLOY VIRTUAL MACHINES
# ==============================================================================

# --- Check Authentication Method --- 
# If SSH is configured in .env the az vm create command will load public key with 
# ${AUTH_ARGS[@]}". Otherwise the admin password will be used. If no admin password 
# is set in .env the user will be prompted to enter a new password whilst creating the VM.

 if [ "$VM_AUTH_TYPE" = "ssh" ]; then
  AUTH_ARGS=(--authentication-type ssh --ssh-key-values "$VM_SSH_KEY_PUB")
else
  [ -z "$ADMIN_PASS" ] && { read -rsp "Admin-Password for $VM_ADMIN_USER: " ADMIN_PASS; echo; }
  AUTH_ARGS=(--admin-password "$ADMIN_PASS")
fi

# --- [Optional] Disable Region Suggestion ---

az config set core.display_region_identified=false

# --- VM1: FastAPI Server ---

az vm create \
    --name $VM1_NAME \
    --resource-group $RG \
    --image $VM_IMAGE \
    --private-ip-address $VM1_PRIVATE_IP \
    --vnet-name $VNET_NAME \
    --subnet $PUBLIC_SUBNET_NAME \
    --size "$VM_SIZE" \
    --nsg "" \
    --admin-username $VM_ADMIN_USER \
    "${AUTH_ARGS[@]}" \
    --no-wait

# --- VM2: PostgreSQL Server ---

az vm create \
    --name $VM2_NAME \
    --resource-group $RG \
    --image $VM_IMAGE \
    --private-ip-address $VM2_PRIVATE_IP \
    --vnet-name $VNET_NAME \
    --subnet $PRIVATE_SUBNET_NAME \
    --public-ip-address "" \
    --nsg "" \
    --size "$VM_SIZE" \
    --admin-username $VM_ADMIN_USER \
    "${AUTH_ARGS[@]}"

# --- Verification ---

az vm list \
  --resource-group $RG \
  -d \
  --query "[].{name:name, public:publicIps, private:privateIps}" \
  --output table
