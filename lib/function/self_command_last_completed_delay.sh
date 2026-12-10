#!/usr/bin/env bash

laptop_require "laptop_self_config_get"

# Get the last completed timeout of the command
# (e.g., the max delay allowed before the command is considered overdue)
#
# Usage:
#   laptop_self_command_last_completed_delay <command> [<default_delay>]
#
laptop_self_command_last_completed_delay() {
  local command="$1"
  local default_delay="$2"
  local config_key="${command}_delay"
  local delay
  delay="$(laptop_self_config_get "$config_key" --type=int --default="$default_delay")" ||
    laptop_die "Invalid delay value for command '$command'. Must be a non-negative integer."

  if [[ ! "$delay" =~ ^[0-9]+$ ]]; then
    laptop_die "Invalid delay value for command '$command': '$delay'. Must be a non-negative integer."
  fi

  echo "$delay"
}


