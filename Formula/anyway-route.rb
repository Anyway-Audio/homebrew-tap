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
      url "https://github.com/Anyway-Audio/anyway-route/releases/download/v0.1.0-alpha.5/anyway-route-0.1.0-alpha.5-aarch64-apple-darwin.tar.gz"
      sha256 "9e104821e195d7501b841102814caba5589a241846257d8647ab83998ce5b52f"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Anyway-Audio/anyway-route/releases/download/v0.1.0-alpha.5/anyway-route-0.1.0-alpha.5-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0a5ede78acdd29fce523addfaa0efe9a4539061d88a84e2734989a9a843eb507"
    end
    on_arm do
      url "https://github.com/Anyway-Audio/anyway-route/releases/download/v0.1.0-alpha.5/anyway-route-0.1.0-alpha.5-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9ac45b0338f2042de3528da94ea46c29b538c4edbd626477497b0b27e59be043"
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
