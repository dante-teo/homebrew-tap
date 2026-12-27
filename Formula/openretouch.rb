class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v2.12.0/openretouch-2.12.0-macos-arm64-homebrew.tar.gz"
  version "2.12.0"
  sha256 "39a8e2a1f096f87b00d4acd537b48a0be2b9a9484f8243e781771fe4603469e8"
  license "MIT"

  depends_on arch: :arm64
  depends_on "libheif"
  depends_on :macos

  def install
    bin.install "openretouch", "openretouch-upscale"
    pkgshare.install "examples", "spikes"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.md", "Cargo.lock", "licenses"
  end

  def caveats
    <<~EOS
      Use export --review to inspect a delivery and revisit saved locations.
      https://github.com/dante-teo/openretouch/blob/v#{version}/docs/export-review.md

      Default portrait detection requires separately installed MediaPipe files.
      The refine mode now aligns local details across the frame without face detection.
      For the 2.11.0 two-pass workflow, change landmarks.type from refine to face_mesh.
      The face_mesh mode needs opaque PNGs, ImageMagick 7 and Python FaceMesh.
      Set OPENRETOUCH_REFINE_PYTHON to the interpreter path for that mode.
      Saving a refined review requires project format 4, even before acceptance.
      Keep a copy first if you need to use OpenRetouch 2.9.0 or earlier.
      Portrait imports require format 2 and saved regional sources require format 3.
      https://github.com/dante-teo/openretouch/blob/v#{version}/docs/portrait-restoration.md

      Quality requires Kandinsky ImageSR 2.0 Full 4B. Install its weights separately.
      See #{pkgshare}/examples/upscale.md for Fast and Quality instructions.
      Open #{pkgshare}/examples/upscale-editor.html to adjust AI strength by region.
    EOS
  end

  test do
    assert_predicate bin/"openretouch-upscale", :executable?
    assert_predicate pkgshare/"examples/nmkd-upscale.md", :file?
    assert_predicate pkgshare/"examples/setup-kandinsky.sh", :file?
    assert_predicate pkgshare/"examples/upscale.md", :file?
    assert_includes shell_output("#{bin}/openretouch external portrait --help"), "portrait"
    portrait = JSON.parse(shell_output("#{bin}/openretouch --json schema portrait-request")).dig("result", "data")
    assert_equal "automatic", portrait.dig("properties", "landmarks", "default", "type")
    modes = portrait.dig("$defs", "PortraitLandmarks", "oneOf").map { |m| m.dig("properties", "type", "const") }
    assert_includes modes, "refine"
    assert_includes modes, "face_mesh"
    assert_includes shell_output("#{bin}/openretouch external accept-portrait --help"), "accept-portrait"
    assert_includes shell_output("#{bin}/openretouch review export --help"), "--reuse-regions"
    assert_includes shell_output("#{bin}/openretouch external preview --help"), "preview"
    assert_includes shell_output("#{bin}/openretouch inspect upscale --help"), "--strengths"
    help = shell_output("#{bin}/openretouch export --help")
    assert_includes help, "--review"
    assert_includes help, "fast, quality"
    assert_predicate pkgshare/"examples/upscale-editor.html", :file?
    %w[--upscale-strength --upscale-level --upscale-creativity].each do |flag|
      assert_includes help, flag
    end
    assert_equal "openretouch #{version}", shell_output("#{bin}/openretouch --version").strip

    cd testpath do
      system bin/"openretouch", "skill", "install"
      skill = testpath/".agents/skills/photo-retoucher/SKILL.md"
      assert_predicate skill, :file?
      capabilities = JSON.parse(shell_output("#{bin}/openretouch --json capabilities")).dig("result", "data")
      %w[category_query schema_query].each do |query|
        assert_includes skill.read.lines.map(&:chomp), "openretouch #{capabilities.fetch(query)}"
      end
    end

    assert_predicate pkgshare/"spikes/benchmark/benchmark.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/review.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_style.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_harmonization.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_texture.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_repair.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_hair.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_liquify.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_photographic.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_external.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/baseline-v0.3.0.json", :file?

    doctor = JSON.parse(shell_output("#{bin}/openretouch --json doctor"))
    assert_equal "ok", doctor.fetch("status")
    assert doctor.dig("result", "data", "libheif")

    project = testpath/"test.json"
    system bin/"openretouch", "--project", project, "project", "create"
    system bin/"openretouch", "--project", project, "project", "validate"
    assert_predicate project, :file?
    system bin/"openretouch", "--project", project, "review", "batch", "--json"
    system bin/"openretouch", "--json", "schema", "correction-trial-request"
    assert_predicate pkgshare/"spikes/benchmark/validate_correction.py", :file?
    system bin/"openretouch", "--project", project, "styles", "list", "--json"
  end
end
