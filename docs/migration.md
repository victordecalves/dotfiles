# Migrating an existing fish setup

One-time move of a hand-rolled fish config into this repo:

1. Install chezmoi (distro package, or `sh -c "$(curl -fsLS get.chezmoi.io)"`).
2. Get this repo into `~/.local/share/chezmoi` (clone or copy).
3. `chezmoi diff` → review → `chezmoi apply`.
4. `mv ~/.config/fish/config.fish{,.bak}` — its contents are fully superseded
   by the `conf.d/` modules (envman/loader lines are deliberately dropped).
5. Optional cleanup: leftover empty `conf.d/` files, `~/.config/envman/`.
6. Open a new shell → fastfetch + nerd-font prompt + zoxide + fzf bindings.

Notes:

- Custom abbreviations: add them to `conf.d/20-abbr.fish` — it's the single
  source of truth and re-applies on every shell start. A stale copy of a
  removed abbr: `abbr --erase <name>` once.
- Machine-generated files (`fish_variables`, `completions/`) are never
  tracked — they belong to the machine, not the environment.