#!/usr/bin/env bash

laptop_require "laptop_package_ensure"

# Ensure the tool manager selected by LAPTOP_TOOL_MANAGER, forwarding options (e.g. --status) to it.
# The other tool manager is removed by `laptop cleanup`.
#
# Usage:
#   laptop_package_ensure profile:tool-manager [--status present|absent]
#
laptop_package_ensure__profile:tool-manager() {
  laptop_package_ensure "$LAPTOP_TOOL_MANAGER" "${@:2}"
}
