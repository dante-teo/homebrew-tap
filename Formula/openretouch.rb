class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v2.15.0/openretouch-2.15.0-macos-arm64-homebrew.tar.gz"
  version "2.15.0"
  sha256 "765f498aa0a520a81d5decb446139007c716d34f54f3e1f40a66c4995aafc575"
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

      Set landmarks.type to refine for offline asdRefine Mini V5 on macOS.
      Use a full stage 0 original and an unrefined sRGB PNG imported with portrait:true.
      The separate automatic point workflow still requires MediaPipe.
      Back up projects before saving a Mini V5 review. This writes format 5,
      which OpenRetouch 2.12 and earlier cannot open.
      https://github.com/dante-teo/openretouch/blob/v#{version}/docs/portrait-restoration.md

      Run openretouch doctor --fast to check your local NMKD model and ONNX Runtime.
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
    refute_includes modes, "face_mesh"
    assert_includes portrait.to_json, "asdRefine Mini V5"
    assert_predicate prefix/"licenses/opencv4/LICENSE", :file?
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

    assert_includes shell_output("#{bin}/openretouch doctor --help"), "--fast"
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
