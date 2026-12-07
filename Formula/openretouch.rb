class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v2.1.0/openretouch-2.1.0-macos-arm64-homebrew.tar.gz"
  version "2.1.0"
  sha256 "9f7de4adb2e6e6744d7b7ca946f03382ae87d9767af80bfac0d138ec2398863c"
  license "MIT"

  depends_on arch: :arm64
  depends_on "libheif"
  depends_on :macos

  def install
    bin.install "openretouch", "openretouch-upscale"
    pkgshare.install "examples", "spikes"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.md", "Cargo.lock", "licenses"
  end

  test do
    assert_predicate bin/"openretouch-upscale", :executable?
    assert_predicate pkgshare/"examples/nmkd-upscale.md", :file?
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
