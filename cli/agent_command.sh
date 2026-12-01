local harness="${args[harness]}" bin=''
case "$harness" in
claude) bin="$HOME/.local/bin/claude" ;;
omp) bin="$(real_omp)" || true ;;
codex) bin="$(real_codex)" || true ;;
esac
[ -n "$bin" ] && [ -x "$bin" ] || die "$harness is not installed: dot setup"
cd "$DOTFILES"
# The real binary, not the devbox launcher: this session acts as you, and the
# launcher's agent git override may not even be installed yet.
exec "$bin" "$(cat "$DOTFILES/setup/PROMPT.md")"
