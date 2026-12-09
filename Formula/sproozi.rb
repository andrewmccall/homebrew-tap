class Sproozi < Formula
  desc "Run agents with limited permissions in Linux containers"
  homepage "https://github.com/andrewmccall/sproozi"
  url "https://github.com/andrewmccall/sproozi/releases/download/v0.3.0/sproozi_0.3.0_source.tar.gz"
  sha256 "0f5a0b1c219c57e6f6ce834deb75c932ef5207df06e10d1fa6dfa461dbc60275"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/andrewmccall/homebrew-tap/releases/download/bottles-48270811278-1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d4228d9563c464f67244dbb38d5bbfe6805e91a2f01a68f7d25ac9ecf43eb8eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aa3a2a54b64d2550b629ea5ae093cd02e521325d50a9bfe601f4072901699b13"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "16d404c24c12d9375564f77b84a301982f8b901455f267df1fda093ee9625c36"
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
