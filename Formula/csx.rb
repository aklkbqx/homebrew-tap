class Csx < Formula
  include Language::Python::Shebang

  desc "Switch between Codex accounts and compare their remaining quota"
  homepage "https://csx.aklkbqx.com/"
  url "https://github.com/aklkbqx/csx/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "0cf6192963228e79d5ab64357baaf80320860790dda08b31e2bb859593bef68d"
  license "MIT"

  depends_on :macos
  depends_on "python@3.14"

  on_arm do
    resource "codex-auth" do
      url "https://registry.npmjs.org/@loongphy/codex-auth-darwin-arm64/-/codex-auth-darwin-arm64-0.4.1.tgz"
      sha256 "a37b19e78401d1766ff544a569bf420af8db82feea65852a20557e37de20b51f"
    end
    resource "codex-auth-compat" do
      url "https://registry.npmjs.org/@loongphy/codex-auth-darwin-arm64/-/codex-auth-darwin-arm64-0.2.10.tgz"
      sha256 "0ea16a9066486a36d2bc948a030b0448d57f93db8c2e39565fada2106b8f699b"
    end
  end

  on_intel do
    resource "codex-auth" do
      url "https://registry.npmjs.org/@loongphy/codex-auth-darwin-x64/-/codex-auth-darwin-x64-0.4.1.tgz"
      sha256 "141598c027440beb1e17eb3c1d7ac257000125b25f186edf074026561ba8564f"
    end
    resource "codex-auth-compat" do
      url "https://registry.npmjs.org/@loongphy/codex-auth-darwin-x64/-/codex-auth-darwin-x64-0.2.10.tgz"
      sha256 "fa98a8bf0d38907fc21f20180aab48e888050990c26ab5082c8287f9304b4c08"
    end
  end

  def install
    rewrite_shebang detected_python_shebang, "csx"
    libexec.install "csx", "console"
    resources.each do |provider|
      arch = Hardware::CPU.arm? ? "arm64" : "x64"
      package = "codex-auth-darwin-#{arch}"
      (libexec/"providers"/provider.version/"node_modules/@loongphy"/package).install provider
    end
    bin.install_symlink libexec/"csx"
  end

  def caveats
    <<~EOS
      CSX needs the Codex CLI. Add each account with:
        csx login
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/csx --version")
    assert_match "Research", shell_output("#{bin}/csx --demo")
    system formula_opt_bin("python@3.14")/"python3.14", "-c", <<~PYTHON
      import subprocess, sys
      sys.path.insert(0, "#{libexec}")
      from console import providers
      for path, version in ((providers.CURRENT, "0.4.1"), (providers.COMPAT, "0.2.10")):
          found = subprocess.check_output([path, "--version"], text=True)
          assert found.strip() == f"codex-auth {version}", found
    PYTHON
  end
end
