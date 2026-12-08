#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# DEPLOY VIRTUAL MACHINES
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
    --name "VulnVM" \
    --resource-group $RG \
    --image $VM_IMAGE \
    --private-ip-address "10.0.1.100" \
    --size "$VM_SIZE" \
    --nsg "" \
    --admin-username $VM_ADMIN_USER \
    "${AUTH_ARGS[@]}" \
    --no-wait

# --- Verification ---

az vm list \
  --resource-group $RG \
  -d \
  --query "[].{name:name, public:publicIps, private:privateIps}" \
  --output table
