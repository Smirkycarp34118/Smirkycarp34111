#!/bin/bash
# ~~~ EaglercraftX Server
# ~~~ >> smashed together once again by ayunami2000
# ~~~ >> modified by WinRAR

set -euo pipefail

unset DISPLAY

echo "set -g mouse on" > ~/.tmux.conf

tmux kill-session -t server 2>/dev/null || true
tmux kill-session -t placeholder 2>/dev/null || true

BASEDIR="$PWD"

FORCE1="nah"

JAVA11="$(command -v javac || true)"
JAVA11="${JAVA11%?}"
if [ -z "$JAVA11" ]; then
  echo "WARNING: javac not found, client compilation will be skipped" >&2
fi

export GIT_TERMINAL_PROMPT=0

if [ ! -d "eaglercraftx" ]; then
  rm -f client_version
  rm -f gateway_version
  FORCE1="bruh"
fi

if ! grep -q "eula=true" "eula.txt" 2>/dev/null; then
  rm -f eula.txt
  if ! java -jar LicensePrompt.jar; then
    echo "ERROR: Failed to run LicensePrompt.jar" >&2
    exit 1
  fi
  echo "eula=true" > eula.txt
fi
# ~~~

# reset stuff
if grep -q "reset=true" "reset.txt" 2>/dev/null; then
  rm -f base.repl
  rm -rf server/world
  rm -rf server/world_nether
  rm -rf server/world_the_end
  rm -rf server/logs
  rm -rf server/plugins/PluginMetrics
  rm -f server/usercache.json
  rm -rf cuberite
  rm -rf bungee/logs
  rm -f bungee/eaglercraft_skins_cache.db
  rm -f bungee/eaglercraft_auths.db
  sed -i '/^stats: /d' bungee/config.yml
  sed -i "s/^server_uuid: .*\$/server_uuid: $(cat /proc/sys/kernel/random/uuid)/" bungee/plugins/EaglercraftXBungee/settings.yml
  rm -f /tmp/mcp918.zip
  rm -f /tmp/1.8.8.jar
  rm -f /tmp/1.8.json
  chmod +x selsrv.sh
  ./selsrv.sh
fi

rm -rf /tmp/##EAGLER.TEMP##
rm -rf /tmp/teavm
rm -rf /tmp/output

mkdir -p bungee/plugins
mkdir -p eaglercraftx
mkdir -p web

cd eaglercraftx
if git remote update 2>/dev/null; then
  LOCALHASH=$(git rev-parse @{0} 2>/dev/null || echo "none")
  REMOTEHASH=$(git rev-parse @{u} 2>/dev/null || echo "unknown")
else
  LOCALHASH="none"
  REMOTEHASH="unknown"
fi
if [ "$LOCALHASH" != "$REMOTEHASH" ] || [ "$FORCE1" == "bruh" ]; then
  cd ..
  rm -rf eaglercraftx
  if ! git clone https://github.com/WINRARisyou/EaglercraftX eaglercraftx --depth 1; then
    echo "ERROR: Failed to clone EaglercraftX repository" >&2
    mkdir -p eaglercraftx
  fi
  cd eaglercraftx
fi
if [ -f "client_version" ] && [ -f "gateway_version" ]; then
  if ! cmp -s "../client_version" "client_version"; then
    rm -f ../client_version
    cp client_version ../client_version
    rm -f ../buildconf.json
    sed "s#BASEDIR#$BASEDIR#" ../buildconf_template.json > ../buildconf.json
    if [ ! -f /tmp/mcp918.zip ]; then
      if ! wget -O /tmp/mcp918.zip http://www.modcoderpack.com/files/mcp918.zip; then
        echo "ERROR: Failed to download mcp918.zip" >&2
        rm -f /tmp/mcp918.zip
      fi
    fi
    if [ ! -f /tmp/1.8.8.jar ]; then
      if ! wget -O /tmp/1.8.8.jar https://launcher.mojang.com/v1/objects/0983f08be6a4e624f5d85689d1aca869ed99c738/client.jar; then
        echo "ERROR: Failed to download 1.8.8.jar" >&2
        rm -f /tmp/1.8.8.jar
      fi
    fi
    if [ ! -f /tmp/1.8.json ]; then
      if ! wget -O /tmp/1.8.json https://launchermeta.mojang.com/v1/packages/f6ad102bcaa53b1a58358f16e376d548d44933ec/1.8.json; then
        echo "ERROR: Failed to download 1.8.json" >&2
        rm -f /tmp/1.8.json
      fi
    fi
    cd ..
    tmux new -d -s placeholder "java -Xmx128M PlaceHTTPer 8080 Compiling the latest client.... Please wait!"
    cd eaglercraftx
    retVal=0
    "$JAVA11" -Xmx512M -cp "buildtools/BuildTools.jar" net.lax1dude.eaglercraft.v1_8.buildtools.gui.headless.CompileLatestClientHeadless -y ../buildconf.json || retVal=$?
    tmux kill-session -t placeholder 2>/dev/null || true
    if [ $retVal -ne 0 ]; then
      echo "WARNING: Client compilation failed (exit code $retVal)" >&2
    fi
    rm -rf /tmp/##EAGLER.TEMP##
    rm -rf /tmp/teavm
    if [ $retVal -eq 0 ]; then
      cp -r /tmp/output/* ../web/
    fi
    rm -rf /tmp/output
  fi
  if ! cmp -s "../gateway_version" "gateway_version"; then
    rm -f ../gateway_version
    cp gateway_version ../gateway_version
    if [ -f "gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar" ]; then
      rm -f ../bungee/plugins/EaglercraftXBungee.jar
      if ! cp gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar ../bungee/plugins/EaglercraftXBungee.jar; then
        echo "ERROR: Failed to copy EaglercraftXBungee jar" >&2
      fi
    fi
  fi
fi

# update waterfall!!
cd ../bungee
rm -f bungee-new.jar
WF_VERSION=$(curl -sf "https://papermc.io/api/v2/projects/waterfall" | jq -r ".version_groups[-1]" 2>/dev/null) || true
if [ -z "$WF_VERSION" ] || [ "$WF_VERSION" = "null" ]; then
  echo "WARNING: Could not fetch Waterfall version info, skipping update" >&2
else
  WF_BUILDS=$(curl -sf "https://papermc.io/api/v2/projects/waterfall/versions/$WF_VERSION/builds" 2>/dev/null) || true
  if [ -z "$WF_BUILDS" ]; then
    echo "WARNING: Could not fetch Waterfall builds, skipping update" >&2
  else
    WF_SHA256=$(echo "$WF_BUILDS" | jq -r ".builds[-1].downloads.application.sha256" 2>/dev/null) || true
    if [ -n "$WF_SHA256" ] && [ "$WF_SHA256" != "null" ]; then
      if ! echo "$WF_SHA256 bungee.jar" | sha256sum --check 2>/dev/null; then
        DOWNLOAD_URL=$(echo "$WF_BUILDS" | jq -r ".builds[-1]|\"https://papermc.io/api/v2/projects/waterfall/versions/$WF_VERSION/builds/\"+(.build|tostring)+\"/downloads/\"+.downloads.application.name" 2>/dev/null) || true
        if [ -n "$DOWNLOAD_URL" ] && [ "$DOWNLOAD_URL" != "null" ]; then
          if wget -O bungee-new.jar "$DOWNLOAD_URL"; then
            rm -f bungee.jar
            mv bungee-new.jar bungee.jar
          else
            echo "WARNING: Failed to download new Waterfall build" >&2
            rm -f bungee-new.jar
          fi
        fi
      fi
    fi
  fi
fi
cd ..

# run it!!
cd bungee
tmux new -d -s server "java -Xmx128M -jar bungee.jar; tmux kill-session -t server"
cd ../server
if [ ! -f "server.jar" ] && [ -d "../cuberite" ]; then
  cd ../cuberite
  tmux splitw -t server -v "BIND_ADDR=127.0.0.1 LD_PRELOAD=../bindmod.so ./Cuberite; tmux kill-session -t server"
else
  tmux splitw -t server -v "java -Djline.terminal=jline.UnsupportedTerminal -Xmx512M -jar server.jar nogui; tmux kill-session -t server"
fi
cd ..
while tmux has-session -t server 2>/dev/null; do
  tmux a -t server || true
done

echo 'you might need to agree to the EULA in the server folder'
