#!/usr/bin/env bash

# Get an INI value. With --require-key, return 1 when the key is missing.
#
# Usage:
#   laptop_ini_get <config_file> <key> [--require-key]
#
laptop_ini_get() {
  local config_file="$1"
  local key="$2"
  local require_key="${3:-}"
  local section=".anon"
  local result result_status=0

  if [ "$require_key" != "" ] && [ "$require_key" != "--require-key" ]; then
    printf 'Unknown INI option: %s\n' "$require_key" >&2
    return 2
  fi

  if [ ! -f "$config_file" ]; then
    if [ -e "$config_file" ]; then
      printf 'Not a regular INI file: %s\n' "$config_file" >&2
      return 2
    fi
    if [ "$require_key" = "--require-key" ]; then
      return 1
    fi
    printf '\n'
    return 0
  fi
  if [ ! -r "$config_file" ]; then
    printf 'Cannot read INI file: %s\n' "$config_file" >&2
    return 2
  fi

  if [[ "$key" == *.* ]]; then
    section="${key%%.*}"
    key="${key#*.}"
  fi

  result="$(awk -v wanted_section="$section" -v wanted_key="$key" '
    BEGIN { section = ".anon" }
    /^[[:space:]]*($|[#;])/ { next }
    /^[[:space:]]*\[[^]]+\][[:space:]]*$/ {
      section = $0
      sub(/^[[:space:]]*\[/, "", section)
      sub(/\][[:space:]]*$/, "", section)
      next
    }
    section == wanted_section {
      pos = index($0, "=")
      if (!pos) next
      key = substr($0, 1, pos - 1)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", key)
      if (key != wanted_key) next
      value = substr($0, pos + 1)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      if (length(value) >= 2 &&
          ((substr(value, 1, 1) == "\"" && substr(value, length(value), 1) == "\"") ||
           (substr(value, 1, 1) == "\047" && substr(value, length(value), 1) == "\047")))
        value = substr(value, 2, length(value) - 2)
      print value
      found = 1
      exit
    }
    END { if (!found) exit 1 }
  ' "$config_file")" || result_status=$?

  if [ "$result_status" -eq 1 ] && [ "$require_key" != "--require-key" ]; then
    printf '\n'
    return 0
  fi
  if [ "$result_status" -ne 0 ]; then
    return "$result_status"
  fi
  printf '%s\n' "$result"
}
