class AxrossDisplayforge < Formula
  desc "Monitors, outputs and graphics cards on Linux: xrandr/arandr replacement (CLI)"
  homepage "https://github.com/c0decave/axross-displayforge"
  url "https://github.com/c0decave/axross-displayforge/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "06d7a4f4b7ffcb3bd56de179db10d54c27104048cc5211a18296b6358f52a85b"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/c0decave/axross-displayforge.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # Talks to X11 (RandR), wlroots, KDE Plasma and GNOME and reads /sys, /proc:
  # there is nothing to do on macOS.
  depends_on :linux
  depends_on "rust" => :build # MSRV 1.88

  # Only the command line program. The Qt GUI (crate displayforge-gui) needs a
  # matching Qt build and is left out on purpose.
  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")

    generate_completions_from_executable(bin/"axross-displayforge", "completions")

    mkdir "man" do
      system bin/"axross-displayforge", "man", "--dir", "."
      man1.install Dir["*.1"]
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/axross-displayforge --version")
    assert_match "axross-displayforge", shell_output("#{bin}/axross-displayforge completions bash")
  end
end
