class AxrossAmp < Formula
  desc "Music player with gapless playback, equalizer, visualizations and internet radio"
  homepage "https://github.com/c0decave/axross-amp"
  url "https://github.com/c0decave/axross-amp/archive/refs/tags/v0.17.5.tar.gz"
  sha256 "4346543e49f71160a8a5ae9ba3304504694c3fc4b95474f5e18d7c47803ce036"
  license "Apache-2.0"
  head "https://github.com/c0decave/axross-amp.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # MSRV of axross-amp is 1.95 (egui/eframe 0.37). Homebrew's `rust` is far
  # newer (checked 2026-11-30: 1.100.1), so no versioned toolchain is needed.
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "opus"

  on_linux do
    depends_on "alsa-lib"
    depends_on "fontconfig"
    depends_on "libx11"
    depends_on "libxcursor"
    depends_on "libxi"
    depends_on "libxkbcommon"
    depends_on "libxrandr"
    depends_on "vulkan-loader"
    depends_on "wayland"
  end

  def install
    # The distribution build of upstream's PACKAGING.md: no update check (brew
    # upgrades it) and Homebrew's libopus; https keeps the built-in roots.
    ENV["OPUS_LIB_DIR"] = Formula["opus"].opt_lib
    system "cargo", "install", "--no-default-features", "--features", "webpki-roots", *std_cargo_args
  end

  def caveats
    <<~EOS
      axross-amp moves itself into the background unless started with
      --foreground (-F). It does not check GitHub for updates: brew upgrades it.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/axross-amp --version")
  end
end
