#!/usr/bin/env bash

laptop_require "laptop_handler_call"
laptop_require "laptop_log"
laptop_require "laptop_self_check_version"
laptop_require "laptop_confirm"
laptop_require "laptop_die"
laptop_require "laptop_setup_steps"
laptop_require "laptop_self_ensure_profile_updated"
laptop_require "laptop_self_command_touch"
laptop_require "laptop_parse_value"

laptop_command__setup_run() {
  local bootstrap devcontainer
  bootstrap="$(laptop_parse_value bool "${LAPTOP_BOOTSTRAP:-false}" "environment variable LAPTOP_BOOTSTRAP")" || return $?
  devcontainer="$(laptop_parse_value bool "${LAPTOP_DEVCONTAINER:-false}" "environment variable LAPTOP_DEVCONTAINER")" || return $?

  # Bootstrap
  laptop_handler_call "setup_bootstrap"
  laptop_handler_call "setup_shell"

  if [ "$bootstrap" = false ]; then
    laptop_self_ensure_profile_updated
    laptop_setup_steps
  fi

  laptop_self_command_touch "setup"
}

laptop_command__setup() {
  local bootstrap devcontainer
  bootstrap="$(laptop_parse_value bool "${LAPTOP_BOOTSTRAP:-false}" "environment variable LAPTOP_BOOTSTRAP")" || return $?
  devcontainer="$(laptop_parse_value bool "${LAPTOP_DEVCONTAINER:-false}" "environment variable LAPTOP_DEVCONTAINER")" || return $?

  laptop_handler_call "logo"
  laptop_self_check_version

  local color_config
  color_config="$(laptop_ansi bold)$(laptop_ansi blue)"

  laptop_log info "  Profile: ${color_config}${LAPTOP_PROFILE}${NORMAL}"
  laptop_log info "  Dev Container: ${color_config}${devcontainer}${NORMAL}"
  if [ -n "$LAPTOP_GIT_REMOTE" ]; then
    laptop_log info "  Git Remote: ${color_config}${LAPTOP_GIT_REMOTE}${NORMAL}"
  fi

  # Ask confirmation
  if [ "$bootstrap" = true ]; then
    laptop_log info "  Install Mode: ${color_config}bootstrap${NORMAL} ${DIM}(only laptop and zshrc)${NORMAL}"
  else
    laptop_log info "  Install Mode: ${color_config}complete${NORMAL} ${DIM}(complete installation)${NORMAL}"
  fi
  if laptop_confirm "Continue? (y/N)"; then
    laptop_command__setup_run
  else
    laptop_die "🛑 Setup aborted"
  fi
}
