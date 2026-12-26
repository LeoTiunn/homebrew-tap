class Webmux < Formula
  desc "Browser-based tmux terminal client for Claude Code"
  homepage "https://github.com/LeoTiunn/webmux"
  url "https://github.com/LeoTiunn/webmux.git",
      tag: "v2.10.1",
      revision: "23610a609daa5293ec48dd44fcbffe38439a1efc"
  license "MIT"
  head "https://github.com/LeoTiunn/webmux.git", branch: "main"

  depends_on "openssl@3"
  depends_on "python@3.13"
  depends_on "tmux"

  def install
    venv_dir = libexec/"venv"
    system "python3", "-m", "venv", venv_dir.to_s
    system venv_dir/"bin/pip", "install", "-q", "aiohttp"

    # Wrapper: run webmux.py with the venv python.
    # Prepend Homebrew + user bin dirs so webmux finds tmux (and claude) even when
    # launched by `brew services` with a minimal PATH (which omits #{HOMEBREW_PREFIX}/bin).
    # openssl@3 goes first: the remote listener's local CA needs it, and macOS's
    # /usr/bin/openssl is LibreSSL.
    (bin/"webmux").write <<~SH
      #!/bin/bash
      export PATH="#{Formula["openssl@3"].opt_bin}:#{HOMEBREW_PREFIX}/bin:$HOME/.local/bin:$HOME/.pyenv/shims:$PATH"
      exec "#{venv_dir}/bin/python3" "#{libexec}/webmux.py" "$@"
    SH
    chmod 0755, bin/"webmux"
    libexec.install "webmux.py"
  end

  def caveats
    <<~EOS
      Start in the background (auto-restart at login):
        brew services start webmux

      Or run directly:
        webmux

      Then open http://localhost:3033

      For native mouse scroll with Claude Code, set CLAUDE_CODE_NO_FLICKER=1
      in ~/.claude/settings.json (see the webmux README).

      Config: ~/.config/webmux/env  (or http://localhost:3033/settings)

      Remote access from other devices on your home network is off by default;
      turn it on under Settings → Remote Access. The first time it listens, macOS
      asks whether Python may accept incoming connections: click Allow, or other
      devices cannot connect.
    EOS
  end

  service do
    run [opt_bin/"webmux"]
    keep_alive true
    log_path var/"log/webmux.log"
    error_log_path var/"log/webmux.log"
  end

  test do
    assert_path_exists bin/"webmux"
  end
end
