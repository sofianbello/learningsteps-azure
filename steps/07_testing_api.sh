#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../helpers/_load_variables.sh"
# ==============================================================================
# 7. CRUD API TESTs
# ==============================================================================

"$ROOT_DIR/tests/"_CRUD_test.sh

