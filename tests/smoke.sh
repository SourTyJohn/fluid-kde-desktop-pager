#!/bin/sh
set -eu

# Exercise the checkout, not a previously installed copy of the widget.
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache"
mkdir -p "$XDG_DATA_HOME/plasma/plasmoids"
ln -s "$root" "$XDG_DATA_HOME/plasma/plasmoids/org.custom.pager"
plasmawindowed --smoke-test org.custom.pager
