#!/usr/bin/env bash

config_cli_home="$TEST_TMP_DIR/config-cli-home"
mkdir -p "$config_cli_home/.config/laptop" "$TEST_TMP_DIR/config-cli-empty"
cat >"$config_cli_home/.config/laptop/config.ini" <<'EOF'
experimental=yes
bootstrap=on
setup_delay=3
EOF

_test_config_cli() (
  env -i \
    PATH="$PATH" \
    HOME="${TEST_CONFIG_CLI_HOME:-$config_cli_home}" \
    XDG_CONFIG_HOME="${TEST_CONFIG_CLI_HOME:-$config_cli_home}/.config" \
    LAPTOP_HOME="$LAPTOP_HOME" \
    LAPTOP_SOURCE_ALL=false \
    LAPTOP_PROFILE=default \
    LAPTOP_DEVCONTAINER="${TEST_CONFIG_CLI_DEVCONTAINER:-false}" \
    LAPTOP_EXPERIMENTAL="${TEST_CONFIG_CLI_EXPERIMENTAL:-}" \
    LAPTOP_BOOTSTRAP="${TEST_CONFIG_CLI_BOOTSTRAP:-}" \
    LAPTOP_SETUP_DELAY="${TEST_CONFIG_CLI_SETUP_DELAY:-}" \
    MANPAGER=cat \
    PAGER=cat \
    "$LAPTOP_HOME/bin/laptop" "$@"
)

assert "_test_config_cli config get experimental" "true"
assert "TEST_CONFIG_CLI_EXPERIMENTAL=off _test_config_cli config get experimental" "false"
assert "_test_config_cli config get bootstrap" "true"
assert "_test_config_cli config get setup_delay" "3"
assert "TEST_CONFIG_CLI_SETUP_DELAY=2k _test_config_cli config get setup_delay" "2048"
assert "_test_config_cli config get devcontainer" "false"
assert "TEST_CONFIG_CLI_DEVCONTAINER=yes _test_config_cli config get devcontainer" "true"
assert "_test_config_cli config get profile" "default"
assert "_test_config_cli config list" "profile=default\nexperimental=true\nbootstrap=true\ndevcontainer=false\nsetup_delay=3\nupgrade_delay=7\ncleanup_delay=30\nuptime_delay=30"
assert "_test_config_cli config view" "experimental=yes\nbootstrap=on\nsetup_delay=3"
assert "TEST_CONFIG_CLI_HOME='$TEST_TMP_DIR/config-cli-empty' _test_config_cli config get experimental" "false"
assert "TEST_CONFIG_CLI_HOME='$TEST_TMP_DIR/config-cli-empty' _test_config_cli config list" "profile=default\nexperimental=false\nbootstrap=false\ndevcontainer=false\nsetup_delay=2\nupgrade_delay=7\ncleanup_delay=30\nuptime_delay=30"
assert_raises "_test_config_cli config get missing" 2
assert_raises "_test_config_cli config get" 2
assert_raises "_test_config_cli config get experimental extra" 2
assert_raises "_test_config_cli config list extra" 2
assert_raises "TEST_CONFIG_CLI_BOOTSTRAP=invalid _test_config_cli config get bootstrap" 2
assert_raises "TEST_CONFIG_CLI_BOOTSTRAP=invalid _test_config_cli config list" 2
assert_raises "TEST_CONFIG_CLI_SETUP_DELAY=-1 _test_config_cli config get setup_delay" 1
assert_raises "TEST_CONFIG_CLI_SETUP_DELAY=-1 _test_config_cli config list" 1
assert_raises "TEST_CONFIG_CLI_SETUP_DELAY=-1 _test_config_cli config list 2>&1 | grep -q 'Invalid delay value'" 0
assert_raises "_test_config_cli help config | grep -q 'Print the effective value'" 0
