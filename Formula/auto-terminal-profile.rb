class AutoTerminalProfile < Formula
  desc "Automatically switch Terminal profiles when the macOS appearance changes"
  homepage "https://github.com/patrik-csak/auto-terminal-profile"
  url "https://github.com/patrik-csak/auto-terminal-profile/archive/7705d2c6103d66c3bf58afc946e168f0a7dc929d.tar.gz"
  version "9.0.0-pre"
  sha256 "3569277a3cb1d9d38b395af40c29290025c2db57b9ff7b1877519eb3d84cc222"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    inreplace "Sources/AutoTerminalProfile/CLI/AutoTerminalProfile.swift", /version: "[^"]+"/, "version: #{version.to_s.inspect}"
    system "swift", "build", *std_swift_args, "--only-use-versions-from-resolved-file"
    bin.install ".build/release/auto-terminal-profile"
    generate_completions_from_executable(bin/"auto-terminal-profile", "--generate-completion-script")
  end

  service do
    run [opt_bin/"auto-terminal-profile", "watch"]
    keep_alive true
    error_log_path var/"log/auto-terminal-profile.log"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/auto-terminal-profile --version").strip

    config = { profiles: { dark: "Clear Dark", light: "Clear Light" } }
    (testpath/"Library/Application Support/auto-terminal-profile/config.json").write(config.to_json)

    # Homebrew overrides HOME during tests, but Foundation ignores it when locating Application Support
    ENV["CFFIXED_USER_HOME"] = testpath

    output = shell_output("#{bin}/auto-terminal-profile config show")

    assert_match "Dark mode profile: Clear Dark", output
    assert_match "Light mode profile: Clear Light", output
  end
end
