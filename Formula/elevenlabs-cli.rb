class ElevenlabsCli < Formula
  desc "Unofficial CLI for ElevenLabs text-to-speech API"
  homepage "https://github.com/hongkongkiwi/elevenlabs-cli"
  license "MIT"
  version "0.1.8"

  on_macos do
    on_arm do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.8/elevenlabs-cli-v0.1.8-aarch64-apple-darwin.tar.gz"
      sha256 "bdc4b779b799291bc90332a8901db24a5d743f41384907f767b34288de81c40b"
    end
    on_intel do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.8/elevenlabs-cli-v0.1.8-x86_64-apple-darwin.tar.gz"
      sha256 "4037159ea59d56bbbe9ce173149678cbb14c0ce4ddd1902eea31e881e616417d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.8/elevenlabs-cli-v0.1.8-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "14b014ea2e787e20572f77362b3096e924a4baf68322a5e00a50bd6d90b0175d"
    end
    on_intel do
      url "https://github.com/hongkongkiwi/elevenlabs-cli/releases/download/v0.1.8/elevenlabs-cli-v0.1.8-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "037b0150662458ad26f30119a24bf604dd09137debac88f94262447c489bf1ae"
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
