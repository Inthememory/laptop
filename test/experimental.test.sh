#!/usr/bin/env bash

laptop_require "laptop_experimental_enabled"

assert_raises "LAPTOP_EXPERIMENTAL=true laptop_experimental_enabled" 0
assert_raises "LAPTOP_EXPERIMENTAL=TRUE laptop_experimental_enabled" 0
assert_raises "LAPTOP_EXPERIMENTAL=1 laptop_experimental_enabled" 0
assert_raises "LAPTOP_EXPERIMENTAL=false laptop_experimental_enabled" 1
assert_raises "LAPTOP_EXPERIMENTAL=0 laptop_experimental_enabled" 1
assert_raises "LAPTOP_EXPERIMENTAL='' laptop_experimental_enabled" 1
assert_raises "unset LAPTOP_EXPERIMENTAL; laptop_experimental_enabled" 1
assert_raises "LAPTOP_EXPERIMENTAL=yes laptop_experimental_enabled" 2
assert "LAPTOP_EXPERIMENTAL=yes laptop_experimental_enabled 2>&1" "Invalid boolean value: yes"

assert "env -u LAPTOP_EXPERIMENTAL bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "LAPTOP_EXPERIMENTAL=true bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; bash -c '\\''echo \"\$LAPTOP_EXPERIMENTAL\"'\\'''" "true"
assert "LAPTOP_EXPERIMENTAL=false bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "env -u LAPTOP_EXPERIMENTAL zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "LAPTOP_EXPERIMENTAL=true zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "true"

printf 'laptop_require "laptop_experimental_enabled"\nif laptop_experimental_enabled; then echo enabled; else case $? in 1) echo disabled ;; *) exit 2 ;; esac; fi\n' >"$TEST_TMP_DIR/experimental-step.zsh"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=true laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "enabled"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=false laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "disabled"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=1 laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "enabled"
assert_raises "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=yes laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" 2
