#!/usr/bin/env bash

# Parse Git-style integer syntax without requiring Git during bootstrap.
_laptop_parse_value_number() {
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

# Normalize a string, bool, or int value and report errors using its description.
#
# Usage:
#   laptop_parse_value <type> <value> <description>
#
laptop_parse_value() {
  if [ "$#" -ne 3 ]; then
    printf 'Usage: laptop_parse_value <type> <value> <description>\n' >&2
    return 2
  fi

  local value_type="$1" value="$2" description="$3"
  local number

  case "$value_type" in
  string)
    printf '%s\n' "$value"
    return 0
    ;;
  bool)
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
    ;;
  int) ;;
  *)
    printf 'Invalid value type: %s\n' "$value_type" >&2
    return 2
    ;;
  esac

  if ! number="$(_laptop_parse_value_number "$value" "$value_type")"; then
    printf 'Invalid %s value for %s: %s\n' "$value_type" "$description" "$value" >&2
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
