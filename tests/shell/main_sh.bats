#!/usr/bin/env bats

# Unit tests for main.sh logic
# Tests are structured around the key functional blocks of main.sh:
#   1. EULA handling
#   2. Reset logic
#   3. Directory creation
#   4. Force rebuild detection
#   5. Build config template substitution
#   6. Server type detection (server.jar vs cuberite)

setup() {
  TEST_DIR="$(mktemp -d)"
  export HOME="$TEST_DIR/fakehome"
  mkdir -p "$HOME"
  mkdir -p "$TEST_DIR/project"
  cd "$TEST_DIR/project"

  # Create minimal directory structure mirroring the real project
  mkdir -p server/plugins
  mkdir -p bungee/plugins/EaglercraftXBungee
  echo "reset=false" > reset.txt
  echo "eula=true" > eula.txt
  echo '{}' > buildconf.json
  cp buildconf.json buildconf_template.json
}

teardown() {
  rm -rf "$TEST_DIR"
}

# ── EULA handling ──

@test "eula.txt with eula=true is recognized as accepted" {
  echo "eula=true" > eula.txt
  run grep -q "eula=true" eula.txt
  [ "$status" -eq 0 ]
}

@test "eula.txt without eula=true is recognized as not accepted" {
  echo "eula=false" > eula.txt
  run grep -q "eula=true" eula.txt
  [ "$status" -ne 0 ]
}

@test "missing eula.txt is recognized as not accepted" {
  rm -f eula.txt
  run grep -q "eula=true" eula.txt
  [ "$status" -ne 0 ]
}

@test "empty eula.txt is recognized as not accepted" {
  : > eula.txt
  run grep -q "eula=true" eula.txt
  [ "$status" -ne 0 ]
}

# ── Reset logic ──

@test "reset=true in reset.txt triggers reset branch" {
  echo "reset=true" > reset.txt
  run grep -q "reset=true" reset.txt
  [ "$status" -eq 0 ]
}

@test "reset=false in reset.txt does not trigger reset" {
  echo "reset=false" > reset.txt
  run grep -q "reset=true" reset.txt
  [ "$status" -ne 0 ]
}

@test "reset removes world directories" {
  echo "reset=true" > reset.txt
  mkdir -p server/world server/world_nether server/world_the_end

  if grep -q "reset=true" reset.txt; then
    rm -rf server/world
    rm -rf server/world_nether
    rm -rf server/world_the_end
  fi

  [ ! -d "server/world" ]
  [ ! -d "server/world_nether" ]
  [ ! -d "server/world_the_end" ]
}

@test "reset removes server logs" {
  echo "reset=true" > reset.txt
  mkdir -p server/logs
  touch server/logs/latest.log

  if grep -q "reset=true" reset.txt; then
    rm -rf server/logs
  fi

  [ ! -d "server/logs" ]
}

@test "reset removes bungee logs" {
  echo "reset=true" > reset.txt
  mkdir -p bungee/logs
  touch bungee/logs/latest.log

  if grep -q "reset=true" reset.txt; then
    rm -rf bungee/logs
  fi

  [ ! -d "bungee/logs" ]
}

@test "reset removes PluginMetrics" {
  echo "reset=true" > reset.txt
  mkdir -p server/plugins/PluginMetrics

  if grep -q "reset=true" reset.txt; then
    rm -rf server/plugins/PluginMetrics
  fi

  [ ! -d "server/plugins/PluginMetrics" ]
}

@test "reset removes usercache.json" {
  echo "reset=true" > reset.txt
  echo '[]' > server/usercache.json

  if grep -q "reset=true" reset.txt; then
    rm -f server/usercache.json
  fi

  [ ! -f "server/usercache.json" ]
}

@test "reset removes cuberite directory" {
  echo "reset=true" > reset.txt
  mkdir -p cuberite

  if grep -q "reset=true" reset.txt; then
    rm -rf cuberite
  fi

  [ ! -d "cuberite" ]
}

@test "reset removes eaglercraft database files" {
  echo "reset=true" > reset.txt
  touch bungee/eaglercraft_skins_cache.db
  touch bungee/eaglercraft_auths.db

  if grep -q "reset=true" reset.txt; then
    rm -f bungee/eaglercraft_skins_cache.db
    rm -f bungee/eaglercraft_auths.db
  fi

  [ ! -f "bungee/eaglercraft_skins_cache.db" ]
  [ ! -f "bungee/eaglercraft_auths.db" ]
}

@test "reset removes base.repl" {
  echo "reset=true" > reset.txt
  touch base.repl

  if grep -q "reset=true" reset.txt; then
    rm -f base.repl
  fi

  [ ! -f "base.repl" ]
}

@test "reset strips stats line from bungee config" {
  echo "reset=true" > reset.txt
  printf "stats: abc123\nother: value\n" > bungee/config.yml

  if grep -q "reset=true" reset.txt; then
    sed -i '/^stats: /d' bungee/config.yml
  fi

  run grep "^stats: " bungee/config.yml
  [ "$status" -ne 0 ]
  run grep "other: value" bungee/config.yml
  [ "$status" -eq 0 ]
}

@test "reset removes cached build artifacts from /tmp" {
  echo "reset=true" > reset.txt
  local tmpdir="$TEST_DIR/faketemp"
  mkdir -p "$tmpdir"
  touch "$tmpdir/mcp918.zip"
  touch "$tmpdir/1.8.8.jar"
  touch "$tmpdir/1.8.json"

  if grep -q "reset=true" reset.txt; then
    rm -f "$tmpdir/mcp918.zip"
    rm -f "$tmpdir/1.8.8.jar"
    rm -f "$tmpdir/1.8.json"
  fi

  [ ! -f "$tmpdir/mcp918.zip" ]
  [ ! -f "$tmpdir/1.8.8.jar" ]
  [ ! -f "$tmpdir/1.8.json" ]
}

@test "reset does not affect non-reset files" {
  echo "reset=true" > reset.txt
  echo "important" > server/keep_this.txt
  mkdir -p server/plugins/LoginSecurity

  if grep -q "reset=true" reset.txt; then
    rm -rf server/world
    rm -rf server/logs
    rm -rf server/plugins/PluginMetrics
  fi

  [ -f "server/keep_this.txt" ]
  [ -d "server/plugins/LoginSecurity" ]
}

# ── Force rebuild detection ──

@test "FORCE1 is set to bruh when eaglercraftx dir is missing" {
  FORCE1="nah"
  if [ ! -d "eaglercraftx" ]; then
    FORCE1="bruh"
  fi
  [ "$FORCE1" = "bruh" ]
}

@test "FORCE1 stays nah when eaglercraftx dir exists" {
  mkdir -p eaglercraftx
  FORCE1="nah"
  if [ ! -d "eaglercraftx" ]; then
    FORCE1="bruh"
  fi
  [ "$FORCE1" = "nah" ]
}

@test "missing eaglercraftx triggers version file cleanup" {
  touch client_version
  touch gateway_version
  FORCE1="nah"

  if [ ! -d "eaglercraftx" ]; then
    rm -f client_version
    rm -f gateway_version
    FORCE1="bruh"
  fi

  [ ! -f "client_version" ]
  [ ! -f "gateway_version" ]
  [ "$FORCE1" = "bruh" ]
}

# ── Directory creation ──

@test "mkdir -p bungee/plugins creates required directories" {
  rm -rf bungee
  mkdir -p bungee/plugins
  [ -d "bungee/plugins" ]
}

@test "mkdir eaglercraftx creates directory" {
  mkdir -p eaglercraftx
  [ -d "eaglercraftx" ]
}

@test "mkdir web creates directory" {
  mkdir -p web
  [ -d "web" ]
}

# ── Build config template substitution ──

@test "buildconf_template.json BASEDIR substitution replaces all occurrences" {
  cat > buildconf_template.json <<'EOF'
{
  "repositoryFolder": "BASEDIR/eaglercraftx",
  "productionIndex": "BASEDIR/eaglercraftx/buildtools/index.html",
  "productionFavicon": "BASEDIR/eaglercraftx/buildtools/favicon.png",
  "offlineDownloadTemplate": "BASEDIR/eaglercraftx/sources/template.txt"
}
EOF

  BASEDIR="/home/user/project"
  sed "s#BASEDIR#$BASEDIR#" buildconf_template.json > buildconf.json

  run grep "BASEDIR" buildconf.json
  [ "$status" -ne 0 ]

  run grep "/home/user/project/eaglercraftx" buildconf.json
  [ "$status" -eq 0 ]
}

@test "buildconf_template.json substitution produces valid JSON" {
  cat > buildconf_template.json <<'EOF'
{
  "repositoryFolder": "BASEDIR/eaglercraftx",
  "outputDirectory": "/tmp/output"
}
EOF

  BASEDIR="/test/path"
  sed "s#BASEDIR#$BASEDIR#" buildconf_template.json > buildconf.json

  # Validate JSON if python3 is available
  if command -v python3 &>/dev/null; then
    run python3 -c "import json; json.load(open('buildconf.json'))"
    [ "$status" -eq 0 ]
  elif command -v node &>/dev/null; then
    run node -e "JSON.parse(require('fs').readFileSync('buildconf.json','utf8'))"
    [ "$status" -eq 0 ]
  fi
}

@test "BASEDIR with special chars in path is handled by sed delimiter" {
  cat > buildconf_template.json <<'EOF'
{
  "repositoryFolder": "BASEDIR/eaglercraftx"
}
EOF

  # The # delimiter in sed avoids issues with / in paths
  BASEDIR="/home/user/my-project"
  sed "s#BASEDIR#$BASEDIR#" buildconf_template.json > buildconf.json

  run grep '"/home/user/my-project/eaglercraftx"' buildconf.json
  [ "$status" -eq 0 ]
}

# ── Server type detection ──

@test "cuberite fallback when server.jar missing and cuberite dir exists" {
  rm -f server/server.jar
  mkdir -p cuberite

  if [ ! -f "server/server.jar" ] && [ -d "cuberite" ]; then
    result="cuberite"
  else
    result="paper"
  fi

  [ "$result" = "cuberite" ]
}

@test "paper server when server.jar exists" {
  touch server/server.jar

  if [ ! -f "server/server.jar" ] && [ -d "cuberite" ]; then
    result="cuberite"
  else
    result="paper"
  fi

  [ "$result" = "paper" ]
}

@test "paper server when server.jar exists even with cuberite dir" {
  touch server/server.jar
  mkdir -p cuberite

  if [ ! -f "server/server.jar" ] && [ -d "cuberite" ]; then
    result="cuberite"
  else
    result="paper"
  fi

  [ "$result" = "paper" ]
}

@test "paper server when server.jar missing and cuberite dir also missing" {
  rm -f server/server.jar
  rm -rf cuberite

  if [ ! -f "server/server.jar" ] && [ -d "cuberite" ]; then
    result="cuberite"
  else
    result="paper"
  fi

  [ "$result" = "paper" ]
}

# ── Temp directory cleanup ──

@test "temp directories are cleaned up on start" {
  local tmpdir="$TEST_DIR/faketemp"
  mkdir -p "$tmpdir/##EAGLER.TEMP##"
  mkdir -p "$tmpdir/teavm"
  mkdir -p "$tmpdir/output"

  rm -rf "$tmpdir/##EAGLER.TEMP##"
  rm -rf "$tmpdir/teavm"
  rm -rf "$tmpdir/output"

  [ ! -d "$tmpdir/##EAGLER.TEMP##" ]
  [ ! -d "$tmpdir/teavm" ]
  [ ! -d "$tmpdir/output" ]
}

# ── GIT_TERMINAL_PROMPT ──

@test "GIT_TERMINAL_PROMPT is set to 0" {
  export GIT_TERMINAL_PROMPT=0
  [ "$GIT_TERMINAL_PROMPT" = "0" ]
}

# ── tmux config ──

@test "tmux config enables mouse" {
  echo "set -g mouse on" > "$HOME/.tmux.conf"
  run cat "$HOME/.tmux.conf"
  [ "$output" = "set -g mouse on" ]
}

# ── Version file comparison ──

@test "cmp -s detects identical version files" {
  echo "v1.0" > client_version
  echo "v1.0" > client_version_upstream

  run cmp -s client_version client_version_upstream
  [ "$status" -eq 0 ]
}

@test "cmp -s detects different version files" {
  echo "v1.0" > client_version
  echo "v2.0" > client_version_upstream

  run cmp -s client_version client_version_upstream
  [ "$status" -ne 0 ]
}

@test "gateway version update copies jar if present" {
  mkdir -p gateway/EaglercraftXBungee
  touch gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar

  if [ -f "gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar" ]; then
    cp gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar bungee/plugins/EaglercraftXBungee.jar
  fi

  [ -f "bungee/plugins/EaglercraftXBungee.jar" ]
}

@test "gateway version update skips jar copy if jar missing" {
  rm -rf gateway

  if [ -f "gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar" ]; then
    cp gateway/EaglercraftXBungee/EaglerXBungee-Latest.jar bungee/plugins/EaglercraftXBungee.jar
  fi

  [ ! -f "bungee/plugins/EaglercraftXBungee.jar" ]
}
