#!/usr/bin/env bash

laptop_require "laptop_is_true"

# Test whether experimental configuration is enabled.
#
# Usage:
#   if laptop_experimental_enabled; then ...; fi
#
# Returns 0 for true, 1 for false, or 2 for an invalid value.
#
laptop_experimental_enabled() {
  laptop_is_true "${LAPTOP_EXPERIMENTAL-}"
}
