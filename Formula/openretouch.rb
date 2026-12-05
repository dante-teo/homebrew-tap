class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v1.1.1/openretouch-1.1.1-macos-arm64-homebrew.tar.gz"
  version "1.1.1"
  sha256 "7f7a3e8e316e3bac70ebd64b2a53aa9a009a24ffc337097fabc7ad7084c963d0"
  license "MIT"

  depends_on arch: :arm64
  depends_on "libheif"
  depends_on :macos

  def install
    bin.install "openretouch"
    pkgshare.install "examples", "spikes"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.md", "Cargo.lock", "licenses"
  end

  test do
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

    project = testpath/"test.orp"
    system bin/"openretouch", "--project", project, "project", "create"
    system bin/"openretouch", "--project", project, "project", "validate"
    system bin/"openretouch", "--project", project, "project", "size", "--json"
    system bin/"openretouch", "--project", project, "project", "clean", "--dry-run", "--json"
    system bin/"openretouch", "--project", project, "review", "batch", "--json"
    system bin/"openretouch", "--json", "schema", "correction-trial-request"
    assert_predicate pkgshare/"spikes/benchmark/validate_correction.py", :file?
    system bin/"openretouch", "--project", project, "styles", "list", "--json"
  end
end
