# Generated from release checksums by scripts/release.sh.
# GitHub requires authentication to fetch private release assets.
class RiginfoRelease < AbstractFileDownloadStrategy
  def fetch(timeout: nil)
    return if cached_location.exist?

    temporary_path.dirname.mkpath
    gh = which("gh", ORIGINAL_PATHS) || raise("Install GitHub CLI and run gh auth login first")
    system_command! gh, args: ["release", "download", "v#{version}", "--repo", "TheoSlater/riginfo",
                                 "--pattern", File.basename(url), "--output", temporary_path.to_s, "--clobber"]
    temporary_path.rename(cached_location)
  end
end

class Riginfo < Formula
  desc "Show system information and terminal artwork on macOS and Linux"
  homepage "https://github.com/TheoSlater/riginfo"
  version "0.1.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/TheoSlater/riginfo/releases/download/v0.1.0/riginfo-macos-arm64.tar.gz", using: RiginfoRelease
    sha256 "527c523f4a8c1b880ab7e973ebc2bc1c3fe54e3f2339deaef6cdf7cbd992d304"
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/TheoSlater/riginfo/releases/download/v0.1.0/riginfo-linux-arm64.tar.gz", using: RiginfoRelease
      sha256 "3922ef36a7e13bcea0cea70d2476156dbd4c2dfbc75e3816ab0dbed2f4768a66"
    else
      url "https://github.com/TheoSlater/riginfo/releases/download/v0.1.0/riginfo-linux-x86_64.tar.gz", using: RiginfoRelease
      sha256 "28e3251183f7c00357329daac1980aa34b055861183ec94212b02a77b21a17e3"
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
