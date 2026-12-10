#!/usr/bin/env bash

assert "env -u LAPTOP_EXPERIMENTAL bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "LAPTOP_EXPERIMENTAL=yes bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; bash -c '\\''echo \"\$LAPTOP_EXPERIMENTAL\"'\\'''" "true"
assert "LAPTOP_EXPERIMENTAL=off bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "env -u LAPTOP_EXPERIMENTAL zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "LAPTOP_EXPERIMENTAL=1 zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "true"
assert "env -u LAPTOP_EXPERIMENTAL bash -c 'LAPTOP_EXPERIMENTAL=yes; source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "true"
assert_raises "LAPTOP_EXPERIMENTAL=maybe bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"'" 2

# shellcheck disable=SC2016
printf 'laptop_require "laptop_self_config_get"\nlaptop_require "laptop_is_true"\nvalue="$(laptop_self_config_get experimental --type=bool --default=false)" || return $?\nif laptop_is_true "$value"; then echo enabled; else echo disabled; fi\n' >"$TEST_TMP_DIR/experimental-step.zsh"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=on laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "enabled"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=no laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "disabled"
