# Generated from release checksums by scripts/release.sh.
class Riginfo < Formula
  desc "Show system information and terminal artwork on macOS and Linux"
  homepage "https://github.com/obliqueco/riginfo"
  version "0.1.1"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/obliqueco/riginfo/releases/download/v0.1.1/riginfo-macos-arm64.tar.gz"
    sha256 "718bb2ec5b461661080647b61bc430b5f2f61ac4d092948c92af1299d914e45d"
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/obliqueco/riginfo/releases/download/v0.1.1/riginfo-linux-arm64.tar.gz"
      sha256 "7ab72806c14e228f974df8953ff06164032707e6d9b25570f967c9b02646d62c"
    else
      url "https://github.com/obliqueco/riginfo/releases/download/v0.1.1/riginfo-linux-x86_64.tar.gz"
      sha256 "bcdd3575af7aa4f57e1324b1df9fc4f600928676759ac59dd754d2dbb77a74eb"
    end
  end

  def install
    bin.install "riginfo"
    pkgshare.install "examples"
  end

  test do
    assert_equal "riginfo #{version}", shell_output("#{bin}/riginfo --version").strip
    assert_match "os", shell_output("#{bin}/riginfo --no-config --modules os --json")
  end
end
