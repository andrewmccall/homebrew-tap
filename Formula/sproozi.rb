class Sproozi < Formula
  desc "Run agents with limited permissions in Linux containers"
  homepage "https://github.com/andrewmccall/sproozi"
  url "https://github.com/andrewmccall/sproozi/releases/download/v0.3.2/sproozi_0.3.2_source.tar.gz"
  sha256 "4c9f5aa0bf2d7e556c7f4abaf38f13291b45310132111f8f99fa7ca130efb6ae"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/andrewmccall/homebrew-tap/releases/download/bottles-50492306982-1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7db7c046aad1bb72914f85f170dff0e5a50aa03b60d4c1839e7fd874a45dd494"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "12d635a8dd47b5af0e20aaa6d0d26461cbb06bc2c191aee2a68747285c07f0bc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7da87c5fdd2f9e1f7753705c30aae16b5dc6e3e10859c3946fd593059e6d260f"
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
