class AxrossMarkdown < Formula
  include Language::Python::Virtualenv

  desc "GitHub-flavoured Markdown viewer with outline, footnotes and highlighted code"
  homepage "https://github.com/c0decave/axross-markdown"
  url "https://github.com/c0decave/axross-markdown/releases/download/v0.17.5/axross_markdown-0.17.5.tar.gz"
  sha256 "dcbbce8d60178855229f4f41dc99abe0b2e6f5c5657f0056bda41363aa5a3f80"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "cffi"
  depends_on "pillow"
  depends_on "pycparser"
  depends_on "pyqt"
  depends_on "python@3.15"

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/06/ff/7841249c247aa650a76b9ee4bbaeae59370dc8bfd2f6c01f3630c35eb134/markdown_it_py-4.2.0.tar.gz"
    sha256 "04a21681d6fbb623de53f6f364d352309d4094dd4194040a10fd51833e418d49"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/59/fc/f8d0863f8862f25602c0404d75568e89fb6b4109804645e5cdfb1be5cf56/mdit_py_plugins-0.6.1.tar.gz"
    sha256 "a2bca0f039f39dbd35fb74ae1b5f998608c437463371f0ff7f49a19a17a114d0"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  def install
    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install resources
    venv.pip_install_and_link buildpath
    # Qt bindings and Pillow come from their own Homebrew formulae.
    site_packages = Language::Python.site_packages("python3.15")
    %w[pyqt pillow cffi pycparser].each do |name|
      formula_site_packages = formula_opt_prefix(name)/site_packages
      (libexec/site_packages/"homebrew-#{name}.pth").write "#{formula_site_packages}\n"
    end
  end

  def caveats
    <<~EOS
      The Qt bindings come from Homebrew's `pyqt` (PyQt6 6.12), newer than the
      `PyQt6<6.12` cap in the package metadata (the cap is not enforced here).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/axross-mdcat --version")
    (testpath/"t.md").write "# Hello\n\n* a\n* b\n"
    assert_match "Hello", shell_output("#{bin}/axross-mdcat --color never t.md")
  end
end
