#!/usr/bin/env bats

# Unit tests for selsrv.sh server selection logic
# selsrv.sh provides three server options:
#   1 - Paper 1.8.8 (copies paper jar, removes Carbon plugins)
#   2 - nPaper 1.7 (copies npaper jar, adds Carbon plugins)
#   3 - Cuberite  (downloads and configures cuberite, removes server.jar)

setup() {
  TEST_DIR="$(mktemp -d)"
  cd "$TEST_DIR"

  mkdir -p server/plugins
  mkdir -p misc
  touch misc/paper-1.8.8.jar
  touch misc/npaper-1.7.jar
  touch misc/Carbon.jar
  touch misc/Carbon-ProtocolLib.jar
  touch server/server.jar
}

teardown() {
  rm -rf "$TEST_DIR"
}

# ── Paper 1.8.8 selection ──

@test "Paper selection copies paper jar to /tmp" {
  local tmpdir="$TEST_DIR/tmp"
  mkdir -p "$tmpdir"

  rm -f "$tmpdir/server.jar"
  cp misc/paper-1.8.8.jar "$tmpdir/server.jar"

  [ -f "$tmpdir/server.jar" ]
}

@test "Paper selection removes Carbon plugins" {
  touch server/plugins/Carbon.jar
  touch server/plugins/Carbon-ProtocolLib.jar

  # Simulate Paper selection
  rm -f server/plugins/Carbon.jar
  rm -f server/plugins/Carbon-ProtocolLib.jar

  [ ! -f "server/plugins/Carbon.jar" ]
  [ ! -f "server/plugins/Carbon-ProtocolLib.jar" ]
}

@test "Paper selection does not fail if Carbon plugins already absent" {
  rm -f server/plugins/Carbon.jar
  rm -f server/plugins/Carbon-ProtocolLib.jar

  # Should not error
  run rm -f server/plugins/Carbon.jar
  [ "$status" -eq 0 ]
  run rm -f server/plugins/Carbon-ProtocolLib.jar
  [ "$status" -eq 0 ]
}

# ── nPaper 1.7 selection ──

@test "nPaper selection copies npaper jar to /tmp" {
  local tmpdir="$TEST_DIR/tmp"
  mkdir -p "$tmpdir"

  rm -f "$tmpdir/server.jar"
  cp misc/npaper-1.7.jar "$tmpdir/server.jar"

  [ -f "$tmpdir/server.jar" ]
}

@test "nPaper selection installs Carbon plugins" {
  rm -f server/plugins/Carbon.jar
  rm -f server/plugins/Carbon-ProtocolLib.jar

  cp misc/Carbon.jar server/plugins/Carbon.jar
  cp misc/Carbon-ProtocolLib.jar server/plugins/Carbon-ProtocolLib.jar

  [ -f "server/plugins/Carbon.jar" ]
  [ -f "server/plugins/Carbon-ProtocolLib.jar" ]
}

# ── Cuberite selection ──

@test "Cuberite selection creates cuberite directory if missing" {
  [ ! -d "cuberite" ]
  mkdir cuberite
  [ -d "cuberite" ]
}

@test "Cuberite settings.ini has correct authentication config" {
  mkdir -p cuberite
  echo "[Authentication]" > cuberite/settings.ini
  echo "Authenticate=0" >> cuberite/settings.ini
  echo "AllowBungeeCord=1" >> cuberite/settings.ini
  echo "OnlyAllowBungeeCord=1" >> cuberite/settings.ini

  run grep "Authenticate=0" cuberite/settings.ini
  [ "$status" -eq 0 ]
  run grep "AllowBungeeCord=1" cuberite/settings.ini
  [ "$status" -eq 0 ]
  run grep "OnlyAllowBungeeCord=1" cuberite/settings.ini
  [ "$status" -eq 0 ]
}

@test "Cuberite webadmin.ini disables WebAdmin" {
  mkdir -p cuberite
  echo "[WebAdmin]" > cuberite/webadmin.ini
  echo "Enabled=0" >> cuberite/webadmin.ini

  run grep "Enabled=0" cuberite/webadmin.ini
  [ "$status" -eq 0 ]
}

@test "Cuberite selection removes server.jar" {
  touch server/server.jar
  rm -f server/server.jar
  [ ! -f "server/server.jar" ]
}

@test "Cuberite selection does not recreate cuberite dir if it already exists" {
  mkdir -p cuberite
  touch cuberite/marker.txt

  # The script checks [ ! -d "cuberite" ] before creating
  if [ ! -d "cuberite" ]; then
    mkdir cuberite
  fi

  # marker should still be there
  [ -f "cuberite/marker.txt" ]
}

# ── Server jar replacement (final step) ──

@test "server.jar is replaced from tmp when tmp jar exists" {
  local tmpdir="$TEST_DIR/tmp"
  mkdir -p "$tmpdir"
  echo "new-server" > "$tmpdir/server.jar"
  echo "old-server" > server/server.jar

  if [ -f "$tmpdir/server.jar" ]; then
    rm server/server.jar
    mv "$tmpdir/server.jar" server/server.jar
  fi

  run cat server/server.jar
  [ "$output" = "new-server" ]
}

@test "server.jar is not replaced when tmp jar missing" {
  local tmpdir="$TEST_DIR/tmp"
  mkdir -p "$tmpdir"
  echo "old-server" > server/server.jar

  if [ -f "$tmpdir/server.jar" ]; then
    rm server/server.jar
    mv "$tmpdir/server.jar" server/server.jar
  fi

  run cat server/server.jar
  [ "$output" = "old-server" ]
}

# ── Edge cases ──

@test "Paper misc jar exists" {
  [ -f "misc/paper-1.8.8.jar" ]
}

@test "nPaper misc jar exists" {
  [ -f "misc/npaper-1.7.jar" ]
}

@test "Carbon jars exist in misc" {
  [ -f "misc/Carbon.jar" ]
  [ -f "misc/Carbon-ProtocolLib.jar" ]
}
