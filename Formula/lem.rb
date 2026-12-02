class Lem < Formula
  desc "Coordinate coding agents in a repository"
  homepage "https://github.com/pySilver/lem"
  url "https://github.com/pySilver/lem/archive/refs/tags/v0.4.16.tar.gz"
  version "0.4.16"
  sha256 "e1ac831b57ebac7387028c1d8a03657313fc718114a7cad1a0a9cbe3e18daa60"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "python@3.14"

  resource "uv" do
    url "https://github.com/astral-sh/uv/releases/download/0.10.12/uv-aarch64-apple-darwin.tar.gz"
    sha256 "ae738b5661a900579ec621d3918c0ef17bdec0da2a8a6d8b161137cd15f25414"
  end

  def install
    # The commit this build is of: `lem version` prints it, and the board server tells one
    # build from another by it.
    (buildpath/"src/lem/build-commit").write("4b5df87d794abaa412c4aff41d35c816d1971ebc\n")
    ENV["UV_PROJECT_ENVIRONMENT"] = libexec.to_s
    ENV["UV_LINK_MODE"] = "copy"
    resource("uv").stage do
      uv = Pathname.pwd/"uv"
      cd buildpath do
        system uv, "sync", "--frozen", "--no-dev", "--no-editable", "--no-cache",
               "--no-python-downloads", "--python", formula_opt_bin("python@3.14")/"python3.14"
      end
    end
    bin.install_symlink libexec/"bin/lem", libexec/"bin/lem-hook"
  end

  test do
    ENV["LEM_SERVE"] = "off"
    ENV["XDG_CONFIG_HOME"] = (testpath/"config").to_s
    ENV["HOME"] = testpath.to_s
    said = JSON.parse(shell_output("#{bin}/lem version"))
    assert_equal version.to_s, said.fetch("version")
    assert_equal "4b5df87d794abaa412c4aff41d35c816d1971ebc", said.fetch("commit")
    assert_match "Usage: lem", shell_output("#{bin}/lem help")
    assert_empty shell_output("#{bin}/lem-hook")
  end
end
