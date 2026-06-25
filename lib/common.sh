#!/bin/bash
# Shared utility functions for EaglercraftX server management

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Download a file only if it doesn't already exist
download_if_missing() {
  local dest="$1"
  local url="$2"
  if [ ! -f "$dest" ]; then
    wget -O "$dest" "$url"
  fi
}

# Remove temporary build artifacts
cleanup_temp_files() {
  rm -rf /tmp/##EAGLER.TEMP##
  rm -rf /tmp/teavm
  rm -rf /tmp/output
}

# Switch server to Paper 1.8.8
switch_to_paper() {
  echo "Switching to Paper 1.8.8..."
  rm -f /tmp/server.jar
  cp misc/paper-1.8.8.jar /tmp/server.jar
  rm -f server/plugins/Carbon.jar
  rm -f server/plugins/Carbon-ProtocolLib.jar
}

# Switch server to nPaper 1.7
switch_to_npaper() {
  echo "Switching to nPaper 1.7..."
  rm -f /tmp/server.jar
  cp misc/npaper-1.7.jar /tmp/server.jar
  cp misc/Carbon.jar server/plugins/Carbon.jar
  cp misc/Carbon-ProtocolLib.jar server/plugins/Carbon-ProtocolLib.jar
}

# Switch server to Cuberite
switch_to_cuberite() {
  echo "Switching to Cuberite..."
  if [ ! -d "cuberite" ]; then
    mkdir cuberite
    rm -f /tmp/Cuberite.tar.gz
    wget -O /tmp/Cuberite.tar.gz https://download.cuberite.org/linux-x86_64/Cuberite.tar.gz
    tar -xvf /tmp/Cuberite.tar.gz -C ./cuberite
    echo "[Authentication]" > cuberite/settings.ini
    echo "Authenticate=0" >> cuberite/settings.ini
    echo "AllowBungeeCord=1" >> cuberite/settings.ini
    echo "OnlyAllowBungeeCord=1" >> cuberite/settings.ini
    echo "[WebAdmin]" > cuberite/webadmin.ini
    echo "Enabled=0" >> cuberite/webadmin.ini
    rm -f /tmp/Cuberite.tar.gz
  fi
  rm -f server/server.jar
}
