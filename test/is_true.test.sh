#!/usr/bin/env bash

laptop_require "laptop_is_true"

assert_raises "laptop_is_true true" 0
assert_raises "laptop_is_true TRUE" 0
assert_raises "laptop_is_true True" 0
assert_raises "laptop_is_true tRuE" 0
assert_raises "laptop_is_true 1" 0
assert_raises "laptop_is_true yes" 2
assert_raises "laptop_is_true anything" 2
assert_raises "laptop_is_true ' '" 2
assert_raises "laptop_is_true false" 1
assert_raises "laptop_is_true FaLsE" 1
assert_raises "laptop_is_true no" 2
assert_raises "laptop_is_true NO" 2
assert_raises "laptop_is_true 0" 1
assert_raises "laptop_is_true ''" 1
assert_raises "laptop_is_true" 1
assert "laptop_is_true true" ""
assert "laptop_is_true yes 2>&1" "Invalid boolean value: yes"

assert_raises "LAPTOP_SOURCE_ALL=false zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; laptop_require laptop_is_true; laptop_is_true FaLsE'" 1
assert_raises "LAPTOP_SOURCE_ALL=false zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; laptop_require laptop_is_true; laptop_is_true True'" 0
assert_raises "LAPTOP_SOURCE_ALL=false zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; laptop_require laptop_is_true; laptop_is_true No'" 2
