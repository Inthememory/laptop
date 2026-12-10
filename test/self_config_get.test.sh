#!/usr/bin/env bash

TEST_SELF_CONFIG_FILE="$TEST_TMP_DIR/self-config.ini"
export TEST_SELF_CONFIG_FILE
cat >"$TEST_SELF_CONFIG_FILE" <<'EOF'
[.anon]
test_setting = from-ini
test_empty =
experimental = on
devcontainer = off
setup_delay = 4
bootstrap = yes
[tools]
channel = beta
EOF

_test_self_config_get() (
  LAPTOP_USER_CONFIG_FILE="$TEST_SELF_CONFIG_FILE"
  laptop_self_config_get "$@"
)

unset LAPTOP_TEST_SETTING LAPTOP_TEST_EMPTY LAPTOP_MISSING_SETTING
assert "_test_self_config_get test_setting" "from-ini"
assert "LAPTOP_TEST_SETTING=from-env _test_self_config_get test_setting" "from-ini"
assert "LAPTOP_TEST_SETTING='' _test_self_config_get test_setting" "from-ini"
assert "_test_self_config_get missing_setting --default=fallback" "fallback"
assert "LAPTOP_MISSING_SETTING=from-env _test_self_config_get missing_setting --default=fallback" "fallback"
assert "_test_self_config_get home --default=fallback" "fallback"
assert "_test_self_config_get test_empty --default=fallback" ""
assert "_test_self_config_get tools.channel" "beta"
assert "LAPTOP_TOOLS_CHANNEL=stable _test_self_config_get tools.channel" "beta"
assert_raises "_test_self_config_get missing_setting" 1
assert_raises "LAPTOP_MISSING_SETTING=from-env _test_self_config_get missing_setting" 1
assert "LAPTOP_PROFILE=from-env _test_self_config_get profile" "from-env"
assert "LAPTOP_EXPERIMENTAL=from-env _test_self_config_get experimental" "from-env"
assert "LAPTOP_BOOTSTRAP=from-env _test_self_config_get bootstrap" "from-env"
assert "LAPTOP_DEVCONTAINER=from-env _test_self_config_get devcontainer" "from-env"
assert "LAPTOP_SETUP_DELAY=from-env _test_self_config_get setup_delay" "from-env"
assert "LAPTOP_UPGRADE_DELAY=from-env _test_self_config_get upgrade_delay" "from-env"
assert "LAPTOP_CLEANUP_DELAY=from-env _test_self_config_get cleanup_delay" "from-env"
assert "LAPTOP_UPTIME_DELAY=from-env _test_self_config_get uptime_delay" "from-env"
assert "LAPTOP_EXPERIMENTAL=YeS _test_self_config_get experimental --type=bool" "true"
assert "LAPTOP_EXPERIMENTAL='' _test_self_config_get experimental --type=bool" "true"
assert "LAPTOP_EXPERIMENTAL=off _test_self_config_get experimental --type=bool" "false"
assert_raises "LAPTOP_EXPERIMENTAL=off _test_self_config_get experimental --type=bool" 0
assert "LAPTOP_EXPERIMENTAL=2 _test_self_config_get experimental --type=bool" "true"
assert "LAPTOP_EXPERIMENTAL=-1 _test_self_config_get experimental --type=bool" "true"
assert "LAPTOP_EXPERIMENTAL=0 _test_self_config_get experimental --type=bool" "false"
assert "LAPTOP_EXPERIMENTAL=-2147483648 _test_self_config_get experimental --type=bool" "true"
assert "_test_self_config_get test_empty --type=bool" "false"
assert "LAPTOP_SETUP_DELAY=2k _test_self_config_get setup_delay --type=int" "2048"
assert "LAPTOP_SETUP_DELAY=-2 _test_self_config_get setup_delay --type=int" "-2"
assert "LAPTOP_SETUP_DELAY=010 _test_self_config_get setup_delay --type=int" "8"
assert "LAPTOP_SETUP_DELAY=0x10 _test_self_config_get setup_delay --type=int" "16"
assert "LAPTOP_SETUP_DELAY=9223372036854775807 _test_self_config_get setup_delay --type=int" "9223372036854775807"
assert "LAPTOP_SETUP_DELAY=-9223372036854775808 _test_self_config_get setup_delay --type=int" "-9223372036854775808"
assert_raises "LAPTOP_EXPERIMENTAL=maybe _test_self_config_get experimental --type=bool" 2
assert_raises "LAPTOP_EXPERIMENTAL=2147483648 _test_self_config_get experimental --type=bool" 2
assert_raises "LAPTOP_SETUP_DELAY=1.5 _test_self_config_get setup_delay --type=int" 2
assert_raises "LAPTOP_SETUP_DELAY=9223372036854775808 _test_self_config_get setup_delay --type=int" 2
assert_raises "_test_self_config_get test_setting --type=unsupported" 2
assert_raises "_test_self_config_get 'bad key'" 2

# shellcheck disable=SC2016
config_zsh_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; LAPTOP_USER_CONFIG_FILE="$TEST_SELF_CONFIG_FILE"; unset LAPTOP_TEST_SETTING; laptop_self_config_get test_setting'
assert "LAPTOP_SOURCE_ALL=false zsh -c '$config_zsh_probe'" "from-ini"
# shellcheck disable=SC2016
config_zsh_section_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; LAPTOP_USER_CONFIG_FILE="$TEST_SELF_CONFIG_FILE"; laptop_self_config_get tools.channel'
assert "LAPTOP_SOURCE_ALL=false zsh -c '$config_zsh_section_probe'" "beta"

_test_setup_profile_persist() (
  # shellcheck disable=SC2034,SC2329
  LAPTOP_USER_CONFIG_FILE="$TEST_SELF_CONFIG_FILE"
  # shellcheck disable=SC2034
  LAPTOP_PROFILE=selected
  # shellcheck disable=SC2329
  laptop_self_config_ensure() { printf '%s=%s\n' "$1" "$2"; }
  laptop_setup_default_profile
)
assert "_test_setup_profile_persist" "profile=selected"

config_init_dir="$TEST_TMP_DIR/self-config-init"
mkdir -p "$config_init_dir/laptop"
cp "$TEST_SELF_CONFIG_FILE" "$config_init_dir/laptop/config.ini"
# shellcheck disable=SC2016
config_init_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; printf "%s|%s|%s|" "$LAPTOP_EXPERIMENTAL" "$LAPTOP_DEVCONTAINER" "$LAPTOP_SETUP_DELAY"; laptop_self_config_get bootstrap --type=bool --default=false'
assert "env -u LAPTOP_EXPERIMENTAL -u LAPTOP_DEVCONTAINER -u LAPTOP_SETUP_DELAY -u LAPTOP_BOOTSTRAP XDG_CONFIG_HOME='$config_init_dir' LAPTOP_SOURCE_ALL=false bash -c '$config_init_probe'" "true|false|4|true"
assert "env -u LAPTOP_EXPERIMENTAL -u LAPTOP_DEVCONTAINER -u LAPTOP_SETUP_DELAY -u LAPTOP_BOOTSTRAP XDG_CONFIG_HOME='$config_init_dir' LAPTOP_SOURCE_ALL=false zsh -c '$config_init_probe'" "true|false|4|true"
assert "env -u LAPTOP_DEVCONTAINER -u LAPTOP_SETUP_DELAY -u LAPTOP_BOOTSTRAP LAPTOP_EXPERIMENTAL=off XDG_CONFIG_HOME='$config_init_dir' LAPTOP_SOURCE_ALL=false bash -c '$config_init_probe'" "false|false|4|true"
