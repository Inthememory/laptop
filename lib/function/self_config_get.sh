#!/usr/bin/env bash

laptop_require "laptop_ini_get"

# Parse Git-style integer syntax without requiring Git during bootstrap.
_laptop_self_config_parse_number() {
  LAPTOP_CONFIG_VALUE="$1" LAPTOP_CONFIG_NUMBER_TYPE="${2:-int}" awk '
    function multiply(value, factor, add,    i, digit, carry, result) {
      carry = add
      result = ""
      for (i = length(value); i > 0; i--) {
        digit = (substr(value, i, 1) + 0) * factor + carry
        result = (digit % 10) result
        carry = int(digit / 10)
      }
      while (carry > 0) {
        result = (carry % 10) result
        carry = int(carry / 10)
      }
      sub(/^0+/, "", result)
      return result == "" ? "0" : result
    }
    BEGIN {
      value = ENVIRON["LAPTOP_CONFIG_VALUE"]
      sub(/^[[:space:]]+/, "", value)
      negative = 0
      if (substr(value, 1, 1) == "-" || substr(value, 1, 1) == "+") {
        negative = substr(value, 1, 1) == "-"
        value = substr(value, 2)
      }
      suffix = tolower(substr(value, length(value), 1))
      powers = suffix == "k" ? 1 : suffix == "m" ? 2 : suffix == "g" ? 3 : 0
      if (powers) value = substr(value, 1, length(value) - 1)
      base = 10
      if (value ~ /^0[xX]/) {
        base = 16
        value = substr(value, 3)
      } else if (substr(value, 1, 1) == "0") {
        base = 8
      }
      if (value == "") exit 2
      result = "0"
      digits = "0123456789abcdef"
      for (i = 1; i <= length(value); i++) {
        digit = index(digits, tolower(substr(value, i, 1))) - 1
        if (digit < 0 || digit >= base) exit 2
        result = multiply(result, base, digit)
      }
      for (i = 0; i < powers; i++) result = multiply(result, 1024, 0)
      if (ENVIRON["LAPTOP_CONFIG_NUMBER_TYPE"] == "bool")
        limit = negative ? "2147483648" : "2147483647"
      else
        limit = negative ? "9223372036854775808" : "9223372036854775807"
      if (length(result) > length(limit) ||
          (length(result) == length(limit) && ("x" result) > ("x" limit))) exit 2
      if (negative && result != "0") result = "-" result
      print result
    }
  '
}

_laptop_self_config_resolve() {
  local key="$1"
  local env_key env_value result_status=0

  case "$key" in
  profile | experimental | bootstrap | devcontainer | setup_delay | upgrade_delay | cleanup_delay | uptime_delay)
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

_laptop_self_config_format() {
  local key="$1" value_type="$2" value="$3"
  local number

  if [ "$value_type" = string ]; then
    printf '%s\n' "$value"
    return 0
  fi

  if [ "$value_type" = bool ]; then
    case "$value" in
    "" | [fF][aA][lL][sS][eE] | [nN][oO] | [oO][fF][fF])
      printf 'false\n'
      return 0
      ;;
    [tT][rR][uU][eE] | [yY][eE][sS] | [oO][nN])
      printf 'true\n'
      return 0
      ;;
    esac
  fi

  if ! number="$(_laptop_self_config_parse_number "$value" "$value_type")"; then
    printf 'Invalid %s value for configuration key %s: %s\n' "$value_type" "$key" "$value" >&2
    return 2
  fi
  if [ "$value_type" = bool ]; then
    if [ "$number" = 0 ]; then
      printf 'false\n'
    else
      printf 'true\n'
    fi
  else
    printf '%s\n' "$number"
  fi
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
  _laptop_self_config_format "$key" "$value_type" "$value"
}
