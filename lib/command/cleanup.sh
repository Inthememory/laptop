#!/usr/bin/env bash

laptop_require "laptop_log"
laptop_require "laptop_step_start"
laptop_require "laptop_step_eval"
laptop_require "laptop_confirm"
laptop_require "laptop_die"
laptop_require "laptop_disk_available_space"
laptop_require "laptop_directory_ensure_empty"
laptop_require "laptop_filter_command_exists"
laptop_require "laptop_handler_call"
laptop_require "laptop_self_command_touch"
laptop_require "laptop_package_ensure"

__LAPTOP_CLEANUP_TOOLS=("brew" "docker" "gem" "npm" "pod" "xcrun" "zimfw" "zinit")
__LAPTOP_CLEANUP_CONTAINER_RUNTIMES=("docker-desktop" "kiri" "orbstack")
__LAPTOP_CLEANUP_TOOL_MANAGERS=("asdf" "mise")

# Returns 0 when an alternative container runtime or tool manager is installed
#
# Usage:
#   laptop_command__cleanup_installed <tool>
#
laptop_command__cleanup_installed() {
  case "$1" in
  docker-desktop) [ "$LAPTOP_PACKAGE_MANAGER" = "brew" ] && brew list --cask docker >/dev/null 2>&1 ;;
  kiri) [ "$LAPTOP_PACKAGE_MANAGER" = "brew" ] && brew list --cask kiri >/dev/null 2>&1 ;;
  orbstack) [ "$LAPTOP_PACKAGE_MANAGER" = "brew" ] && brew list --cask orbstack >/dev/null 2>&1 ;;
  asdf) [ -d "${ASDF_DIR:-$HOME/.asdf}" ] || command -v asdf >/dev/null 2>&1 ;;
  mise) command -v mise >/dev/null 2>&1 ;;
  *) return 1 ;;
  esac
}

# Remove installed container runtimes and tool managers other than the selected ones (asks for confirmation)
#
# Usage:
#   laptop_command__cleanup_unselected
#
laptop_command__cleanup_unselected() {
  local unselected=()
  local tool
  for tool in "${__LAPTOP_CLEANUP_CONTAINER_RUNTIMES[@]}"; do
    if [ "$tool" != "$LAPTOP_CONTAINER_RUNTIME" ] && laptop_command__cleanup_installed "$tool"; then
      unselected+=("$tool")
    fi
  done
  for tool in "${__LAPTOP_CLEANUP_TOOL_MANAGERS[@]}"; do
    if [ "$tool" != "$LAPTOP_TOOL_MANAGER" ] && laptop_command__cleanup_installed "$tool"; then
      unselected+=("$tool")
    fi
  done

  if [ ${#unselected[@]} -eq 0 ]; then
    return 0
  fi

  if laptop_confirm "Remove unselected tools (${unselected[*]})? (y/N)"; then
    for tool in "${unselected[@]}"; do
      laptop_package_ensure "$tool" --status absent
    done
  else
    laptop_log info "Skipped removal of unselected tools"
  fi
}

laptop_command__cleanup_detect() {
  local filtered_commands
  filtered_commands=$(laptop_filter_command_exists "${__LAPTOP_CLEANUP_TOOLS[@]}")
  echo "The following tools were found and will be cleaned :"
  echo ""
  # Iterate over the tools and check for their existence
  for tool in ${filtered_commands}; do
    echo "  ✓ $tool"
  done
  echo ""
}

laptop_command__cleanup_run() {
  local filtered_commands
  filtered_commands=$(laptop_filter_command_exists "${__LAPTOP_CLEANUP_TOOLS[@]}")
  local initial_available_space
  initial_available_space=$(laptop_disk_available_space)

  # Cleanup by command
  for tool in $filtered_commands; do
    case "$tool" in
    brew)
      laptop_step_start "- Cleanup brew"
      laptop_step_eval "brew cleanup --prune=all"
      ;;
    docker)
      laptop_step_start "- Prune docker images"
      laptop_step_eval "docker image prune -a --force"
      ;;
    gem)
      laptop_step_start "- Cleanup gem"
      laptop_step_eval "gem cleanup"
      ;;
    npm)
      laptop_step_start "- Clean npm cache"
      laptop_step_eval "npm cache clean --force"
      ;;
    pod)
      laptop_step_start "- Clean pod cache"
      laptop_step_eval "pod cache clean --all"
      ;;
    xcrun)
      laptop_step_start "- Clean XCode simulators"
      laptop_step_eval "xcrun simctl delete unavailable"
      ;;
    zimfw)
      laptop_step_start "- Cleanup zimfw"
      laptop_step_eval "env zsh --login -i -c \"zimfw clean\""
      ;;
    zinit)
      laptop_step_start "- Cleanup zinit"
      laptop_step_eval "env zsh --login -i -c \"zinit cclear; zinit delete --clean --quiet --yes\""
      ;;
    *)
      echo "Unknown tool: $tool"
      ;;
    esac
  done

  laptop_command__cleanup_unselected

  # Cleanup by directory
  laptop_directory_ensure_empty "$HOME/Library/Developer/Xcode/DerivedData"
  laptop_directory_ensure_empty "$HOME/.gradle/caches"

  new_available_space=$(laptop_disk_available_space)
  laptop_command__cleanup_result $((new_available_space - initial_available_space))

  laptop_self_command_touch "cleanup"
}

laptop_command__cleanup_result() {
  b=${1:-0}
  d=''
  s=1
  S=(Bytes {K,M,G,T,E,P,Y,Z}iB)
  while ((b > 1024)); do
    d="$(printf ".%02d" $((b % 1024 * 100 / 1024)))"
    b=$((b / 1024))
    ((s++))
  done
  laptop_log info "$b$d ${S[$s]} of space was cleaned up"
}

laptop_command__cleanup() {
  laptop_handler_call "logo"

  laptop_command__cleanup_detect
  if laptop_confirm "Continue? (y/N)"; then
    laptop_command__cleanup_run

    laptop_log info "🎉 Cleanup successful"
  else
    laptop_die "🛑 Cleanup aborted"
  fi
}
