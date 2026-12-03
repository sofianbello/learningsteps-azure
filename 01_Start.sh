#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/helpers/_load_variables.sh"
# ==============================================================================
# ALL SKRIPTS CHAINED TO A SINGLE RUN COMMAND
# ==============================================================================
# Sequentially runs every steps after another to fast and comfortably deploy a 
# two tier architecture with the settings defined in .env

set -e

"$ROOT_DIR/steps/"01_create_resource_group.sh && \
"$ROOT_DIR/steps/"02_create_vnet.sh && \
"$ROOT_DIR/steps/"03_configure_nsg.sh && \
"$ROOT_DIR/steps/"04_create_vm.sh && \
"$ROOT_DIR/steps/"05_install_postgresql.sh && \
"$ROOT_DIR/steps/"06_install_fastAPI.sh && \
"$ROOT_DIR/steps/"07_testing_api.sh
