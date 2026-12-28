#!/usr/bin/env bash
# Raise every pin this repository owns to its ceiling, then run the gate.
#   - submodules: each moves to the tip of its tracked branch
#   - Velociraptor binary: the highest vX.Y.Z release tag, and the checksum of
#     its archive for each system that scripts/velociraptor.sh knows
# Python pins and GitHub Actions are raised by Dependabot (.github/dependabot.yml).
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"

git submodule sync --quiet --recursive
git submodule update --remote --recursive --depth 1

pin_file=".github/requirements/velociraptor.txt"
latest="$(git ls-remote --tags --refs https://github.com/Velocidex/velociraptor.git \
  | awk -F/ '{print $NF}' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)"
latest="${latest#v}"
if [ -n "${latest}" ] && [ "${latest}" != "$(tr -d '[:space:]' < "${pin_file}")" ]; then
  echo "velociraptor: $(cat "${pin_file}") -> ${latest}"
  sums=""
  archive="$(mktemp)"
  for system in linux-amd64-musl linux-arm64 darwin-amd64 darwin-arm64; do
    asset="velociraptor-v${latest}-${system}.gz"
    curl --fail --silent --show-error --location --retry 4 --retry-delay 2 --output "${archive}" \
      "https://github.com/Velocidex/velociraptor/releases/download/v${latest}/${asset}"
    sum="$({ sha256sum "${archive}" 2> /dev/null || shasum -a 256 "${archive}"; } | awk '{print $1}')"
    sums+="${sum}  ${asset}"$'\n'
  done
  rm -f "${archive}"
  printf '%s' "${sums}" > .github/requirements/velociraptor.sha256
  printf '%s\n' "${latest}" > "${pin_file}"
fi

git status --short
make conform
