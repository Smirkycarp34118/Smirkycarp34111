#!/bin/bash
# only for gitpod
set -euo pipefail

if ! sudo apt-get update --fix-missing; then
  echo "ERROR: apt-get update failed" >&2
  exit 1
fi

if ! sudo apt-get install -y tmux dialog; then
  echo "ERROR: Failed to install required packages (tmux, dialog)" >&2
  exit 1
fi
