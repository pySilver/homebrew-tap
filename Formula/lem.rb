class Lem < Formula
  desc "Coordinate coding agents in a repository"
  homepage "https://github.com/pySilver/lem"
  url "https://github.com/pySilver/lem/archive/refs/tags/v0.4.15.tar.gz"
  version "0.4.15"
  sha256 "2a8c02efb22cc22b872296c92efc91a7ea737603cc09ed26c04a9b7f10ef79a7"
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
    (buildpath/"src/lem/build-commit").write("fbec36c719b4a1083c0cf9642aad264b23ed276b\n")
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
    assert_equal "fbec36c719b4a1083c0cf9642aad264b23ed276b", said.fetch("commit")
    assert_match "Usage: lem", shell_output("#{bin}/lem help")
    assert_empty shell_output("#{bin}/lem-hook")
  end
end
