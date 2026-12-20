#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Chase Fiore

# Taps this checkout, checks the formula's style and audit, installs it, runs its test and
# removes it. On a GitHub runner (Linux: Homebrew is in /home/linuxbrew), or any machine with
# Homebrew.
set -eu
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1
if [ "$(uname -s)" = Linux ]; then
  [ -x /home/linuxbrew/.linuxbrew/bin/brew ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  sudo apt-get update -qq && sudo apt-get install -y -qq libasound2t64 2>/dev/null || sudo apt-get install -y -qq libasound2
fi
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
git clone -q "$here" "$tmp/tap"
cp "$here/Formula/anyway-route.rb" "$tmp/tap/Formula/anyway-route.rb"
git -C "$tmp/tap" -c user.name=test -c user.email=test@example.com commit -q -am "test" || true
brew tap anyway-audio/tap "$tmp/tap"
# Homebrew's tap trust: `brew install anyway-audio/tap/anyway-route` trusts the formula by
# itself; audit and style before it need it given. (An older Homebrew has no `brew trust`.)
if brew help trust >/dev/null 2>&1; then brew trust --formula anyway-audio/tap/anyway-route; fi
brew style anyway-audio/tap/anyway-route
brew audit --strict --online anyway-audio/tap/anyway-route
brew install anyway-audio/tap/anyway-route
"$(brew --prefix)/bin/anyway-route" --version
brew test anyway-audio/tap/anyway-route
brew uninstall anyway-route
brew untap anyway-audio/tap
echo "formula: installed, tested and removed"
