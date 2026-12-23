class Sproozi < Formula
  desc "Run agents with limited permissions in Linux containers"
  homepage "https://github.com/andrewmccall/sproozi"
  url "https://github.com/andrewmccall/sproozi/releases/download/v0.4.0/sproozi_0.4.0_source.tar.gz"
  sha256 "395d2b63bd9dfb1c997605ef1df9a38f333af3035ee1567ef4557db093e6102c"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/andrewmccall/homebrew-tap/releases/download/bottles-51380315393-1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a785941eb99ec8331b39feb321f54a177daaf0968e65f1cdd70b737e0b76fdeb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8945d09e2c3ec4c1d5e19bb46260563c237b944949e4589170e4a046234314b9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b468d5c4ff69cb9c3bdf68ce8ed0aa354fa85f7d6b342d57b5034a571c7ea93c"
  end

  depends_on "go" => :build

  def install
    metadata = JSON.parse((buildpath/"release.json").read)
    odie "Source version mismatch" if metadata.fetch("version") != version.to_s
    ENV["CGO_ENABLED"] = "0"
    ENV["GOTOOLCHAIN"] = "local"
    ENV["GOPROXY"] = "off"
    ldflags = "-s -w -X main.version=#{version} -X main.commit=#{metadata.fetch("commit")} -X main.date=#{metadata.fetch("date")}"
    system "go", "build", "-mod=vendor", *std_go_args(ldflags: ldflags), "./cmd/sproozi"
    # `sproozi images build` uses this release source; image builds fetch modules themselves.
    pkgshare.install (Dir.glob("*", File::FNM_DOTMATCH) - [".", "..", "vendor"])
  end

  test do
    assert_match "sproozi #{version} (commit ", shell_output("#{bin}/sproozi --version")
    assert_match "Usage: sproozi COMMAND", shell_output("#{bin}/sproozi --help")
    assert_equal version.to_s, JSON.parse((pkgshare/"release.json").read).fetch("version")
    assert_path_exists pkgshare/"hack/release/docker-bake.hcl"
  end
end
