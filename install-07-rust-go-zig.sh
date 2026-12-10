#!/usr/bin/env bash

# zemlekop: users-managed

set -euo pipefail

brew install --yes go rustup zig

rustup default stable
rustup update
