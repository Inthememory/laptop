#!/usr/bin/env bash

laptop_require "laptop_package_ensure"

# Ensure the runtime selected by LAPTOP_CONTAINER_RUNTIME, forwarding options (e.g. --status) to it.
# Other runtimes are removed by `laptop cleanup`.
#
# Usage:
#   laptop_package_ensure profile:container-runtime [--status present|absent]
#
laptop_package_ensure__profile:container-runtime() {
  laptop_package_ensure "$LAPTOP_CONTAINER_RUNTIME" "${@:2}"
}
