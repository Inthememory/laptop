#!/usr/bin/env bash

# shellcheck disable=SC1091
source "$LAPTOP_HOME/lib/command/setup.sh"

_test_config_setup_run() (
  laptop_handler_call() { echo "$1"; }
  laptop_self_ensure_profile_updated() { echo "update"; }
  laptop_setup_steps() { echo "steps"; }
  laptop_self_command_touch() { echo "touch"; }
  laptop_command__setup_run
)

config_setup_file="$TEST_TMP_DIR/config-setup.ini"
printf 'bootstrap=yes\ndevcontainer=invalid\n' >"$config_setup_file"
_test_config_setup_from_ini() (
  unset LAPTOP_BOOTSTRAP
  export LAPTOP_USER_CONFIG_FILE="$config_setup_file"
  export LAPTOP_DEVCONTAINER=false
  _test_config_setup_run
)

assert "LAPTOP_BOOTSTRAP=1 LAPTOP_DEVCONTAINER=false _test_config_setup_run" "setup_bootstrap\nsetup_shell\ntouch"
assert "LAPTOP_BOOTSTRAP=0 LAPTOP_DEVCONTAINER=false _test_config_setup_run" "setup_bootstrap\nsetup_shell\nupdate\nsteps\ntouch"
assert "LAPTOP_BOOTSTRAP=yes LAPTOP_DEVCONTAINER=false _test_config_setup_run" "setup_bootstrap\nsetup_shell\ntouch"
assert "_test_config_setup_from_ini" "setup_bootstrap\nsetup_shell\nupdate\nsteps\ntouch"
assert "LAPTOP_BOOTSTRAP='' LAPTOP_DEVCONTAINER=false _test_config_setup_run" "setup_bootstrap\nsetup_shell\nupdate\nsteps\ntouch"
assert "LAPTOP_BOOTSTRAP=2 LAPTOP_DEVCONTAINER=false _test_config_setup_run" "setup_bootstrap\nsetup_shell\ntouch"
assert_raises "LAPTOP_BOOTSTRAP=maybe LAPTOP_DEVCONTAINER=false _test_config_setup_run" 2
assert_raises "LAPTOP_BOOTSTRAP=false LAPTOP_DEVCONTAINER=maybe _test_config_setup_run" 2
assert_raises "LAPTOP_BOOTSTRAP=2147483648 LAPTOP_DEVCONTAINER=false _test_config_setup_run" 2
assert "LAPTOP_BOOTSTRAP=maybe LAPTOP_DEVCONTAINER=false _test_config_setup_run 2>&1" "Invalid bool value for environment variable LAPTOP_BOOTSTRAP: maybe"
assert_raises "laptop_parse_value bool" 2
assert_raises "laptop_parse_value unsupported value test" 2

config_runtime_dir="$TEST_TMP_DIR/config-runtime"
config_runtime_empty_dir="$TEST_TMP_DIR/config-runtime-empty"
mkdir -p "$config_runtime_dir/laptop" "$config_runtime_empty_dir"
printf 'bootstrap=yes\ndevcontainer=invalid\n' >"$config_runtime_dir/laptop/config.ini"
# shellcheck disable=SC2016
config_runtime_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; printf "%s\n" "$LAPTOP_DEVCONTAINER"'
for config_runtime_shell in bash zsh; do
  config_detected="$(env -u LAPTOP_DEVCONTAINER XDG_CONFIG_HOME="$config_runtime_empty_dir" LAPTOP_SOURCE_ALL=false "$config_runtime_shell" -c "$config_runtime_probe")"
  assert "env -u LAPTOP_DEVCONTAINER XDG_CONFIG_HOME='$config_runtime_dir' LAPTOP_SOURCE_ALL=false '$config_runtime_shell' -c '$config_runtime_probe'" "$config_detected"
  assert "LAPTOP_DEVCONTAINER='' XDG_CONFIG_HOME='$config_runtime_dir' LAPTOP_SOURCE_ALL=false '$config_runtime_shell' -c '$config_runtime_probe'" "$config_detected"
  assert "LAPTOP_DEVCONTAINER=on XDG_CONFIG_HOME='$config_runtime_dir' LAPTOP_SOURCE_ALL=false '$config_runtime_shell' -c '$config_runtime_probe'" "true"
  assert "LAPTOP_DEVCONTAINER=off XDG_CONFIG_HOME='$config_runtime_dir' LAPTOP_SOURCE_ALL=false '$config_runtime_shell' -c '$config_runtime_probe'" "false"
  assert_raises "LAPTOP_DEVCONTAINER=invalid XDG_CONFIG_HOME='$config_runtime_dir' LAPTOP_SOURCE_ALL=false '$config_runtime_shell' -c '$config_runtime_probe'" 2
done

# The probes expand variables in the child Zsh, not in this test shell.
# shellcheck disable=SC2016
config_login_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; laptop_handler_call() { echo "$1"; }; source "$LAPTOP_HOME/profile/default/setup.d/01-configure-login.zsh"'
assert "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=0 zsh -c '$config_login_probe'" "login"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=1 zsh -c '$config_login_probe'" ""
assert "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=no zsh -c '$config_login_probe'" "login"
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=maybe zsh -c '$config_login_probe'" 2

# shellcheck disable=SC2016
config_core_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; laptop_package_ensure() { echo "$1"; }; source "$LAPTOP_HOME/profile/default/setup.d/00-configure-core.zsh"'
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=0 zsh -c '$config_core_probe' | grep -qx config:git-recommended" 0
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=1 zsh -c '$config_core_probe' | grep -qx config:git-recommended" 1
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=maybe zsh -c '$config_core_probe'" 2

# shellcheck disable=SC2016
config_others_probe='source "$LAPTOP_HOME/lib/init.sh" || exit $?; laptop_package_ensure() { echo "$1"; }; laptop_vscode_ensure_setting() { :; }; laptop_tool_manager() { echo mise; }; source "$LAPTOP_HOME/profile/default/setup.d/02-configure-others.zsh"'
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=0 zsh -c '$config_others_probe' | grep -qx pack:social" 0
assert "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=1 zsh -c '$config_others_probe'" ""
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_DEVCONTAINER=maybe zsh -c '$config_others_probe'" 2
