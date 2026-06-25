#!/bin/bash
set -euo pipefail

echo "Switching to nPaper 1.7..."
rm -f /tmp/server.jar
if ! cp misc/npaper-1.7.jar /tmp/server.jar; then
  echo "ERROR: Failed to copy nPaper 1.7 jar" >&2
  exit 1
fi
if ! cp misc/Carbon.jar server/plugins/Carbon.jar; then
  echo "ERROR: Failed to copy Carbon.jar" >&2
  exit 1
fi
if ! cp misc/Carbon-ProtocolLib.jar server/plugins/Carbon-ProtocolLib.jar; then
  echo "ERROR: Failed to copy Carbon-ProtocolLib.jar" >&2
  exit 1
fi
