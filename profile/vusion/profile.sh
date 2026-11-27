#!/usr/bin/env bash

# force profile name to vusion (for migration from memory profile)
# shellcheck disable=SC2034
LAPTOP_PROFILE="vusion"

# Profile privacy settings
LAPTOP_PROFILE_PRIVACY="${LAPTOP_PROFILE_PRIVACY:-strict}"
# Tool manager settings. Vusion stays on asdf; the default profile stays on mise.
LAPTOP_TOOL_MANAGER="${LAPTOP_TOOL_MANAGER:-asdf}"
# shellcheck disable=SC2034
LAPTOP_INSTALL_BREW_PACKAGE="Inthememory/tap/laptop"
# Auto update brew packages
# LAPTOP_BREW_AUTOUPDATE="true"
# Container runtime (docker-desktop, kiri, or orbstack)
# shellcheck disable=SC2034
LAPTOP_CONTAINER_RUNTIME="${LAPTOP_CONTAINER_RUNTIME:-orbstack}"

# Handlers
# Uncomment to override the default handler

laptop_handler__logo() {
  laptop_require "vusion_logo"
  vusion_logo
  vusion_laptop_baseline
}

laptop_handler__welcome-logo() {
  laptop_require "vusion_logo_small"
  vusion_logo_small
}
