## Homebrew, shell and agent install lookups.

brew_env() {
  [ -x "$HOMEBREW_PREFIX/bin/brew" ] || return 1
  eval "$("$HOMEBREW_PREFIX/bin/brew" shellenv)"
}

# The PATH an interactive shell gets, so later steps find mise shims, the real
# OMP and Claude installs, and the devbox launchers once they exist.
shell_env() {
  # shellcheck source=home/.config/bash/env.sh
  . "$DOTFILES/home/.config/bash/env.sh"
}

login_shell() { dscl . -read "/Users/$USER" UserShell | awk '{print $2}'; }

# The real Codex binary, never the devbox launcher: the Homebrew cask, else a
# standalone install.
real_codex() {
  local bin
  for bin in "$HOMEBREW_PREFIX/bin/codex" "$HOME/.local/bin/codex"; do
    [ -x "$bin" ] && {
      printf '%s' "$bin"
      return 0
    }
  done
  return 1
}

real_omp() {
  local bin
  for bin in "$HOME/.bun/bin/omp" "$HOME/.local/bin/omp"; do
    [ -x "$bin" ] && {
      printf '%s' "$bin"
      return 0
    }
  done
  return 1
}

# Where tenv keeps the default version of `tf` (Terraform) or `tofu` (OpenTofu).
tenv_version_file() {
  local dir=Terraform
  [ "$1" = tofu ] && dir=OpenTofu
  printf '%s' "${TENV_ROOT:-$HOME/.tenv}/$dir/version"
}
