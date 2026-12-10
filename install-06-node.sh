#!/usr/bin/env bash

# zemlekop: users-managed

set -euo pipefail

THIS_SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")

source "$THIS_SCRIPT_DIR/.env"

brew install --yes fnm

fnm install "$NODE_VERSION"
