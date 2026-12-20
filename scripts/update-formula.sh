#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Chase Fiore

# Writes Formula/anyway-route.rb for an Anyway Route release, from that release's SHA256SUMS
# on GitHub. With no VERSION, the newest release (pre-releases included) that has the three
# archives the formula installs. Prints "unchanged" when the formula already is that version.
#
# Usage: sh scripts/update-formula.sh [VERSION]
# Needs: curl, awk, sed; python3 without VERSION (to read the release list).

set -eu
repo="Anyway-Audio/anyway-route"
here=$(cd "$(dirname "$0")/.." && pwd)
formula="$here/Formula/anyway-route.rb"
version="${1:-}"

if [ -z "$version" ]; then
  auth=""
  [ -n "${GITHUB_TOKEN:-}" ] && auth="Authorization: Bearer $GITHUB_TOKEN"
  version=$(curl -fsSL ${auth:+-H "$auth"} -H 'Accept: application/vnd.github+json' \
      "https://api.github.com/repos/$repo/releases?per_page=30" | python3 -I -c '
import json, sys
want = ("aarch64-apple-darwin.tar.gz", "x86_64-unknown-linux-gnu.tar.gz", "aarch64-unknown-linux-gnu.tar.gz")
for r in json.load(sys.stdin):
    if r.get("draft"):
        continue
    names = {a["name"] for a in r.get("assets", [])}
    v = r["tag_name"].lstrip("v")
    if all(f"anyway-route-{v}-{t}" in names for t in want) and "SHA256SUMS" in names:
        print(v)
        break
')
  [ -n "$version" ] || { echo "update-formula.sh: no release has the three archives" >&2; exit 1; }
fi
case "$version" in
  *[!0-9A-Za-z.-]* | "") echo "update-formula.sh: '$version' is not a version" >&2; exit 1 ;;
esac

if [ -f "$formula" ] && grep -q "/download/v$version/" "$formula"; then
  echo "unchanged: $version"
  exit 0
fi

base="https://github.com/$repo/releases/download/v$version"
sums=$(curl -fsSL "$base/SHA256SUMS")
sum() {
  s=$(printf '%s\n' "$sums" | awk -v f="anyway-route-$version-$1.tar.gz" '$2 == f { print $1 }')
  [ -n "$s" ] || { echo "update-formula.sh: SHA256SUMS of v$version has no $1" >&2; exit 1; }
  printf '%s' "$s"
}
mac_arm=$(sum aarch64-apple-darwin)
linux_x86=$(sum x86_64-unknown-linux-gnu)
linux_arm=$(sum aarch64-unknown-linux-gnu)

mkdir -p "$here/Formula"
cat >"$formula.new" <<RUBY
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Chase Fiore
#
# Made by scripts/update-formula.sh from the release's SHA256SUMS; do not edit by hand.

class AnywayRoute < Formula
  desc "AES67 audio engine with a web routing page (Anyway Route)"
  homepage "https://anyway.audio/"
  license "AGPL-3.0-or-later"

  on_macos do
    # Apple silicon only: no prebuilt program for Intel Macs (build from source).
    depends_on arch: :arm64
    on_arm do
      url "$base/anyway-route-$version-aarch64-apple-darwin.tar.gz"
      sha256 "$mac_arm"
    end
  end

  on_linux do
    on_intel do
      url "$base/anyway-route-$version-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "$linux_x86"
    end
    on_arm do
      url "$base/anyway-route-$version-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "$linux_arm"
    end
  end

  def install
    bin.install "anyway-route"
    doc.install "COMMERCIAL.md", "TRADEMARKS.md", "THIRD-PARTY-NOTICES.txt"
    pkgshare.install "dist"
    prefix.install_metafiles
  end

  service do
    run [opt_bin/"anyway-route", "run"]
    keep_alive true
    process_type :interactive
    log_path var/"log/anyway-route.log"
    error_log_path var/"log/anyway-route.log"
  end

  def caveats
    common = <<~EOS
      Start it now and at each login:
        brew services start anyway-route
      The routing page's address (by address always works; by name, http://<host>.local:8080/):
        grep 'web:' #{var}/log/anyway-route.log
      There is no login on the page: anyone on your network can change the routing.
    EOS
    common + if OS.mac?
      <<~EOS
        macOS asks once whether "anyway-route" may find and connect to devices on your
        local network: allow it (System Settings, Privacy & Security, Local Network).
      EOS
    else
      <<~EOS
        For PTP's ports 319 and 320 and real-time priority (once after each upgrade):
          sudo setcap cap_net_bind_service,cap_sys_nice+ep #{opt_bin}/anyway-route
        It needs the system's ALSA library (Debian, Ubuntu, Raspberry Pi OS: libasound2).
      EOS
    end
  end

  test do
    assert_equal "anyway-route #{version}", shell_output("#{bin}/anyway-route --version").strip
  end
end
RUBY
mv -f "$formula.new" "$formula"
echo "updated: $version"
