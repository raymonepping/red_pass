#!/usr/bin/env bash
# make up — the counterpart of `make down`: start the stopped red_pass VMs,
# unseal the seal Vault (the cluster auto-unseals from it), then run the full,
# idempotent `make lab`. `make lab` alone cannot do this: after a stop the seal
# Vault comes back sealed and the converge phase waits on it.
set -euo pipefail
SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "${SCRIPT_DIR}/common.sh"

step() { printf '\n\033[1;7m up %s \033[0m %s\n\n' "$1" "$2" >&2; }
started=${SECONDS}

step 1/3 "start the eight VMs (provision; never relaunches)"
"${SCRIPT_DIR}/ansible-run.sh" provision
step 2/3 "unseal red-vault-s; the cluster auto-unseals"
"${SCRIPT_DIR}/ansible-run.sh" unseal
step 3/3 "make lab: converge and validate everything"
"${SCRIPT_DIR}/lab.sh"

info "red_pass up in $(((SECONDS - started) / 60)) min"
