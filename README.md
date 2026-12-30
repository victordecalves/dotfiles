# dotfiles

chezmoi-managed shell + tooling environment for my Linux machines.
One `chezmoi init --apply` rebuilds it identically anywhere — distro-agnostic
today (Arch is the reference install), OS-agnostic end goal.

The *machine* — hostname, user, disk, GPU, bootloader — is installed separately
and never lives in this repo. See [docs/getting-started.md](docs/getting-started.md).

## Quick start

```sh
# Arch (any distro: install git + chezmoi, then the same)
sudo pacman -S --needed git chezmoi
chezmoi init --apply victordecalves/dotfiles
```

First apply prompts once for your git name/email (stored in a gitignored local
file — nothing personal is committed), then installs `packages.txt` translated
for your distro.

## Layout

| Path | Purpose |
|---|---|
| `dot_config/fish/` | modular fish config — `conf.d/` sourced alphabetically: env → direnv/tools → abbr → cd → prompt |
| `dot_config/starship.toml` | official *Nerd Font Symbols* preset |
| `dot_gitconfig.tmpl` | git config; identity rendered from chezmoi data |
| `packages.txt` | canonical dev stack, distro-neutral names |
| `run_once_install-packages.sh` | per-distro installer: pacman / apt / dnf / zypper / apk |
| `docs/` | detailed guides (never applied to `$HOME`) |

## Guides

- [Getting started](docs/getting-started.md) — bootstrap a fresh machine, day-to-day workflow
- [Distro support](docs/distro-support.md) — package mappings, adding distros, OS-agnostic end goal
- [Migration](docs/migration.md) — move an existing fish setup into this repo

## Rules

- **No fisher** — plugins would come from unpinned branches; vendor instead.
- **Machine state stays on the machine** — hostname, user, disk, GPU, bootloader
  are install-time facts, never committed.
- **Never tracked:** tokens, SSH keys, `fish_variables`, generated completions.
- **Starship** = official preset; regenerate with
  `starship preset nerd-font-symbols -o ~/.config/starship.toml`, then `chezmoi re-add`.
- Abbreviations live in `20-abbr.fish` (single source of truth); stale copies:
  `abbr --erase <name>`.

## License

[MIT](LICENSE)