class Lem < Formula
  desc "Coordinate coding agents in a repository"
  homepage "https://github.com/pySilver/lem"
  url "https://github.com/pySilver/lem/archive/refs/tags/v0.4.20.tar.gz"
  version "0.4.20"
  sha256 "93017f12f58d9337442637d4de648bbc150291a99be4fdc1182260d707d04a05"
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
    (buildpath/"src/lem/build-commit").write("e2f4f4df1d55fc7a046ea057a6078265da4eabd5\n")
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
    assert_equal "e2f4f4df1d55fc7a046ea057a6078265da4eabd5", said.fetch("commit")
    assert_match "Usage: lem", shell_output("#{bin}/lem help")
    assert_empty shell_output("#{bin}/lem-hook")
  end
end
