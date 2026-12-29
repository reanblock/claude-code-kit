#!/usr/bin/env bats

# Runs install.sh against a temporary HOME, with stub `claude` and `npm`
# commands that record their arguments. Nothing real is changed.

setup() {
    REPO="$BATS_TEST_DIRNAME/.."
    export HOME="$BATS_TEST_TMPDIR/home"
    export CALLS="$BATS_TEST_TMPDIR/calls"
    unset CLAUDE_DIR XDG_CONFIG_HOME
    mkdir -p "$HOME" "$BATS_TEST_TMPDIR/bin"
    touch "$CALLS"
    for tool in claude npm; do
        printf '#!/bin/bash\necho "%s $*" >> "$CALLS"\n' "$tool" > "$BATS_TEST_TMPDIR/bin/$tool"
        chmod +x "$BATS_TEST_TMPDIR/bin/$tool"
    done
    export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
    UV_TOML="$HOME/.config/uv/uv.toml"
}

@test "registers steampipe pinned to an exact version" {
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    grep -Eq '^claude mcp add --scope user steampipe -- npx -y @turbot/steampipe-mcp@[0-9]+\.[0-9]+\.[0-9]+ postgresql://' "$CALLS"
}

@test "installs the mandatory sandbox settings" {
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    jq -e '.sandbox | .enabled and .failIfUnavailable and .network.strictAllowlist
        and .allowUnsandboxedCommands == false' "$HOME/.claude/settings.json"
}

@test "sets the npm and uv waits when they are missing" {
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    grep -q '^npm config set min-release-age 7 --location=user$' "$CALLS"
    [ "$(head -1 "$UV_TOML")" = 'exclude-newer = "7 days"' ]
}

@test "keeps existing npm and uv waits" {
    echo 'min-release-age=14' > "$HOME/.npmrc"
    mkdir -p "$(dirname "$UV_TOML")"
    echo 'exclude-newer = "30 days"' > "$UV_TOML"
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    run grep -c '^npm config set' "$CALLS"
    [ "$output" = "0" ]
    [ "$(cat "$UV_TOML")" = 'exclude-newer = "30 days"' ]
}

@test "keeps other uv settings, with the wait before any table" {
    mkdir -p "$(dirname "$UV_TOML")"
    printf '[pip]\nstrict = true\n' > "$UV_TOML"
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    [ "$(cat "$UV_TOML")" = "$(printf 'exclude-newer = "7 days"\n[pip]\nstrict = true')" ]
}

@test "a custom CLAUDE_DIR leaves npm and uv config alone" {
    CLAUDE_DIR="$BATS_TEST_TMPDIR/custom" run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    [ ! -e "$UV_TOML" ]
    run grep -c '^npm ' "$CALLS"
    [ "$output" = "0" ]
}
