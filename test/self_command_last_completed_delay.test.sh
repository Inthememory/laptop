#!/usr/bin/env bash

TEST_DELAY_CONFIG_DIR="$(mktemp -d)"
TEST_DELAY_CONFIG_FILE="$TEST_DELAY_CONFIG_DIR/config.ini"
printf '[.anon]\ncommand_with_config_delay=11\n' >"$TEST_DELAY_CONFIG_FILE"
export LAPTOP_USER_CONFIG_FILE="$TEST_DELAY_CONFIG_FILE"

# From config
assert "laptop_self_command_last_completed_delay command_with_config 7" "11"

# From default
assert "laptop_self_command_last_completed_delay command_without_config 7" "7"

# Allowed environment override
assert "LAPTOP_UPGRADE_DELAY=5 laptop_self_command_last_completed_delay upgrade 7" "5"

# Unlisted environment variables do not override the config
assert "LAPTOP_COMMAND_WITH_CONFIG_DELAY=5 laptop_self_command_last_completed_delay command_with_config 7" "11"

# Invalid delay value
assert_raises "LAPTOP_UPGRADE_DELAY=abc laptop_self_command_last_completed_delay upgrade 7" "1"


