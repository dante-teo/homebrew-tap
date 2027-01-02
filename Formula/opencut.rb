class Opencut < Formula
  desc "Video editing CLI for coding agents with TypeScript timelines"
  homepage "https://github.com/dante-teo/opencut"
  url "https://github.com/dante-teo/opencut/releases/download/v2.0.0/opencut-cli-2.0.0-macos-arm64.tgz"
  sha256 "f9ac44afd5318a3b46be6d5aae6a7e1d8f15596737c25ec8ee8d03e3eae4d836"
  version "2.0.0"
  license "MIT"

  depends_on "ffmpeg"
  depends_on "node@24"
  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    libexec.install Dir["*"]
    (bin/"opencut").write <<~SH
      #!/bin/sh
      export PATH="#{Formula["ffmpeg"].opt_bin}:$PATH"
      exec "#{Formula["node@24"].opt_bin}/node" "#{libexec}/dist/index.js" "$@"
    SH
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/opencut --version").strip
    shown = JSON.parse(shell_output("#{bin}/opencut skills show --json"))
    assert_equal "video-editor", shown.fetch("name")
    refute_predicate testpath/".agents", :exist?
    assert_match "# OpenCut CLI", shell_output("#{bin}/opencut skills show --reference references/cli.md")
    skill = JSON.parse(shell_output("#{bin}/opencut skills install --json"))
    assert_equal "installed", skill.fetch("status")
    assert_equal shown.fetch("content"), (testpath/".agents/skills/video-editor/SKILL.md").read
    doctor = JSON.parse(shell_output("#{bin}/opencut doctor --json"))
    assert doctor.fetch("media").fetch("ready")
    assert_equal "available", doctor.dig("media", "engine", "status")
    assert_equal "available", doctor.dig("ai", "videoToolbox", "workers", "interpolation", "status")
  end
end
