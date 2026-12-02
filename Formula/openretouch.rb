class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v0.12.0/openretouch-0.12.0-macos-arm64-homebrew.tar.gz"
  version "0.12.0"
  sha256 "5bba87ad00305f84944d354bacafbcb4d1ba8f1ae493079c91e739f224cf90df"
  license "MIT"

  depends_on arch: :arm64
  depends_on "libheif"
  depends_on :macos

  def install
    bin.install "openretouch"
    pkgshare.install "docs", "examples", "skills", "spikes"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.md", "Cargo.lock", "licenses"
  end

  test do
    assert_equal "openretouch #{version}", shell_output("#{bin}/openretouch --version").strip

    assert_predicate pkgshare/"spikes/benchmark/benchmark.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/review.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_style.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_harmonization.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_texture.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_repair.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_hair.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/validate_liquify.py", :file?
    assert_predicate pkgshare/"spikes/benchmark/baseline-v0.3.0.json", :file?

    doctor = JSON.parse(shell_output("#{bin}/openretouch --json doctor"))
    assert_equal "ok", doctor.fetch("status")
    assert doctor.dig("result", "data", "libheif")

    project = testpath/"test.orp"
    system bin/"openretouch", "--project", project, "project", "create"
    system bin/"openretouch", "--project", project, "project", "validate"
    system bin/"openretouch", "--project", project, "review", "batch", "--json"
    system bin/"openretouch", "--project", project, "styles", "list", "--json"
  end
end
