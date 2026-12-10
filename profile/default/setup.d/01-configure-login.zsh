#!/usr/bin/env zsh

laptop_require "laptop_self_config_get"
laptop_devcontainer="$(laptop_self_config_get devcontainer --type=bool --default=false)" || return $?

if [ "$laptop_devcontainer" = false ]; then
  laptop_handler_call "login"
fi
