# Applied by `dot` via `brew bundle --file Brewfile`. App Store apps: Brewfile.mas.
# OMP and Claude Code ship their own installers and are intentionally absent.

# Taps (only where the formula/cask is not in homebrew-core/cask). Homebrew 7
# refuses to load code from a third-party tap until it is trusted, so each entry
# from one is fully qualified and `trusted: true`: that trusts the one formula,
# not the whole tap, and `brew bundle cleanup --force` resets Homebrew's trust
# store to exactly what this file declares.
tap "azure/kubelogin"
tap "docker/tap"
tap "mongodb/brew"
tap "rjyo/moshi"
tap "superhq-ai/tap"

# Shell & core CLI
brew "bash"
brew "bash-completion@2"
brew "coreutils"
brew "findutils"
brew "gnu-sed"
brew "grep"
brew "moreutils"
brew "nano"
brew "mise"
brew "starship"
brew "mas"
brew "wget"
brew "bat"
brew "bottom"
brew "fd"
brew "jq"
brew "ripgrep"
brew "yq"
brew "mosh"
brew "wakeonlan"
brew "mkcert"
brew "gnupg"
brew "rsync"
# No brew openssh: /usr/bin/ssh (OpenSSH 10.x) already supports `ssh -P tag` / `Match tagged`.
cask "ghostty"
cask "1password"
cask "1password-cli"

# Git & GitHub
brew "git"
brew "git-filter-repo"
brew "git-lfs"
brew "gh"
brew "glab"
brew "lazygit"
brew "worktrunk"
brew "actionlint"
brew "shellcheck"
brew "shfmt"
brew "bashly"

# AI & agents
cask "codex" # Codex CLI via cask; replaces the standalone install in ~/.local/bin
cask "chatgpt"
cask "spokenly" # dictation; sign in to sync settings (workstation-setup phase 8)
cask "claude" # desktop app only; Claude Code uses its own installer
cask "codexbar"
cask "google-gemini"
brew "herdr" # in homebrew-core; replaces the standalone binary in ~/.local/bin
brew "llmfit" # homebrew-core now ships it, so the alexsjones tap is no longer needed
brew "superhq-ai/tap/shuru", trusted: true
brew "rjyo/moshi/moshi-hook", trusted: true
cask "docker/tap/sbx", trusted: true # Docker Sandboxes CLI; a cask, not a formula

# Languages & runtimes
brew "rustup" # keg-only: run `rustup default stable` once to get cargo/rustc shims
brew "cargo-binstall"
brew "uv" # replaces pipx and the standalone ~/.local/bin install
brew "openjdk"
# Node, Python versions etc. are managed per-project by mise.

# Cloud, Kubernetes & DB clients
cask "azure-cli" # homebrew-core dropped the formula; the cask ships the same `az`
brew "azure/kubelogin/kubelogin", trusted: true
brew "helm"
brew "k9s"
brew "kubectx"
brew "tenv" # terraform and tofu proxies; versions in ~/.tenv (`dot setup`, `dot update`)
brew "mongosh"
brew "mongodb/brew/mongodb-database-tools", trusted: true
cask "gcloud-cli" # replaces ~/google-cloud-sdk (formerly the google-cloud-sdk cask)
cask "freelens"
cask "docker-desktop"
cask "insomnia"

# Build toolchain (C/C++, Java, mobile)
brew "llvm"
brew "cmake"
brew "ninja"
brew "ccache"
brew "cpplint"
brew "autoconf"
brew "autoconf-archive"
brew "automake"
brew "libtool"
brew "pkgconf"
brew "maven"
brew "cocoapods"

# Media
brew "ffmpeg"
brew "yt-dlp"
brew "vips"
brew "imagemagick"
brew "ghostscript"
brew "atomicparsley"
brew "librsvg"

# Apps: work
cask "jetbrains-toolbox"
cask "obsidian"
cask "google-chrome"
cask "google-drive"
cask "zoom"
cask "foxglove"

# Apps: communication
cask "signal"
cask "whatsapp"

# Apps: utilities
cask "appcleaner"
cask "rectangle-pro"
cask "macs-fan-control"
cask "tailscale-app" # GUI app; the `tailscale` cask name is an alias for this
cask "openvpn-connect"
cask "winbox"
cask "balenaetcher"
cask "raspberry-pi-imager"
cask "trezor-suite"

# Apps: media & hobby
cask "vlc"
cask "obs"
cask "epic-games"
cask "nvidia-geforce-now"
