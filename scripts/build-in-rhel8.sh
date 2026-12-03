#!/bin/bash
# mkasa fork: build a Linux release binary of sgpt inside a RHEL 8 (UBI 8)
# container (glibc 2.28). Used by .github/workflows/mkasa-release.yml.
# Usage: scripts/build-in-rhel8.sh <version> <commit> <commit-date> <goarch> <output>
# Expects the repository to be the current directory.
set -euo pipefail

version="$1"
commit="$2"
commit_date="$3"
goarch="$4"
output="$5"

dnf install -y --setopt=install_weak_deps=False tar gzip >/dev/null

# Use the Go version required by go.mod (toolchain line if any, else go line).
go_version="$(awk '$1 == "toolchain" { print $2; exit }' go.mod)"
if [ -z "${go_version}" ]; then
  go_version="go$(awk '$1 == "go" { print $2; exit }' go.mod)"
fi
curl -fsSL "https://go.dev/dl/${go_version}.linux-${goarch}.tar.gz" | tar -xz -C /usr/local
export PATH="/usr/local/go/bin:${PATH}"
export GOTOOLCHAIN=local GOFLAGS=-buildvcs=false
go version

pkg=github.com/tbckr/sgpt/v2/internal/buildinfo
mkdir -p "$(dirname "${output}")"
CGO_ENABLED=0 GOOS=linux GOARCH="${goarch}" \
  go build -trimpath \
  -ldflags "-s -w -X ${pkg}.version=${version} -X ${pkg}.commit=${commit} -X ${pkg}.commitDate=${commit_date}" \
  -o "${output}" ./cmd/sgpt

cat /etc/redhat-release
"$(readlink -f "${output}")" version --full
