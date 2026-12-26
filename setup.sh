#!/bin/bash
# Set up the BitBake environment for this build directory.
# Source it in every new terminal (running it would lose the environment on exit):
#
#   source ~/surveillance/build-sys/setup.sh          # asks for the build type
#   source ~/surveillance/build-sys/setup.sh 0        # development
#   source ~/surveillance/build-sys/setup.sh 1        # production
#
# Development allows password-less root login (debug-tweaks); production does not.
# The choice applies to this terminal only and overrides the default in local.conf.

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    echo "This script must be sourced:  source $0" >&2
    exit 1
fi

# A function keeps variables local and lets us 'return' without closing the terminal.
_surveillance_setup() {
    local RED='\033[0;31m' GREEN='\033[0;32m' YELLOW='\033[1;33m' NC='\033[0m'
    local build_dir build_type="$1"

    build_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || return 1

    # STEP 0 - Choose the build type
    if [[ -z "$build_type" ]]; then
        printf "Enter intended build type:\n    ${GREEN}[DEVELOPMENT]:${NC} 0\n    ${YELLOW}[PRODUCTION]:${NC} 1\n"
        read -r build_type || return 1
    fi

    if [[ "$build_type" != "0" && "$build_type" != "1" ]]; then
        printf "${RED}Invalid build type '%s', expected 0 or 1.${NC}\n" "$build_type" >&2
        return 1
    fi

    printf "\n"

    # STEP 1 - Source the environment (also changes into the build directory)
    source "$HOME/poky/oe-init-build-env" "$build_dir" || return 1

    # STEP 2 - Password-less root login: development only, for debugging
    if [[ "$build_type" == "0" ]]; then
        export EXTRA_IMAGE_FEATURES="debug-tweaks"
        printf "${GREEN}[DEVELOPMENT]:${NC} selected for this build environment\n"
    else
        export EXTRA_IMAGE_FEATURES=""
        printf "${YELLOW}[PRODUCTION]:${NC} selected for this build environment\n"
    fi

    # Let BitBake read the variable from the shell environment
    if [[ " $BB_ENV_PASSTHROUGH_ADDITIONS " != *" EXTRA_IMAGE_FEATURES "* ]]; then
        export BB_ENV_PASSTHROUGH_ADDITIONS="$BB_ENV_PASSTHROUGH_ADDITIONS EXTRA_IMAGE_FEATURES"
    fi
}

_surveillance_setup "$1"
# Pass the function's status to the caller, then remove the function.
eval "unset -f _surveillance_setup; return $?"
