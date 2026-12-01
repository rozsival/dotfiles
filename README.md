<div align="center">

# 🍏 Dotfiles

### AI-first macOS setup for the laptop that drives [Devbox](https://github.com/rozsival/devbox)

![Platform](https://img.shields.io/badge/Platform-macOS%2027%2B%20%C2%B7%20Apple%20Silicon-0A84FF)
![Shell](https://img.shields.io/badge/Shell-Bash%205-4EAA25)
![Agents](https://img.shields.io/badge/Agents-Claude%20Code%20%2B%20OMP%20%2B%20Codex-F46800)
![Secrets](https://img.shields.io/badge/Secrets-1Password-3B66BC)

One script installs everything that can be automated. An agent session, **Claude Code**, **OMP** or **Codex** with the
`workstation-setup` skill, walks you through the rest: sign-ins, approvals and keys. **`dot doctor`** is the acceptance
test for both. Claude Code is the primary agent, OMP the secondary one, and Codex the third supported harness, all three
fenced by Devbox's launchers.

**[🚀 Quick start](#-quick-start)** · [How it works](#-how-it-works) · [Commands](#-commands) ·
[Files](#-how-files-land) · [Adding things](#-adding-things)

</div>

---

## ✨ Highlights

| Feature                  | What it gives you                                                                                              |
| ------------------------ | -------------------------------------------------------------------------------------------------------------- |
| **One-command install**  | `install.sh` gets git, Homebrew and its bash, clones the repo and runs `dot setup`: shell, links, agents       |
| **Agent-guided rest**    | `dot agent` hands the manual steps to Claude Code, OMP or Codex; you click and approve, the agent verifies     |
| **Acceptance test**      | `dot doctor` checks the whole machine, every ✗ comes with its fix, and `--fix` runs the ones dot can do itself |
| **No private keys**      | SSH and commit signing go through the 1Password agent; `~/.ssh` holds only `.pub` key selectors                |
| **Secrets in 1Password** | Credential files are kept as 1Password Documents and restored with `dot vault pull`                            |
| **Rendered identities**  | `~/.gitconfig` and per-account SSH blocks come from Devbox's `identities.conf`, never from git                 |
| **Drift detection**      | `dot doctor` plus read-only `--check` modes for macOS defaults, Brewfiles and identities show what has moved   |

> [!IMPORTANT]
> This repo is public and holds no secrets. A file that contains a credential gets a line in [`vault.list`](vault.list)
> and lives in 1Password; git identity is rendered from Devbox's registry; no private key ever touches the disk.

## 🚀 Quick start

**Requires** an Apple Silicon Mac on macOS 27+, an admin account, and the 1Password accounts that hold the SSH keys and
the `Workstation` vault.

```bash
# 0. Right after the first boot: install every macOS update and restart
#    System Settings → General → Software Update (Nastavení systému → Obecné → Aktualizace softwaru)

# 1. Automated: Xcode CLT, clone to ~/projects/rozsival/dotfiles, Homebrew + its bash, then `dot setup`
#    (bash -c, not curl | bash: the installers it starts read the terminal); log out and back in afterwards
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/rozsival/dotfiles/main/install.sh)"

# 2. Guided: open Ghostty (it starts the new login shell), sign the harness in to your subscription, then start it
cd ~/projects/rozsival/dotfiles
claude                # sign in: /login, then /exit (OMP: omp login anthropic; Codex: codex login)
bin/dot agent         # Claude Code; or: bin/dot agent omp, bin/dot agent codex

# 3. Done when this passes
bin/dot doctor
```

The guided session speaks the language of the Mac's interface, English or Czech, and names each System Settings item as
the screen shows it. It ends with a summary and the apps you still have to open yourself.

`install.sh` waits once for the Xcode CLT dialog, and Homebrew's installer and `dot setup` ask for your password.
`dot setup` is idempotent, but re-running one piece (`dot brew`, `dot link`, `dot macos`) is faster than running it all
again.

> [!WARNING]
> Run anything that can prompt for sudo or Touch ID in your own terminal: `dot setup`, `dot brew`, `dot sync`,
> `dot update` and `dot macos`. An agent's shell has no TTY, so Homebrew's sudo fallback fails there and `dot`'s own
> sudo waits on a prompt no one sees.

## 🔄 How it works

```mermaid
flowchart LR
  I["install.sh<br/>CLT, clone, Homebrew"] --> S["dot setup<br/>everything a script can do"]
  S --> A["dot agent<br/>Claude Code / OMP / Codex<br/>+ workstation-setup skill"]
  A <-->|" fix, re-check "| D["dot doctor<br/>acceptance test"]
  Y(["you: sign-ins, approvals,<br/>1Password, App Store"]) -.-> A
```

**Automated** by `install.sh`: Xcode CLT → clone → Homebrew and its bash, which `bin/dot` runs on. Then by `dot setup`:
the Xcode license (if Xcode is installed) → the [`Brewfile`](Brewfile) → Homebrew bash as the login shell → `dot link` → mise Node, rustup, and Terraform and OpenTofu via tenv → the Devbox clone and
its OMP preset, OMP, Claude Code, agent skills and moshi-hook → Touch ID for sudo → macOS defaults.

**Guided** by `dot agent`: the harness starts with [`setup/PROMPT.md`](setup/PROMPT.md) and the
[`workstation-setup`](.agents/skills/workstation-setup/SKILL.md) skill, runs `dot doctor`, and takes the failures in
phase order. It tells you exactly what to click or type, waits for you, then checks the result itself. It never reads a
secret's value.

> [!NOTE]
> The harness needs a model before it can read the prompt, so sign it in first, in your own terminal. Claude Code: run
> `claude`, complete `/login`, then `/exit`. OMP: `omp login anthropic` opens the browser for your Claude Pro/Max
> subscription; its preset (`modelRoles`) uses only Anthropic models. Run `omp login` without an argument to pick another
> provider. Codex: `codex login` signs in with your ChatGPT subscription. The other harnesses sign in later, in phase 7.

| #   | Phase              | What happens                                                                                                                                            |
| --- | ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | 1Password          | Sign in, Touch ID on, SSH agent and CLI integration on                                                                                                  |
| 2   | Secret files       | `dot vault pull` restores every `vault.list` file with its mode                                                                                         |
| 3   | Devbox tooling     | `devbox install` and `devbox agent install`: `devbox` and the `claude`/`omp`/`codex` launchers on the PATH, `gh` shim, `devbox-identities`, `.push.env` |
| 4   | git & ssh identity | `dot identities` renders `~/.gitconfig`, SSH blocks and `allowed_signers`                                                                               |
| 5   | GitHub             | `gh auth login`, SSH and signing checks, repos switched to SSH remotes                                                                                  |
| 6   | Tailscale & Devbox | Tailnet login, `devbox doctor laptop`                                                                                                                   |
| 7   | Agents & phone     | Logins for the harnesses `dot agent` didn't start, Moshi pairing                                                                                        |
| 8   | Apps               | `dot brew`, App Store apps via `dot brew --mas`, JetBrains IDEs, first-run approvals                                                                    |
| 9   | Cloud & registries | `gcloud`, `az`, `glab` logins, only for what you use                                                                                                    |
| 10  | Finish             | `dot doctor` prints `✓ all checks passed`                                                                                                               |

## 🧰 Commands

`dot` is on the PATH once linked: `~/.local/bin/dot` points at `bin/dot`, a [bashly](https://bashly.dev) script built
from [`cli/`](cli). `dot --help`, `dot <command> --help` and `dot help <command>` show each command's options,
arguments, examples and environment variables (`DOT_OP_ACCOUNT`, `DOT_OP_VAULT`, `DEVBOX_DIR`). Tab completes
commands, options, allowed values and `vault.list` titles: the completion asks `dot` itself, so it never goes stale.

| Command                                   | What it does                                                                                                                                                                                                                                                                                                                       |
| ----------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `dot setup`                               | Everything automatable; idempotent                                                                                                                                                                                                                                                                                                 |
| `dot agent [claude\|omp\|codex]`          | Starts the guided setup in an agent harness (default: Claude Code)                                                                                                                                                                                                                                                                 |
| `dot doctor [--fix]`                      | Checks the whole machine and exits 1 while anything fails; `--fix` then offers to run the fixes dot can do itself (Brewfile, links, defaults, skills…) and checks again                                                                                                                                                            |
| `dot sync`                                | Fast-forwards this repo from origin, then `dot link`, `dot brew` and `dot macos --check`; offers to restart a stale herdr server                                                                                                                                                                                                   |
| `dot update`                              | Upgrades Homebrew, mise, Terraform and OpenTofu (tenv), bun and OMP, Claude Code, skills and moshi-hook; clears completion caches and ChatGPT's helper quarantine. A failed step doesn't stop the rest; exits 1 at the end. Last, asks before restarting a herdr server Homebrew left on an older binary (ends every pane process) |
| `dot link [--dry-run]`                    | Symlinks `home/` into `~`, backing up what it replaces; copies `seed/` where absent                                                                                                                                                                                                                                                |
| `dot brew [--mas\|--check\|--cleanup]`    | `brew bundle` for `Brewfile` or `Brewfile.mas`; lists what is missing, or installed but undeclared. Clears Homebrew's quarantine on ChatGPT's Computer Use helper; offers to restart a stale herdr server                                                                                                                          |
| `dot macos [--check]`                     | Applies macOS defaults, or reports drift without changing anything                                                                                                                                                                                                                                                                 |
| `dot identities [--check]`                | Renders git and SSH identity config from Devbox's `identities.conf`                                                                                                                                                                                                                                                                |
| `dot scan-ports [ports\|none] [-p dir]`   | Sets the ports moshi-hook probes for dev servers to the union of what projects registered (`none` by default), or reports drift with `--check`                                                                                                                                                                                     |
| `dot vault [status\|pull\|push] [title…]` | Syncs the files in `vault.list` with 1Password Documents (default: `status`)                                                                                                                                                                                                                                                       |

> [!TIP]
> Grant Ghostty **App Management** (System Settings → Privacy & Security). Without it macOS refuses Homebrew's changes
> to
> apps it did not install, and every such cask stops for Touch ID.

## 📦 How files land

| Kind     | Lives in                      | Mechanism                                                            | Examples                                                                      |
| -------- | ----------------------------- | -------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| Tracked  | `home/`                       | Symlinked file by file by `dot link`; editing in `~` edits the repo  | bash, shared git config, `~/.ssh/config`, 1Password `agent.toml`, Ghostty     |
| Seeded   | `seed/`                       | Copied once if absent; from then on the tool owns it                 | herdr                                                                         |
| Rendered | nowhere in git                | `dot identities` builds them from `~/.config/devbox/identities.conf` | `~/.gitconfig`, GitHub SSH blocks, `allowed_signers`, `*.pub`                 |
| Secret   | 1Password `Workstation` vault | `dot vault pull`/`push`, listed in [`vault.list`](vault.list)        | `identities.conf`, `secrets.env`, GitHub App keys, `.npmrc`, OMP `models.yml` |

Changes travel through git. An edit to a tracked file is already in the repo: commit and push it. Another Mac
picks it up with `dot sync`, which refuses to run on uncommitted changes. `dot doctor` warns when the repo is ahead
of or behind origin. Seeded files never sync after the first copy, secrets go through `dot vault`, and `dot macos`
applies the defaults drift that `dot sync` reports.

## 🧭 Design notes

### Shell

Bash 5 from Homebrew, the same shell the Devbox runs. Startup stays under 400 ms, and `dot doctor` measures it.

| File                                                 | Loaded by                                      | Role                                                                   |
| ---------------------------------------------------- | ---------------------------------------------- | ---------------------------------------------------------------------- |
| [`env.sh`](home/.config/bash/env.sh)                 | Every shell, including agents' non-interactive | PATH with the Devbox launchers first, then mise shims; no subprocesses |
| [`interactive.sh`](home/.config/bash/interactive.sh) | Interactive shells                             | History, completion, starship prompt; slow `… init` output is cached   |
| [`aliases.sh`](home/.config/bash/aliases.sh)         | Interactive shells                             | Only the aliases that history shows are in use                         |
| `~/.config/bash/local.sh`                            | Interactive shells                             | Machine-only lines; untracked                                          |

### git

Shared settings live in [`home/.config/git/config`](home/.config/git/config), which git reads as global from the XDG
path. Identity, signing and the per-account `includeIf` chain live in the rendered `~/.gitconfig`, because Devbox's
`doctor laptop` reads them with `git config --global`, which does not follow `[include]`. Agent sessions see neither:
their launcher points `GIT_CONFIG_GLOBAL` at the Devbox agent config.

### macOS defaults

[`macos/defaults.sh`](macos/defaults.sh) mirrors this Mac's settings plus a security baseline: quarantine and disk-image
verification, hibernation and the firewall all on. Keys whose feature is gone in macOS 27 are dropped rather than kept
just in case. Everything works with SIP enabled, and `dot macos --check` is read-only. Keyboard layouts (Czech and ABC)
are switched through the Text Input Sources API from a short `swift` script: TextInputMenuAgent owns their plist.

### Boundary with Devbox

Devbox owns `~/.config/devbox/**`, `~/.local/libexec/devbox-agent/**`, `~/.local/libexec/devbox-identities`,
`~/.local/bin/devbox*` and the other commands `devbox agent install` puts in `~/.local/bin` (such as `wt-herdr`). This
repo never writes there, except to restore `identities.conf` and `secrets.env` from 1Password. It owns what Devbox
leaves to the laptop: `~/.ssh/config` and the 1Password SSH agent's vault list (`~/.config/1Password/ssh/agent.toml`),
both tracked; the files `dot identities` renders (`~/.gitconfig`, `~/.config/git/identities/*`,
`~/.ssh/config.d/identities`, the `id_*`/`signing_*.pub` selectors, `allowed_signers`) and the PATH line that puts the
launchers first. Devbox's laptop docs describe those files as hand-written; here they are not. The OMP preset is
Devbox's (`home/.omp/agent/config.yml`), the same file the Devbox runs: `dot setup` copies it before OMP first starts,
and `dot doctor` warns when the live file drifts from it.

## 📁 Repository layout

| Path                                                   | Contents                                                                 |
| ------------------------------------------------------ | ------------------------------------------------------------------------ |
| [`install.sh`](install.sh)                             | Fresh-Mac entry: Xcode CLT, clone, Homebrew + bash, `dot setup`          |
| [`bin/dot`](bin/dot)                                   | The CLI, generated by bashly; needs bash 4.2+, so Homebrew's             |
| [`cli/`](cli)                                          | Its source: `bashly.yml`, one partial per command, `lib/` helpers        |
| [`Brewfile`](Brewfile), [`Brewfile.mas`](Brewfile.mas) | Homebrew packages and casks; App Store apps                              |
| [`home/`](home)                                        | Symlinked into `~` file by file; includes the global `dot` agent skill   |
| [`seed/`](seed)                                        | Copied into `~` only when absent                                         |
| [`macos/defaults.sh`](macos/defaults.sh)               | macOS defaults; `--check` is read-only drift detection                   |
| [`vault.list`](vault.list)                             | Secret files kept as 1Password Documents                                 |
| [`setup/PROMPT.md`](setup/PROMPT.md)                   | First message of the guided-setup session                                |
| [`.agents/skills/`](.agents/skills)                    | `workstation-setup` skill; `.claude/skills/` symlinks it for Claude Code |
| [`Makefile`](Makefile)                                 | Repo tasks: `make build` (bashly), `fmt`, `lint`, `check`                |

## ➕ Adding things

| To add            | Do this                                                                                                                                                                                                               |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| CLI or app        | A line in `Brewfile` (App Store: `Brewfile.mas`), then `dot brew`                                                                                                                                                     |
| `dot` command     | Edit `cli/bashly.yml` and the command's partial in `cli/`, then `make build`; update the [`dot` skill](home/.agents/skills/dot/SKILL.md)                                                                              |
| Third-party tap   | Fully qualified entry with `trusted: true`, so only that formula is trusted                                                                                                                                           |
| Dotfile           | The file in `home/` at its path relative to `~`, then `dot link`                                                                                                                                                      |
| macOS setting     | A `pref` line in `macos/defaults.sh` with this Mac's value, then `dot macos --check`                                                                                                                                  |
| Secret file       | A line in `vault.list`, then `dot vault push <title>`                                                                                                                                                                 |
| Identity change   | Edit `~/.config/devbox/identities.conf`, then `dot identities`, `devbox agent install`, `devbox sync identities` and `dot vault push devbox/identities.conf`; a new `app` directory also needs its `vault.list` lines |
| Manual setup step | A `dot doctor` check with a fix hint, plus a phase entry in the `workstation-setup` skill                                                                                                                             |

Rules for agents changing this repo live in [`AGENTS.md`](AGENTS.md).

## 🧭 The stack

This laptop drives [Devbox](https://github.com/rozsival/devbox), the agent container on Pantheon, the author's home
server set up with the [Pantheon](https://github.com/rozsival/pantheon) baseline. The same machine runs the
[Panther Minor](https://github.com/rozsival/panther-minor) AI stack, and [Janus](https://github.com/rozsival/janus)
switches it on and off remotely. The whole map is in [Pantheon's README](https://github.com/rozsival/pantheon#-the-stack).

## 👤 Ownership

| Item       | Details                                                                   |
| ---------- | ------------------------------------------------------------------------- |
| Maintainer | [@rozsival](https://github.com/rozsival) (see [`CODEOWNERS`](CODEOWNERS)) |
| Issues     | [GitHub Issues](https://github.com/rozsival/dotfiles/issues)              |
| License    | [MIT](LICENSE)                                                            |
