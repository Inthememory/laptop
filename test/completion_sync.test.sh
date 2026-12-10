#!/usr/bin/env bash
# shellcheck disable=SC2016

# Ensure shell completions stay in sync with lib/command and config subcommand surface.

_completion_sync__sorted_words() {
  tr ' ' '\n' | sort | tr '\n' ' ' | sed 's/ $//'
}

_completion_sync__expected_subcommands() {
  local command_file command_name

  for command_file in "$LAPTOP_HOME/lib/command/"*.sh; do
    command_name=$(basename "$command_file" .sh)
    printf '%s\n' "$command_name"
  done
  printf '%s\n' help
}

_completion_sync__expected_config_types() {
  sed -n '/case "$config_type" in/,/esac/p' "$LAPTOP_HOME/lib/command/config.sh" |
    grep -E '^[[:space:]]+"[a-z]+"\)' |
    sed 's/^[[:space:]]*"//;s/").*$//'
}

_completion_sync__expected_config_actions() {
  sed -n '/case "$action" in/,/esac/p' "$LAPTOP_HOME/lib/command/config.sh" |
    grep -E '^[[:space:]]+"[a-z]+"\)' |
    sed 's/^[[:space:]]*"//;s/").*$//'
}

_completion_sync__expected_config_keys() {
  # shellcheck disable=SC1091
  source "$LAPTOP_HOME/lib/command/config.sh"
  _laptop_command__config_keys
}

_completion_sync__readme_config_keys() {
  awk '/^### Configuration overrides/ { in_section = 1; next }
       /^### / { in_section = 0 }
       in_section && /^\| `/ { split($0, parts, "`"); print parts[2] }' "$LAPTOP_HOME/README.md"
}

_completion_sync__man_config_keys() {
  awk '/^\.SH LAPTOP CONFIGURATION KEYS/ { in_section = 1; next }
       /^\.SH / { in_section = 0 }
       in_section && /^\.B / { print $2 }' "$LAPTOP_HOME/share/man/man1/laptop-config.1"
}

_completion_sync__completion_array() {
  local completion_file="$1"
  local array_name="$2"

  sed -n "s/.*${array_name}=(\\([^)]*\\)).*/\\1/p" "$completion_file" | head -1
}

_completion_sync__assert_lists_equal() {
  local label="$1"
  local expected="$2"
  local actual="$3"
  local expected_sorted actual_sorted

  expected_sorted=$(printf '%s\n' "$expected" | _completion_sync__sorted_words)
  actual_sorted=$(printf '%s\n' "$actual" | _completion_sync__sorted_words)

  if [[ "$expected_sorted" != "$actual_sorted" ]]; then
    echo "$label: expected [$expected_sorted], got [$actual_sorted]" >&2
    return 1
  fi
}

ZSH_COMPLETION_FILE="$LAPTOP_HOME/share/zsh/site-functions/_laptop"
BASH_COMPLETION_FILE="$LAPTOP_HOME/share/bash-completion/completions/laptop"

expected_subcommands=$(_completion_sync__expected_subcommands | _completion_sync__sorted_words)
expected_config_types=$(_completion_sync__expected_config_types | _completion_sync__sorted_words)
expected_config_actions=$(_completion_sync__expected_config_actions | _completion_sync__sorted_words)
expected_config_keys=$(_completion_sync__expected_config_keys | _completion_sync__sorted_words)

zsh_subcommands=$(_completion_sync__completion_array "$ZSH_COMPLETION_FILE" subcommands)
bash_subcommands=$(_completion_sync__completion_array "$BASH_COMPLETION_FILE" subcommands)
zsh_config_types=$(_completion_sync__completion_array "$ZSH_COMPLETION_FILE" config_types)
bash_config_types=$(_completion_sync__completion_array "$BASH_COMPLETION_FILE" config_types)
zsh_config_actions=$(_completion_sync__completion_array "$ZSH_COMPLETION_FILE" config_actions)
bash_config_actions=$(_completion_sync__completion_array "$BASH_COMPLETION_FILE" config_actions)
zsh_config_keys=$(_completion_sync__completion_array "$ZSH_COMPLETION_FILE" config_keys)
bash_config_keys=$(_completion_sync__completion_array "$BASH_COMPLETION_FILE" config_keys)
readme_config_keys=$(_completion_sync__readme_config_keys | _completion_sync__sorted_words)
man_config_keys=$(_completion_sync__man_config_keys | _completion_sync__sorted_words)

assert_raises "_completion_sync__assert_lists_equal 'zsh subcommands' '$expected_subcommands' '$zsh_subcommands'" 0
assert_raises "_completion_sync__assert_lists_equal 'bash subcommands' '$expected_subcommands' '$bash_subcommands'" 0
assert_raises "_completion_sync__assert_lists_equal 'zsh config_types' '$expected_config_types' '$zsh_config_types'" 0
assert_raises "_completion_sync__assert_lists_equal 'bash config_types' '$expected_config_types' '$bash_config_types'" 0
assert_raises "_completion_sync__assert_lists_equal 'zsh config_actions' '$expected_config_actions' '$zsh_config_actions'" 0
assert_raises "_completion_sync__assert_lists_equal 'bash config_actions' '$expected_config_actions' '$bash_config_actions'" 0
assert_raises "_completion_sync__assert_lists_equal 'zsh config_keys' '$expected_config_keys' '$zsh_config_keys'" 0
assert_raises "_completion_sync__assert_lists_equal 'bash config_keys' '$expected_config_keys' '$bash_config_keys'" 0
assert_raises "_completion_sync__assert_lists_equal 'README config keys' '$expected_config_keys' '$readme_config_keys'" 0
assert_raises "_completion_sync__assert_lists_equal 'man config keys' '$expected_config_keys' '$man_config_keys'" 0

_completion_sync__bash_config() (
  # shellcheck disable=SC1090
  source "$BASH_COMPLETION_FILE"
  COMP_WORDS=(laptop config "$1" "$2")
  COMP_CWORD=3
  _laptop_completion
  printf '%s\n' "${COMPREPLY[@]}"
)
assert "_completion_sync__bash_config get exp" "experimental"
assert "_completion_sync__bash_config view mi" "mise"
assert "_completion_sync__bash_config list ''" ""

# shellcheck disable=SC2016
config_zsh_completion='compdef() { :; }; compadd() { print -r -- "$*"; }; source "$1"; words=(laptop config "$2" ""); CURRENT=4; _laptop'
assert "zsh -c '$config_zsh_completion' -- '$ZSH_COMPLETION_FILE' get" "-a config_keys"
assert "zsh -c '$config_zsh_completion' -- '$ZSH_COMPLETION_FILE' view" "-a config_types"
assert "zsh -c '$config_zsh_completion' -- '$ZSH_COMPLETION_FILE' list" ""
