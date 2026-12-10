#!/usr/bin/env bash

laptop_require "laptop_die"
laptop_require "laptop_self_config_get"
laptop_require "laptop_self_command_last_completed_delay"
laptop_require "laptop_xdg_dir"

_laptop_command__config_keys() {
  printf '%s\n' profile experimental bootstrap devcontainer \
    setup_delay upgrade_delay cleanup_delay uptime_delay
}

_laptop_command__config_get() {
  local key="$1"
  local value result_status

  case "$key" in
  profile) printf '%s\n' "$LAPTOP_PROFILE" ;;
  devcontainer) printf '%s\n' "$LAPTOP_DEVCONTAINER" ;;
  experimental | bootstrap)
    laptop_self_config_get "$key" --type=bool --default=false
    ;;
  setup_delay | upgrade_delay | cleanup_delay | uptime_delay)
    if value="$(laptop_self_command_last_completed_delay "${key%_delay}")"; then
      printf '%s\n' "$value"
    else
      result_status=$?
      [ -z "$value" ] || printf '%s\n' "$value" >&2
      return "$result_status"
    fi
    ;;
  *)
    printf 'Unknown laptop configuration key: %s\n' "$key" >&2
    return 2
    ;;
  esac
}

laptop_command__config() {
  local action="${1:-}"
  local config_type="${2:-"self"}"

  local config_file=""
  if [ "$action" != get ] && [ "$action" != list ]; then
    case "$config_type" in
    "self")
      config_file="$LAPTOP_USER_CONFIG_FILE"
      ;;
    "asdf")
      config_file="$HOME/.tool-versions"
      ;;
    "mise")
      config_file="${MISE_CONFIG_DIR:-$(laptop_xdg_dir "config")/mise}/config.toml"
      ;;
    "git")
      config_file="$(laptop_xdg_dir "config")/git/config"
      ;;
    "starship")
      config_file="${STARSHIP_CONFIG:-$(laptop_xdg_dir "config")/starship/config.toml}"
      ;;
    "zsh")
      config_file="$(laptop_xdg_dir "config")/zsh/init"
      ;;
    "npm")
      config_file="$(npm config get userconfig)"
      ;;
    "ssh")
      config_file="$HOME/.ssh/config"
      ;;
    "zimfw")
      config_file="${ZIM_CONFIG_FILE:-$(laptop_xdg_dir "config")/zim/zimrc}"
      ;;
    *)
      laptop_die "Unknown config type: $config_type"
      ;;
    esac
  fi

  case "$action" in
  "get")
    if [ "$#" -ne 2 ] || [ -z "$2" ]; then
      printf 'Usage: laptop config get <key>\n' >&2
      return 2
    fi
    _laptop_command__config_get "$2"
    ;;
  "list")
    if [ "$#" -ne 1 ]; then
      printf 'Usage: laptop config list\n' >&2
      return 2
    fi
    local key value
    while IFS= read -r key; do
      value="$(_laptop_command__config_get "$key")" || return $?
      printf '%s=%s\n' "$key" "$value"
    done < <(_laptop_command__config_keys)
    ;;
  "view")
    cat "$config_file"
    ;;
  "edit")
    ${EDITOR} "$config_file"
    ;;
  "path")
    printf '%s\n' "$config_file"
    ;;
  *)
    laptop_die "Unknown action: $action"
    ;;
  esac
}
