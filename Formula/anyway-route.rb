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
      url "https://github.com/Anyway-Audio/anyway-route/releases/download/v0.1.0-beta.9/anyway-route-0.1.0-beta.9-aarch64-apple-darwin.tar.gz"
      sha256 "c32a8ecc51ebf805e7420ed3f87774897a657017f9d2e6a4b818fac945706594"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Anyway-Audio/anyway-route/releases/download/v0.1.0-beta.9/anyway-route-0.1.0-beta.9-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c498c984b89e658313cdc0d5e26c1c757ab69b7342fb66c9bf36789079af10a5"
    end
    on_arm do
      url "https://github.com/Anyway-Audio/anyway-route/releases/download/v0.1.0-beta.9/anyway-route-0.1.0-beta.9-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "548e45fc30a938bd2096b7de0bc862187d8c71b34e4e8dd8d32a73ef791ee344"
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
