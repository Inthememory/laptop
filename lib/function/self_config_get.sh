#!/usr/bin/env bash

laptop_require "laptop_ini_get"
laptop_require "laptop_parse_value"

_laptop_self_config_resolve() {
  local key="$1"
  local env_key env_value result_status=0

  case "$key" in
  profile | experimental | setup_delay | upgrade_delay | cleanup_delay | uptime_delay)
    env_key="LAPTOP_$(printf '%s' "$key" | tr '[:lower:]' '[:upper:]')"
    env_value="$(printenv "$env_key")" || result_status=$?
    if [ "$result_status" -gt 1 ]; then
      printf 'Unable to read environment variable: %s\n' "$env_key" >&2
      return 2
    fi
    if [ "$result_status" -eq 0 ] && [ -n "$env_value" ]; then
      printf '%s\n' "$env_value"
      return 0
    fi
    ;;
  esac

  laptop_ini_get "$LAPTOP_USER_CONFIG_FILE" "$key" --require-key
}

# Resolve a configuration value from an allowed environment variable, INI, or default.
#
# Usage:
#   laptop_self_config_get <key> [--type=string|bool|int] [--default=<value>]
#
laptop_self_config_get() {
  local key="${1:-}"
  local value_type=string default_value="" has_default=false
  local value result_status=0

  if [[ ! "$key" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*(\.[a-zA-Z_][a-zA-Z0-9_-]*)?$ ]]; then
    printf 'Invalid configuration key: %s\n' "$key" >&2
    return 2
  fi
  shift
  while [ "$#" -gt 0 ]; do
    case "$1" in
    --type=*) value_type="${1#*=}" ;;
    --type)
      [ "$#" -ge 2 ] || {
        printf 'Missing value for --type\n' >&2; return 2
      }
      value_type="$2"
      shift
      ;;
    --default=*)
      default_value="${1#*=}"
      has_default=true
      ;;
    --default)
      [ "$#" -ge 2 ] || {
        printf 'Missing value for --default\n' >&2; return 2
      }
      default_value="$2"
      has_default=true
      shift
      ;;
    *)
      printf 'Unknown configuration option: %s\n' "$1" >&2
      return 2
      ;;
    esac
    shift
  done

  case "$value_type" in
  string | bool | int) ;;
  *)
    printf 'Invalid configuration type: %s\n' "$value_type" >&2; return 2
    ;;
  esac

  value="$(_laptop_self_config_resolve "$key")" || result_status=$?
  if [ "$result_status" -eq 1 ] && [ "$has_default" = true ]; then
    value="$default_value"
  elif [ "$result_status" -ne 0 ]; then
    return "$result_status"
  fi
  laptop_parse_value "$value_type" "$value" "configuration key $key"
}
