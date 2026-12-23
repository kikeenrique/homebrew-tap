class Armador < Formula
  desc "Single entry point for an Apple app's build, test and release tooling"
  homepage "https://github.com/kikeenrique/armador"
  version "0.1.8"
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
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.8/armador-aarch64-apple-darwin.tar.gz"
      sha256 "f85b9713049b372e67424344e969bbb9adcf5ddf02cfe813be79fff7df4ae6be"
    end

    depends_on arch: :arm64
    depends_on macos: :sonoma
    # armador drives xcodebuild, simctl and the other Xcode tools; it builds nothing at install time.
    depends_on xcode: :run
  end

  on_linux do
    on_arm do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.8/armador-aarch64-unknown-linux-musl.tar.gz"
      sha256 "3efba790123670278c7a866dde5ca3c52106a282d16733968f35469de7a0060f"
    end
    on_intel do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.8/armador-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4eb4f04f54c02bd73b0c68cb9d845acde41c6ab4f3e311ed90f2c014c31fd746"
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
