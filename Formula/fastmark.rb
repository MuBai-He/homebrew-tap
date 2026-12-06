class Fastmark < Formula
  desc "Markdown editor with live preview and native math typesetting"
  homepage "https://github.com/itachi114514/fastmark"
  url "https://github.com/MuBai-He/fastmark/archive/c02c84dbc9f6310c786916a333b1c1583e053ebe.tar.gz"
  version "0.1.0-preview.1"
  sha256 "a66732f5c1fe689b52833463e18fcc33431ec5313971bd6c827a005793d94471"
  license "MIT"
  revision 2

  depends_on "cmake" => :build
  depends_on "extra-cmake-modules" => :build
  depends_on "gettext" => :build
  depends_on "ninja" => :build
  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "qtbase" => :build
  depends_on "qtsvg" => :build
  depends_on "qttools" => :build
  depends_on "qttranslations" => :build
  depends_on "rust" => :build
  depends_on "xz" => :build
  depends_on "zstd" => :build
  depends_on :macos

  # Use the same releases as Fastmark’s macOS build, with Homebrew verifying each archive.
  {
    "karchive"            => "39fbaf5bbbc38de4b00cf3e8676a38c359a51ab1a5db5b007f8c541875db0f44",
    "kcodecs"             => "28151b5d13ade6f5ac21d3befe09c882b3f22af9c1d2bbd6d6ee4026358d3f84",
    "kcolorscheme"        => "e67afb60aca007e09c798387f9c4c2f75fcdcb9cd7a5181c693bcb626eda3c82",
    "kconfig"             => "12c8054645ca876afd08dd7cf240aac6b3f5e04b5313796184148fe8124751b4",
    "kconfigwidgets"      => "295ea34a947a71ce29c66ca3e008f7b5d5803ede799b5bb407228074eb0873b8",
    "kcoreaddons"         => "d9a12bcd47fab45c8a1ee223e0dbda349028186b3aaed16be8f03417d184942e",
    "kguiaddons"          => "4e32379fde4f91fadc8bf277f0a68a38a8697187fc574f8ca75aed4cf38ce09b",
    "ki18n"               => "45283b82a66c5198c5d552e539fe4bcd559b313eb2abe770874cf29a4610747e",
    "kiconthemes"         => "ba78c6f9307ad8b46f24268375117d3b4f755bd1c67e7c49b551bc5d3767e8a0",
    "kitemviews"          => "59e410679275665b140af69f00a701167d23680f970ec7eb8536eee97a62a574",
    "kwidgetsaddons"      => "6d45872ce24e1cc18a5f7fa8a051899d5f543f4cecd036b8b437ce21cbe17671",
    "kxmlgui"             => "859c70a290631fae076cccbfc9af0446f651ece115b2a4fa739cd58b2bf8f56c",
    "syntax-highlighting" => "e3405d6630bd93d0e8179d64466e85dede0ae449b0428b991d7f18abc1800275",
  }.each do |name, checksum|
    resource "#{name}-6.32.0" do
      url "https://github.com/KDE/#{name}/archive/refs/tags/v6.32.0.tar.gz"
      sha256 checksum
    end
  end

  resource "jkqtplotter-5.0.0-beta2" do
    url "https://github.com/jkriege2/JKQtPlotter/archive/refs/tags/v5.0.0-beta2.tar.gz"
    sha256 "0c52c2abf65246596e7cedea39ef0ce9b79d8084453e80d0dfd7b8119081cf1b"
  end

  def install
    resources.each { |r| r.stage(buildpath/"dist/macos/deps/source"/r.name) }
    system "cargo", "fetch", "--locked"
    ENV["CARGO_NET_OFFLINE"] = "true"
    ENV["JOBS"] = ENV.make_jobs.to_s
    # The build environment does not expose the brew command used by the standalone Makefile.
    inreplace "scripts/build-macos-deps.sh", "$(brew --prefix)", HOMEBREW_PREFIX.to_s
    system "make", "macos", "QT_PREFIX=#{formula_opt_prefix("qtbase")}",
                            "QT_SVG_PREFIX=#{formula_opt_prefix("qtsvg")}"
    prefix.install "dist/macos/Fastmark.app"
    # Launch from inside the bundle so Qt can discover its Cocoa platform plugin.
    bin.write_exec_script prefix/"Fastmark.app/Contents/MacOS/fastmark"
  end

  # Homebrew relocates the Mach-O files after make signs the bundle.
  post_install_steps do
    run "/usr/bin/find",
        args: [
          "{{prefix}}/Fastmark.app/Contents/Frameworks", "-name", "*.framework", "-prune",
          "-exec", "/usr/bin/codesign", "--force", "--sign", "-", "{}", "+"
        ],
        writable_paths: ["Fastmark.app/Contents/Frameworks"], writable_base: :prefix
    run "/usr/bin/codesign", args: ["--force", "--sign", "-", "{{prefix}}/Fastmark.app"],
                           writable_paths: ["Fastmark.app"], writable_base: :prefix
    run "/usr/bin/codesign", args: ["--verify", "--deep", "--strict", "{{prefix}}/Fastmark.app"]
  end

  def caveats
    "To open the graphical editor: open #{opt_prefix}/Fastmark.app"
  end

  test do
    assert_equal "fastmark 0.1.0", shell_output("#{bin}/fastmark --version").strip
    assert_path_exists prefix/"Fastmark.app/Contents/PlugIns/platforms/libqcocoa.dylib"
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", prefix/"Fastmark.app"
  end
end
