#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl nix-update
# shellcheck shell=bash

set -o errexit
set -o nounset
set -o pipefail

url="https://www.az-launcher.nz/goto/dl?arch=linux64"

newVersion=$(
  curl --fail --silent --show-error --location --head \
    --write-out '%{url_effective}\n' "${url}" |
    sed -nE 's/.*AZ-Launcher_([0-9][0-9.]*)-linux64\.tar.*/\1/p' |
    tail -n1 ||
    true
)

if [[ -z ${newVersion} ]]; then
  echo "Could not find a version in the upstream response" >&2
  exit 1
fi

nix-update --flake "${UPDATE_NIX_ATTR_PATH:-az-launcher}" \
  --version "${newVersion}"
