class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v2.8.0/openretouch-2.8.0-macos-arm64-homebrew.tar.gz"
  version "2.8.0"
  sha256 "de16447edce9b8e4fdf5bf43f4c76b294d3182f62851fac96eff7d308bec5af7"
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
      Portrait imports with "portrait": true save projects in format 2.
      Older versions cannot open them. See the guide before importing:
      https://github.com/dante-teo/openretouch/blob/v#{version}/docs/portrait-restoration.md

      Quality now requires Kandinsky ImageSR 2.0 Full 4B. Install its weights separately.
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
    assert_includes shell_output("#{bin}/openretouch external accept-portrait --help"), "accept-portrait"
    help = shell_output("#{bin}/openretouch export --help")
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
