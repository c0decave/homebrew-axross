class AxrossAmp < Formula
  desc "Music player with gapless playback, equalizer, visualizations and internet radio"
  homepage "https://github.com/c0decave/axross-amp"
  url "https://github.com/c0decave/axross-amp/archive/refs/tags/v0.17.4.tar.gz"
  sha256 "be0817f81807cfcf419b1604fb6ca8e83667eacb8c6516dd8b0cd402501c473c"
  license "Apache-2.0"
  head "https://github.com/c0decave/axross-amp.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # MSRV of axross-amp is 1.95 (egui/eframe 0.37). Homebrew's `rust` is far
  # newer (checked 2026-11-30: 1.100.1), so no versioned toolchain is needed.
  depends_on "cmake" => :build # libopus is built from its sources
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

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
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      axross-amp moves itself into the background unless started with
      --foreground (-F). To avoid GitHub update checks, set
      AXROSS_AMP_NO_UPDATE_CHECK=1 in the environment you start it from.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/axross-amp --version")
  end
end
