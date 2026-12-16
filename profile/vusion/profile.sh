#!/usr/bin/env bash

# force profile name to vusion (for migration from memory profile)
# shellcheck disable=SC2034
LAPTOP_PROFILE="vusion"

# Profile privacy settings
LAPTOP_PROFILE_PRIVACY="${LAPTOP_PROFILE_PRIVACY:-strict}"
# asdf and orbstack stay stable. mise and kiri replace them when experimental
# configuration is enabled. Explicit LAPTOP_TOOL_MANAGER and
# LAPTOP_CONTAINER_RUNTIME values win.
laptop_require "laptop_self_config_get"
experimental="$(laptop_self_config_get experimental --type=bool --default=false)" || return $?
if [ -z "${LAPTOP_TOOL_MANAGER:-}" ]; then
  if [ "$experimental" = true ]; then
    LAPTOP_TOOL_MANAGER="mise"
  else
    LAPTOP_TOOL_MANAGER="asdf"
  fi
fi
# shellcheck disable=SC2034
if [ -z "${LAPTOP_CONTAINER_RUNTIME:-}" ]; then
  if [ "$experimental" = true ]; then
    LAPTOP_CONTAINER_RUNTIME="kiri"
  else
    LAPTOP_CONTAINER_RUNTIME="orbstack"
  fi
fi
# shellcheck disable=SC2034
LAPTOP_INSTALL_BREW_PACKAGE="Inthememory/tap/laptop"
# Auto update brew packages
# LAPTOP_BREW_AUTOUPDATE="true"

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
