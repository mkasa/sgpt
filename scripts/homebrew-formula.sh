#!/bin/bash
# mkasa fork: print the Homebrew formula for mkasa/homebrew-tap (Formula/sgpt.rb).
# Usage: scripts/homebrew-formula.sh <tag> <SHA256SUMS file>
set -euo pipefail

tag="$1"
sums="$2"
base="https://github.com/mkasa/sgpt/releases/download/${tag}"

sha() {
  local s
  s="$(awk -v f="$1" '$2 == f || $2 == "*" f { print $1 }' "$sums")"
  if [ -z "$s" ]; then
    echo "homebrew-formula.sh: no checksum for $1 in $sums" >&2
    exit 1
  fi
  echo "$s"
}

sha_darwin_arm64="$(sha sgpt-darwin-arm64.tar.gz)"
sha_darwin_amd64="$(sha sgpt-darwin-amd64.tar.gz)"
sha_linux_arm64="$(sha sgpt-linux-arm64.tar.gz)"
sha_linux_amd64="$(sha sgpt-linux-amd64.tar.gz)"

cat <<RUBY
class Sgpt < Formula
  desc "Command-line interface for OpenAI and compatible LLM APIs (mkasa fork)"
  homepage "https://github.com/mkasa/sgpt"
  version "${tag#v}"
  license "MIT"

  on_macos do
    on_arm do
      url "${base}/sgpt-darwin-arm64.tar.gz"
      sha256 "${sha_darwin_arm64}"
    end
    on_intel do
      url "${base}/sgpt-darwin-amd64.tar.gz"
      sha256 "${sha_darwin_amd64}"
    end
  end

  on_linux do
    on_arm do
      url "${base}/sgpt-linux-arm64.tar.gz"
      sha256 "${sha_linux_arm64}"
    end
    on_intel do
      url "${base}/sgpt-linux-amd64.tar.gz"
      sha256 "${sha_linux_amd64}"
    end
  end

  def install
    bin.install "sgpt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sgpt version")
  end
end
RUBY
