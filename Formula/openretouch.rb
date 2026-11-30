class Openretouch < Formula
  desc "Non-destructive photo editing from the command line"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v0.1.0/openretouch-0.1.0-macos-arm64.tar.gz"
  sha256 "d6402068f010b42c699feb4b890d5692bad61951ef877dd1af4ac0168a23f683"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "libheif"

  def install
    bin.install "openretouch"
    prefix.install "LICENSE"
  end

  test do
    assert_equal "openretouch #{version}", shell_output("#{bin}/openretouch --version").strip

    doctor = JSON.parse(shell_output("#{bin}/openretouch --json doctor"))
    assert_equal "ok", doctor.fetch("status")
    assert doctor.dig("result", "data", "libheif")

    project = testpath/"test.orp"
    system bin/"openretouch", "--project", project, "project", "create"
    system bin/"openretouch", "--project", project, "project", "validate"
  end
end
