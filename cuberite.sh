#!/bin/bash
set -euo pipefail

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
