#!/usr/bin/env bash
# ==============================================================================
# 0. EXPORT ENVIRONMENT VARIABLES
# ==============================================================================
# Load all variables defined in .env and export in current source/runtime.

# --- Check if .env loaded ---

[[ -n "${ENV_LOADED:-}" ]] && return 0
export ENV_LOADED=1

# --- Export .env ---

set -a
source "$(dirname "${BASH_SOURCE[0]}")/../.env"
set +a

# --- Set Root Directory and Azure Subscription ---

export ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export SUBSCRIPTION="$(az account show --query id -o tsv)"
