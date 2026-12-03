#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 5. INSTALL POSTGRESQL ON VM2 
# ==============================================================================
# Updates the APT, installs postgresql and postgresql-contrib.
# Creates postgresql user, a postgresql db 'learning_journal' and configures PostgreSQL
# to only allow the new user to access that DB.
#
# More Info: https://www.geeksforgeeks.org/postgresql/how-to-configure-postgresql-in-linux/
#



# --- 1. Update APT ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y" \
  --query "value[0].message" -o tsv

# [Optional] Reboot after Kernel-Update

# az vm run-command invoke \
#  --resource-group $RG \
#  --name $VM2_NAME \
#  --command-id RunShellScript \
#  --scripts "sudo reboot"

# --- 2. Install PostgreSQL ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "sudo apt install postgresql postgresql-contrib -y && service postgresql status" \
  --query "value[0].message" -o tsv

# --- 3. Create DB User  ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u postgres psql -c \"CREATE USER $DB_USER PASSWORD '$DB_PASS';\"" \
  --query "value[0].message" -o tsv

# --- 4. Create learning_journal database ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u postgres psql -c \"CREATE DATABASE learning_journal OWNER $DB_USER;\"" \
  --query "value[0].message" -o tsv

# --- 5. Configure PostgreSQl ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "echo \"listen_addresses = 'localhost,$VM2_PRIVATE_IP'\" | sudo tee -a /etc/postgresql/14/main/conf.d/listen-addresses.conf" \
  --query "value[0].message" -o tsv

# --- 6. Configure DB Access ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "echo \"host  learning_journal  $DB_USER  $VM1_PRIVATE_IP/32  scram-sha-256\" | sudo tee -a /etc/postgresql/14/main/pg_hba.conf" \
  --query "value[0].message" -o tsv

# --- 7. Restart PostgreSQL ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM2_NAME \
  --command-id RunShellScript \
  --scripts "sudo service postgresql restart"\
  --query "value[0].message" -o tsv