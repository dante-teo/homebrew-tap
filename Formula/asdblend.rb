class Asdblend < Formula
  desc "Compile compact Blender scenes to standalone Python"
  homepage "https://github.com/dante-teo/asdblend"
  url "https://github.com/dante-teo/asdblend/releases/download/v0.10.0/asdblend-0.10.0.tar.gz"
  sha256 "f8369da1a1dc1cae3c3132cb68172befa655fd9bb24b20a1f01e43a760e2f5f6"
  license "MIT"

  depends_on "node@24"
  depends_on "python@3.15"

  def install
    libexec.install Dir["*"]
    (bin/"asdblend").write <<~SH
      #!/bin/sh
      export PYTHON="${PYTHON:-#{Formula["python@3.15"].opt_bin}/python3.15}"
      exec "#{Formula["node@24"].opt_bin}/node" "#{libexec}/dist/cli.js" "$@"
    SH
  end

  def caveats
    "Install Blender separately to run scenes. Set BLENDER if it is outside your PATH."
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/asdblend --version").strip
    (testpath/"demo.asdb").write "py { import bpy }\no=sphere(1)\n"
    generated = shell_output("#{bin}/asdblend compile demo.asdb")
    assert_match "def sphere(", generated
    assert_match "o = sphere(1)", generated
  end
end
