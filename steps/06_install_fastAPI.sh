#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 6. Deploy LEARNINGSTEPS TO VM1
# ==============================================================================
# Updates APT, then installs required software (python, pip, venv, postgresql-client).
# Then it verifies connection to the DB on VM2 and afterwards clones the repo, creates the database
# schema and finally installs the API-Server as a persistent service on VM1.


# --- 1. Update APT  ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "apt update && apt upgrade -y && apt autoremove -y" \
  --query "value[0].message" -o tsv

# --- 2. Install dependencies  ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "apt install python3 python3-pip python3-venv postgresql-client -y" \
  --query "value[0].message" -o tsv

# --- 3. Verify db onnection ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER PGPASSWORD=$DB_PASS psql -h $VM2_PRIVATE_IP -U $DB_USER -d learning_journal" \
  --query "value[0].message" -o tsv

# --- 4. Clone repository ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER mkdir -p $APP_DIR" \
  --query "value[0].message" -o tsv

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER git clone -b $APP_BRANCH https://github.com/CyberstepsDE/learningsteps.git $APP_DIR" \
  --query "value[0].message" -o tsv

# --- 5. Create DB schema from file ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER PGPASSWORD=$DB_PASS psql -h $VM2_PRIVATE_IP -U $DB_USER -d learning_journal -f $APP_DIR/database_setup.sql" \
  --query "value[0].message" -o tsv

# --- 6. Setup lokal.env & venv ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER echo 'DATABASE_URL=postgresql://$DB_USER:$DB_PASS@$VM2_PRIVATE_IP:5432/learning_journal' | sudo tee -a $APP_DIR/.env  > /dev/null" \
  --query "value[0].message" -o tsv

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER  python3 -m venv $APP_DIR/venv" \
  --query "value[0].message" -o tsv

# --- 7. Install Learningsteps as service --- 

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo -u $VM_ADMIN_USER $APP_DIR/venv/bin/pip install -r $APP_DIR/api/requirements.txt" \
  --query "value[0].message" -o tsv

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "sudo tee /etc/systemd/system/learningsteps.service <<'EOF'
  [Unit]
  Description=LearningSteps FastAPI
  After=network-online.target
  Wants=network-online.target

  [Service]
  User=$VM_ADMIN_USER
  WorkingDirectory=$APP_DIR/api
  ExecStart=$APP_DIR/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000
  Restart=on-failure

  [Install]
  WantedBy=multi-user.target
EOF" \
  --query "value[0].message" -o tsv

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "systemctl daemon-reload" \
  --query "value[0].message" -o tsv

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "systemctl enable --now learningsteps" \
  --query "value[0].message" -o tsv

# --- 8. Test run ---

az vm run-command invoke \
  --resource-group $RG \
  --name $VM1_NAME \
  --command-id RunShellScript \
  --scripts "systemctl is-active learningsteps && sleep 3 && curl -s http://localhost:8000/docs" \
  --query "value[0].message" -o tsv
