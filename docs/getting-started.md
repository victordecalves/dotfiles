# Getting started

## Bootstrap a fresh machine

1. **Install git + chezmoi** (however your distro provides them):
   - Arch: `sudo pacman -S --needed git chezmoi`
   - Debian/Ubuntu: `sudo apt install git` — chezmoi is not packaged; use the script below
   - Fedora: `sudo dnf install git` + chezmoi via the script below
   - Any distro: `sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin`
2. **Apply the environment:**

   ```sh
   chezmoi init --apply victordecalves/dotfiles
   ```

   Clones into `~/.local/share/chezmoi`, applies to `$HOME`, then runs the
   `run_once` package installer.
3. **Answer the one-time prompts** — git username + email. Chezmoi remembers
   them in its own config (`~/.config/chezmoi/chezmoi.toml`); nothing
   personal is committed to the repo.
4. **The package installer** translates `packages.txt` for your distro:
   - Arch: everything resolves from official repos — nothing skipped.
   - apt/dnf: tools that only exist as official install scripts are listed as
     skips — install those manually if you need them. On apt that's zed, uv,
     chezmoi (gh, starship, rustup come from the regular repos); on dnf it's
     zed, chezmoi, rustup, uv.
   - Preview without installing:
     `sh ~/.local/share/chezmoi/run_once_install-packages.sh --dry-run`
5. **Post-install:**
   - `chsh -s /usr/bin/fish`
   - `gh auth login` (enables the git credential helper)
   - Open a new terminal: fastfetch banner + starship prompt.

## Sign commits with SSH

The gitconfig signs every commit over SSH (`gpg.format = ssh`,
`user.signingkey = ~/.ssh/id_ed25519.pub`, `commit.gpgsign = true`).
One-time setup per machine:

1. **Have an ed25519 key** — skip if `~/.ssh/id_ed25519` already exists:
   `ssh-keygen -t ed25519 -C "<your email>"`
2. **Register the public key on GitHub as a _signing_ key** (distinct from
   auth keys; reusing the same key is fine):
   - web: Settings → SSH and GPG keys → New signing key, or
   - gh: `gh auth refresh -h github.com -s admin:ssh_signing_key`, then
     `gh ssh-key add ~/.ssh/id_ed25519.pub --type signing`
3. **Check:** commits you push show a "Verified" badge on GitHub.

Note: `commit.gpgsign = true` means commits fail if the key is missing —
do step 1 before your first commit on a new machine.

To verify signatures locally (`git verify-commit`, `git log --show-signature`),
git wants an allowed-signers file. For your own keys:

```sh
mkdir -p ~/.config/git
awk '{print $3, $1, $2}' ~/.ssh/id_ed25519.pub >> ~/.config/git/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers
```

## Verify

```sh
fish --version && starship --version && eza --version && zoxide --version
git config --get user.name    # the name you entered in step 3
```

## Day-to-day

```sh
chezmoi cd          # edit the source state in $EDITOR
chezmoi re-add      # pull manual edits under ~/.config back into the repo
git commit -am "..." && git push
```

- New dotted file: `chezmoi add ~/.config/<app>/` then commit.
- Guides: plain files under `docs/` — excluded from `$HOME` by `.chezmoiignore`.

## What this repo deliberately does NOT contain

- hostname, user account, disk layout, GPU/hardware config, bootloader —
  install-time facts, set per machine (templates never branch on them).
- secrets: SSH keys, `gh` tokens, browser profiles, game data — per machine.
- distro detection lives in `run_once_install-packages.sh` at runtime, not in
  chezmoi templates — keeps templates machine-agnostic.