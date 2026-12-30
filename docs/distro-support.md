# Distro support

## How it works

`packages.txt` is the single source of truth — canonical, distro-neutral names.
`run_once_install-packages.sh` runs once on the first `chezmoi apply`:

1. Detects the package manager — first hit of pacman → apt → dnf → zypper →
   apk (plus sudo/root handling).
2. Translates every canonical name via `translate()` in the script.
3. Batch-installs; on failure retries per-package, so one unavailable package
   never blocks the rest.
4. Skips (with a notice, never fatal) tools a distro only offers via official
   install scripts.
5. `--dry-run` prints the resolved plan without installing.

## Mappings

| Canonical | pacman (native) | apt | dnf |
|---|---|---|---|
| fd | fd | fd-find (ships as `fdfind`; fish aliases `fd`) | fd-find (ships as `fdfind`) |
| python-pip | python-pip | python3-pip | python3-pip |
| base-devel | base-devel | build-essential | gcc gcc-c++ make |
| delta | delta | git-delta (plain `delta` is an unrelated package) | delta |
| docker | docker | docker.io | podman-docker |
| openssh | openssh | openssh-client | openssh-clients |
| github-cli | github-cli | gh | gh |
| rustup / starship | rustup / starship | rustup / starship | — (official scripts) |
| zed / uv / chezmoi | official repos | — (official scripts) | — (official scripts) |

zypper/apk: pass through, untested and best-effort — several canonical names
don't exist there (pip is `py3-pip` on Alpine, `python3-pip` on openSUSE;
`base-devel` is a pattern, not a package). The per-package retry keeps such
failures as warnings.

## Adding a distro

Add a `case` to `translate()` in `run_once_install-packages.sh`, then verify:
`sh run_once_install-packages.sh --dry-run`. Nothing else changes — chezmoi
templates stay machine-agnostic by design.

## End goal: OS-agnostic

Detection deliberately lives in the run_once scripts, not in chezmoi templates:

- **darwin** → brew/Brewfile branch
- **windows** → scoop/winget branch

Adding an OS means new script branches; existing machines are unaffected.