class ElevenlabsCli < Formula
  desc "Unofficial CLI for ElevenLabs text-to-speech API"
  homepage "https://github.com/hongkongkiwi/elevenlabs-cli"
  license "MIT"
  version "0.1.7"

  on_macos do
    on_arm do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.7/elevenlabs-cli-v0.1.7-aarch64-apple-darwin.tar.gz"
      sha256 "74ca73419ef7f27ea980f69a7e0ed24338be6a4e3d2a5dd5bd1385dc0c0d3918"
    end
    on_intel do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.7/elevenlabs-cli-v0.1.7-x86_64-apple-darwin.tar.gz"
      sha256 "aa4a6af00f851f0d456e372ba2a692e5e20e69436217def91fcf07b438f23a9e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.7/elevenlabs-cli-v0.1.7-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0a9430d3599cd986eebff38c6848f4a24687c7a11759b900cca65453b4ef9008"
    end
    on_intel do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.7/elevenlabs-cli-v0.1.7-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fe86945c8a4c402c18c2325028e678bd82d4947cd91a927cba4f7b2048f32335"
    end
  end

  def install
    bin.install "elevenlabs-cli"
  end

  test do
    # Every release prints the crate version 0.1.0, not the release tag.
    assert_match "elevenlabs ", shell_output("#{bin}/elevenlabs-cli --version").strip
  end
end
