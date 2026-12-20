#!/usr/bin/env bash

# Install the pinned bats under ~/.local, if it is not already there.
#
# Run by devcontainer.json's postCreateCommand; the image does not carry
# bats. ~/.local needs no sudo, and the image already has ~/.local/bin on
# PATH.
#
# Modeled on ourPLCC/languages-ng's bin/install/bats.bash so the
# repositories share one idiom and one bats version.

set -euo pipefail

BATS_VERSION="1.11.0"

if command -v bats >/dev/null 2>&1 \
    && bats --version | grep -q "${BATS_VERSION}"; then
  echo "bats ${BATS_VERSION} already installed: $(command -v bats)"
  exit 0
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT

git clone --depth 1 --branch "v${BATS_VERSION}" \
  https://github.com/bats-core/bats-core.git "${tmp_dir}/bats-core"
"${tmp_dir}/bats-core/install.sh" "${HOME}/.local"

echo "installed bats ${BATS_VERSION} into ${HOME}/.local"
