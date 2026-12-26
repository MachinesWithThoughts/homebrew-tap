class MwtJv < Formula
  desc "Interactive JSON terminal viewer with tree and table views"
  homepage "https://github.com/MachinesWithThoughts/mwt-jv"
  url "https://github.com/MachinesWithThoughts/mwt-jv/archive/refs/tags/mwt-jv_v0.1.8.tar.gz"
  sha256 "08eddd0f5a75406e4a6b564d86e219d290b2375a17946e805e343b7f0c5f2de6"
  license "MIT"

  depends_on "rust" => :build

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "examples/demo.json", "configuration.example.json"
    (pkgshare/"themes").install "themes/NOTICE.md", "themes/LICENSE-Gogh-MIT"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mwt-jv --version")
    config = testpath/"configuration.json"
    system bin/"mwt-jv", "--config", config, "--init-config"
    configuration = JSON.parse(config.read)
    assert_equal 1, configuration.fetch("schema_version")
    example = JSON.parse((pkgshare/"configuration.example.json").read)
    assert_equal configuration.fetch("schema_version"), example.fetch("schema_version")
    (testpath/"invalid.json").write("{invalid")
    output = shell_output("#{bin}/mwt-jv --config #{config} #{testpath}/invalid.json 2>&1", 1)
    assert_match "Invalid JSON", output
    assert_match "line 1 column 2", output
    assert_path_exists pkgshare/"demo.json"
    assert_path_exists pkgshare/"themes/NOTICE.md"
    assert_path_exists pkgshare/"themes/LICENSE-Gogh-MIT"
  end
end
