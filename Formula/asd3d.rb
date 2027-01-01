class Asd3d < Formula
  desc "Render stills and animations from portable TypeScript scenes"
  homepage "https://github.com/dante-teo/asd3d"
  url "https://github.com/dante-teo/asd3d/releases/download/v0.3.0/asd3d-0.3.0-macos-arm64.tar.gz"
  version "0.3.0"
  sha256 "aa1a9809705cf8756fcd4c0e55a1d6ca5d9f253d8070a8c53a7f7f4b07cf8d1d"
  license "GPL-3.0-or-later"

  depends_on "ffmpeg"
  depends_on arch: :arm64
  depends_on macos: :ventura

  def install
    libexec.install "asd3d", "native"
    prefix.install "LICENSE", "licenses", "SOURCES.md"
    (bin/"asd3d").write <<~SH
      #!/bin/sh
      export ASD3D_FFMPEG="${ASD3D_FFMPEG:-#{Formula["ffmpeg"].opt_bin}/ffmpeg}"
      exec "#{libexec}/asd3d" "$@"
    SH
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/asd3d --version").strip
    system bin/"asd3d", "doctor"
    system bin/"asd3d", "init", "Film.asd3d"
    system bin/"asd3d", "validate", "Film.asd3d"
    system bin/"asd3d", "render", "Film.asd3d", "--shot", "poster",
           "--scale", "5", "--samples", "1", "--device", "cpu"
    assert_predicate testpath/"Film.renders/poster.png", :file?
  end
end
