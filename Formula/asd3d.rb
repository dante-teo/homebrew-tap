class Asd3d < Formula
  desc "Render stills and animations from portable TypeScript scenes"
  homepage "https://github.com/dante-teo/asd3d"
  url "https://github.com/dante-teo/asd3d/releases/download/v0.2.0/asd3d-0.2.0-macos-arm64.tar.gz"
  version "0.2.0"
  sha256 "a7c69b0d3b8b4c5a7defdf7d595386892ed75dc468471dbdfcbca819dbc2bbaf"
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
