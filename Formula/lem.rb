class Lem < Formula
  desc "Coordinate coding agents in a repository"
  homepage "https://github.com/pySilver/lem"
  url "https://github.com/pySilver/lem/archive/b2393412fcd8de4d4875ddd746095197ac40831c.tar.gz"
  version "0.3.1.1"
  sha256 "0ce6b50e2417b03b303a6a98e116a831a3005a462edf028dd82dd8ab48238fc5"
  license "MIT"

  depends_on "uv" => :build
  depends_on "python@3.14"

  def install
    # The commit this build is of: `lem version` prints it, and the board server tells one
    # build from another by it.
    (buildpath/"src/lem/build-commit").write("b2393412fcd8de4d4875ddd746095197ac40831c\n")
    ENV["UV_PROJECT_ENVIRONMENT"] = libexec.to_s
    ENV["UV_LINK_MODE"] = "copy"
    system "uv", "sync", "--frozen", "--no-dev", "--no-editable", "--no-cache",
           "--no-python-downloads", "--python", Formula["python@3.14"].opt_bin/"python3.14"
    bin.install_symlink libexec/"bin/lem"
  end

  test do
    ENV["LEM_SERVE"] = "off"
    ENV["XDG_CONFIG_HOME"] = (testpath/"config").to_s
    ENV["HOME"] = testpath.to_s
    said = JSON.parse(shell_output("#{bin}/lem version"))
    assert_equal "b2393412fcd8de4d4875ddd746095197ac40831c"[0, 7], said.fetch("commit")[0, 7]
    assert_match "project", shell_output("#{bin}/lem help")
  end
end
