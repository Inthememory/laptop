#!/usr/bin/env bash

# force profile name to vusion (for migration from memory profile)
# shellcheck disable=SC2034
LAPTOP_PROFILE="vusion"

# Profile privacy settings
LAPTOP_PROFILE_PRIVACY="${LAPTOP_PROFILE_PRIVACY:-strict}"
# Tool manager settings. asdf stays the stable default; mise replaces it when
# experimental configuration is enabled. An explicit LAPTOP_TOOL_MANAGER wins.
if [ -z "${LAPTOP_TOOL_MANAGER:-}" ]; then
  laptop_require "laptop_self_config_get"
  experimental="$(laptop_self_config_get experimental --type=bool --default=false)" || return $?
  if [ "$experimental" = true ]; then
    LAPTOP_TOOL_MANAGER="mise"
  else
    LAPTOP_TOOL_MANAGER="asdf"
  fi
fi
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
