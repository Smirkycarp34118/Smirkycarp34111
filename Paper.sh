#!/bin/bash
set -euo pipefail

echo "Switching to Paper 1.8.8..."
rm -f /tmp/server.jar
if ! cp misc/paper-1.8.8.jar /tmp/server.jar; then
  echo "ERROR: Failed to copy Paper 1.8.8 jar" >&2
  exit 1
fi
rm -f server/plugins/Carbon.jar
rm -f server/plugins/Carbon-ProtocolLib.jar
