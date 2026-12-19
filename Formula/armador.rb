class Armador < Formula
  desc "Single entry point for an Apple app's build, test and release tooling"
  homepage "https://github.com/kikeenrique/armador"
  version "0.1.5"
  license "MIT"

  # Suffixed tags (-beta.N, -rc.N) are GitHub prereleases, which the default strategy skips.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-[\w.]+)?)$/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]

        release["tag_name"]&.[](regex, 1)
      end
    end
  end

  # The macOS archive is Apple silicon only, Developer ID signed and notarized. The Linux archives are
  # fully static (musl) and need no glibc of a given version.
  on_macos do
    on_arm do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.5/armador-aarch64-apple-darwin.tar.gz"
      sha256 "5478722daf7a7e98212404515b6b7481f2bca58e2a95f25aa5cc49f75c969d92"
    end

    depends_on arch: :arm64
    depends_on macos: :sonoma
    # armador drives xcodebuild, simctl and the other Xcode tools; it builds nothing at install time.
    depends_on xcode: :run
  end

  on_linux do
    on_arm do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.5/armador-aarch64-unknown-linux-musl.tar.gz"
      sha256 "491adb48d5493f6970eb77fd1bcb29cbe7f05f6a2db7a08676fb23000325550f"
    end
    on_intel do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.5/armador-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4e762bca0043fd27e34bdd8188519b282de4b6f809d369db0a675b03ba430b87"
    end
  end

  def install
    # The macOS binary is signed with a Developer ID and notarized: install as-is, never modify or
    # re-sign. The binary finds its support bundle beside its real file, through the bin/ symlink,
    # so everything it loads at run time stays together in libexec.
    libexec.install "armador"
    libexec.install Dir["Armador_ArmadorSupport.*"]
    libexec.install "lib" if File.directory?("lib")
    bin.install_symlink libexec/"armador"
    pkgshare.install "ThirdParty", "license"
  end

  test do
    assert_equal "armador #{version}", shell_output("#{bin}/armador --version").strip
    # The support bundle is only found if it sits beside the real executable behind the bin/ symlink.
    ENV["MISE_PROJECT_ROOT"] = testpath
    system bin/"armador", "support-write"
    system bin/"armador", "support-check"
    assert_path_exists testpath/".armador/wow.md"
  end
end
