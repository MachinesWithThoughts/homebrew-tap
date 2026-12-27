class MwtSessions < Formula
  include Language::Python::Virtualenv

  desc "Browse and resume saved AI coding sessions in the terminal"
  homepage "https://github.com/MachinesWithThoughts/mwt-sessions"
  url "https://github.com/MachinesWithThoughts/mwt-sessions/releases/download/mwt-sessions_v00.00.10/mwt-sessions-v00.00.10.tar.gz"
  sha256 "a21ea4b405bdcd1ea6b1354a2811882013f55dad981e29d3f575ece74294b88b"
  license "MIT"

  depends_on "python"

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/45/98/7a1a5f31fd5c7ba93e963b168e244b8e3dd705b3d2a718e3c3307583bf57/linkify_it_py-2.2.0.tar.gz"
    sha256 "907acd2d17ac1fbb9ddb62c8957ccbd6158cac602231a15c3b0cd1e215f03cee"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/ad/a4/77a4e1be19fd9b08993c76d5e54979ac836b327754f1f5fecfed1b56cc67/mdit_py_plugins-0.7.0.tar.gz"
    sha256 "26d2179227aaf4d1dc7acffe7a738cbd15cade6b5a61cff0a2cbf9fed93efede"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/00/21/39a76b01bd5eea82a04baaca7580e105d8c59450df03998345bb2cfb307b/textual-8.2.8.tar.gz"
    sha256 "3f106a9fbc73e39dd266c9712432087de78a6d644084c7c241d6a25c3169115b"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  def install
    venv = virtualenv_create(libexec, "python3", system_site_packages: false)
    venv.pip_install resources
    libexec.install "mwt-sessions.py"
    (bin/"mwt-sessions").write_env_script libexec/"bin/python", [libexec/"mwt-sessions.py"], {}
    (bin/"sessions").make_symlink "mwt-sessions"
  end

  test do
    assert_match "mwt-sessions v#{version}", shell_output("#{bin}/mwt-sessions --version")
    assert_match "mwt-sessions v#{version}", shell_output("#{bin}/sessions --version")
    assert_equal "mwt-sessions", (bin/"sessions").readlink.to_s
    system libexec/"bin/python", "-c", "import sys; assert sys.version_info >= (3, 11); from textual.app import App"
    fixture = testpath/"fixtures"
    session = fixture/"cline/data/sessions/demo/demo.json"
    session.dirname.mkpath
    session.write JSON.generate(session_id: "demo", cwd: testpath.to_s,
                                metadata: { title: "Verify Homebrew session discovery" })
    ENV["CLINE_SESSION_DATA_DIR"] = (testpath/"wrong-store").to_s
    ENV["CLINE_DB_DATA_DIR"] = (testpath/"wrong-db").to_s
    flags = %w[codex claude opencode omp cline].flat_map { |tool| ["--#{tool}-home", fixture/tool] }
    flags += ["--cline-data-dir", fixture/"cline/data", "--json"]
    output = Utils.safe_popen_read(bin/"mwt-sessions", *flags)
    rows = JSON.parse(output)
    assert_equal ["cline"], rows.map { |row| row.fetch("tool") }
    assert_equal "demo", rows.first.fetch("id")
    assert_equal "Verify Homebrew session discovery", rows.first.fetch("title")
    assert_equal testpath.to_s, rows.first.fetch("directory")
    alias_output = Utils.safe_popen_read(bin/"sessions", *flags)
    assert_equal rows, JSON.parse(alias_output)
  end
end
