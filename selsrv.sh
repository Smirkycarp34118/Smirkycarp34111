#!/bin/bash
set -euo pipefail

exit
SRV=$(dialog --menu "Choose a server software:\n(or cancel for no change)\nUse arrow keys and enter to select:" 12 40 3 1 "Paper 1.8.8 (recommended)" 2 "nPaper 1.7 (faster)" 3 "Cuberite (fastest)" --output-fd 1)

clear

case $SRV in
  1)
    echo "Switching to Paper 1.8.8..."
    rm -f /tmp/server.jar
    if ! cp misc/paper-1.8.8.jar /tmp/server.jar; then
      echo "ERROR: Failed to copy Paper 1.8.8 jar" >&2
      exit 1
    fi
    rm -f server/plugins/Carbon.jar
    rm -f server/plugins/Carbon-ProtocolLib.jar
    ;;

  2)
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
    ;;

  3)
    echo "Switching to Cuberite..."
    if [ ! -d "cuberite" ]; then
      mkdir cuberite
      rm -f /tmp/Cuberite.tar.gz
      if ! wget -O /tmp/Cuberite.tar.gz https://download.cuberite.org/linux-x86_64/Cuberite.tar.gz; then
        echo "ERROR: Failed to download Cuberite" >&2
        rm -f /tmp/Cuberite.tar.gz
        rmdir cuberite
        exit 1
      fi
      if ! tar -xvf /tmp/Cuberite.tar.gz -C ./cuberite; then
        echo "ERROR: Failed to extract Cuberite archive" >&2
        rm -f /tmp/Cuberite.tar.gz
        rm -rf cuberite
        exit 1
      fi
      echo "[Authentication]" > cuberite/settings.ini
      echo "Authenticate=0" >> cuberite/settings.ini
      echo "AllowBungeeCord=1" >> cuberite/settings.ini
      echo "OnlyAllowBungeeCord=1" >> cuberite/settings.ini
      echo "[WebAdmin]" > cuberite/webadmin.ini
      echo "Enabled=0" >> cuberite/webadmin.ini
      rm -f /tmp/Cuberite.tar.gz
    fi
    rm -f server/server.jar
    ;;

  *)
    echo "Not changing server software..."
    exit
    ;;
esac

if [ -f "/tmp/server.jar" ]; then
  rm -f server/server.jar
  mv /tmp/server.jar server/server.jar
fi
