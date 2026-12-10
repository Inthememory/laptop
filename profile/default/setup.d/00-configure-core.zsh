#!/usr/bin/env zsh

laptop_require "laptop_self_config_get"
laptop_require "laptop_is_true"
laptop_devcontainer="$(laptop_self_config_get devcontainer --type=bool --default=false)" || return $?

laptop_package_ensure "config:os-recommended"

# Install standard utils
laptop_package_ensure "pack:core"
laptop_package_ensure "config:asdf-recommended"
laptop_package_ensure "config:npm-recommended"
laptop_package_ensure "profile:core"
laptop_package_ensure "pack:cli-tools"
laptop_package_ensure "pack:kube-utils"
laptop_package_ensure "pack:cloud-utils"

# Configure git
if ! laptop_is_true "$laptop_devcontainer"; then
  laptop_package_ensure "config:git-recommended"
fi

# Configure ssh
if ! laptop_is_true "$laptop_devcontainer"; then
  # Configure ssh
  laptop_package_ensure "config:ssh-recommended"
fi
