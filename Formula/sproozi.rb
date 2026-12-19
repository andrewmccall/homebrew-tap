class Sproozi < Formula
  desc "Run agents with limited permissions in Linux containers"
  homepage "https://github.com/andrewmccall/sproozi"
  url "https://github.com/andrewmccall/sproozi/releases/download/v0.3.1/sproozi_0.3.1_source.tar.gz"
  sha256 "49f4472f047c7c753c76cc591fe1db8c18574e496d4e996790be55bc518f7bdf"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/andrewmccall/homebrew-tap/releases/download/bottles-50475545033-1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "aa3c5e22b6d2f04e6ef2df972551c27c3a43da35dcb7654c7c20aab7f0b5bd93"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e1d7c3c7ff1deeaf12a5ba243c2c587232119fde8ddddc534c966149f99bd005"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "24d076b01fb0ec536d8f4ac3b28faee93f0bb1cb575c41f18103e1af44ef3c58"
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
