# Anyway Audio's Homebrew tap

    brew install anyway-audio/tap/anyway-route
    brew services start anyway-route

[Anyway Route](https://github.com/Anyway-Audio/anyway-route): an AES67 audio engine with a
routing page. The formula installs the release's prebuilt program for macOS on Apple silicon
and for Linux on x86-64 and arm64 (glibc 2.35 or later), checked against the release's
SHA256SUMS. Then follow [Getting started](https://github.com/Anyway-Audio/anyway-route/blob/main/docs/getting-started/README.md)
from "Check it is running".

- **Updated** every hour by `.github/workflows/update.yml` to the newest release (pre-releases
  included) that has the archives; the new formula is installed on Linux and macOS before it
  is committed. By hand: `sh scripts/update-formula.sh [VERSION]`.
- **The service** is Homebrew's: a launchd agent `homebrew.mxcl.anyway-route` on macOS, a
  systemd user unit on Linux; its output is in `$(brew --prefix)/var/log/anyway-route.log`.
- On Linux, PTP's ports need `setcap` once after each upgrade (the formula's caveats).

Licence: AGPL-3.0-or-later, as Anyway Route.
