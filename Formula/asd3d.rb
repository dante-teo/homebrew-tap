class Asd3d < Formula
  desc "Render stills and animations from portable TypeScript scenes"
  homepage "https://github.com/dante-teo/asd3d"
  url "https://github.com/dante-teo/asd3d/releases/download/v0.1.2/asd3d-0.1.2-macos-arm64.tar.gz"
  version "0.1.2"
  sha256 "fe479ac65064be700be4df4c83a64089e597219d0608cea7cc865caae18a087f"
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
