class Armador < Formula
  desc "Single entry point for an Apple app's build, test and release tooling"
  homepage "https://github.com/kikeenrique/armador"
  version "0.1.0"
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
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.0/armador-aarch64-apple-darwin.tar.gz"
      sha256 "e09416e8f06780a040d7901aa30dfad3e5064d8938d2b35bea08179e577e997e"
    end

    depends_on arch: :arm64
    depends_on macos: :sonoma
    # armador drives xcodebuild, simctl and the other Xcode tools; it builds nothing at install time.
    depends_on xcode: :run
  end

  on_linux do
    on_arm do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.0/armador-aarch64-unknown-linux-musl.tar.gz"
      sha256 "690f169471dc15bc100bb4fe929fbc680b0d116daa11b58a1f2abc7fc0a07b0f"
    end
    on_intel do
      url "https://github.com/kikeenrique/armador/releases/download/v0.1.0/armador-x86_64-unknown-linux-musl.tar.gz"
      sha256 "46c4743ccb2f3b403945f40646bdf755f9344f43cf62eecb47c5981996f41c8f"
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
