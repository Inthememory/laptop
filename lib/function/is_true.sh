#!/usr/bin/env bash

# Test whether a value is true.
#
# Usage:
#   if laptop_is_true "$value"; then ...; fi
#
# Returns 0 for true or 1, 1 for false, 0, or empty, and 2 for invalid values.
# Text comparisons are case-insensitive. An omitted value is empty.
#
laptop_is_true() {
  case "${1-}" in
  1 | [tT][rR][uU][eE]) return 0 ;;
  "" | 0 | [fF][aA][lL][sS][eE]) return 1 ;;
  *)
    printf 'Invalid boolean value: %s\n' "$1" >&2
    return 2
    ;;
  esac
}
