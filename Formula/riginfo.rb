# Generated from release checksums by scripts/release.sh.
class Riginfo < Formula
  desc "Show system information and terminal artwork on macOS and Linux"
  homepage "https://github.com/obliqueco/riginfo"
  version "0.1.2"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/obliqueco/riginfo/releases/download/v0.1.2/riginfo-macos-arm64.tar.gz"
    sha256 "296df9614af9b9ed444a73189f0295a67d273bbe210ae5eb9dcf840ea2375f73"
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/obliqueco/riginfo/releases/download/v0.1.2/riginfo-linux-arm64.tar.gz"
      sha256 "9bd23181da21da7543c4d8c86e72699079e50a4e25b9ebfde3691fd4b13296d5"
    else
      url "https://github.com/obliqueco/riginfo/releases/download/v0.1.2/riginfo-linux-x86_64.tar.gz"
      sha256 "311edf2543299ff38e8557eed74180ca05cbbe93c79966fdca82a7e386981175"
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
