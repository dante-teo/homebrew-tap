class Openretouch < Formula
  desc "Non-destructive command-line photo editor"
  homepage "https://github.com/dante-teo/openretouch"
  url "https://github.com/dante-teo/openretouch/releases/download/v0.2.0/openretouch-0.2.0-macos-arm64.tar.gz"
  sha256 "0696da5c438ab60780ff7648a89710a58c5814f46e49726aa9cf5ef5af66f789"
  license "MIT"

  depends_on arch: :arm64
  depends_on "libheif"
  depends_on :macos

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
