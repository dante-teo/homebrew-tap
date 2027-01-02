class Asd2d < Formula
  desc "Animate TypeScript characters and render transparent 2D sequences"
  homepage "https://github.com/dante-teo/asdtoon"
  url "https://github.com/dante-teo/asdtoon/releases/download/v0.5.0/asd2d-0.5.0-macos-arm64.tar.gz"
  version "0.5.0"
  sha256 "1139bf433731f99c620bae1320ac99ca3cd916036d6c18c814af3a53badd1984"
  license "MIT"

  depends_on "ffmpeg"
  depends_on "node@24"
  depends_on arch: :arm64
  depends_on :macos

  def install
    libexec.install Dir["*"]
    (bin/"asd2d").write <<~SH
      #!/bin/sh
      export PATH="#{Formula["ffmpeg"].opt_bin}:$PATH"
      exec "#{Formula["node@24"].opt_bin}/node" "#{libexec}/dist/cli.js" "$@"
    SH
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/asd2d --version").strip
    assert JSON.parse(shell_output("#{bin}/asd2d doctor --json")).fetch("ffmpeg")
    system bin/"asd2d", "init", "Test.asd2d"
    result = JSON.parse(shell_output("#{bin}/asd2d render Test.asd2d --shot hello --frames 1:2 --json"))
    assert_equal 2, result.fetch("timings").length
    system bin/"asd2d", "verify", result.fetch("manifest")
  end
end
