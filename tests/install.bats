#!/usr/bin/env bats

# Runs install.sh against a temporary HOME, with stub `claude` and `npm`
# commands that record their arguments. Nothing real is changed.

setup() {
    REPO="$BATS_TEST_DIRNAME/.."
    export HOME="$BATS_TEST_TMPDIR/home"
    export CALLS="$BATS_TEST_TMPDIR/calls"
    unset CLAUDE_DIR
    mkdir -p "$HOME" "$BATS_TEST_TMPDIR/bin"
    touch "$CALLS"
    for tool in claude npm; do
        printf '#!/bin/bash\necho "%s $*" >> "$CALLS"\n' "$tool" > "$BATS_TEST_TMPDIR/bin/$tool"
        chmod +x "$BATS_TEST_TMPDIR/bin/$tool"
    done
    export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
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

@test "sets the npm wait when it is missing" {
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    grep -q '^npm config set min-release-age 7 --location=user$' "$CALLS"
}

@test "keeps an existing npm wait" {
    echo 'min-release-age=14' > "$HOME/.npmrc"
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    run grep -c '^npm config set' "$CALLS"
    [ "$output" = "0" ]
}

@test "does not set a uv wait" {
    run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    [ ! -e "$HOME/.config/uv/uv.toml" ]
    jq -e '.env | has("UV_EXCLUDE_NEWER") | not' "$HOME/.claude/settings.json"
}

@test "a custom CLAUDE_DIR leaves npm config alone" {
    CLAUDE_DIR="$BATS_TEST_TMPDIR/custom" run "$REPO/install.sh"
    [ "$status" -eq 0 ]
    run grep -c '^npm ' "$CALLS"
    [ "$output" = "0" ]
}
