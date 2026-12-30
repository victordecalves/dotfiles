# 00-env.fish — environment + PATH (conf.d files source alphabetically).

# Editors: Zed daily (--wait blocks for git commit flows); nvim for sudoedit —
# GUI editors under root are a bad idea (root-owned caches, session issues).
# Fall back to nvim where zed isn't installed (script-only on some distros).
if command -sq zed
    set -gx EDITOR "zed --wait"
    set -gx VISUAL "zed --wait"
    set -gx GIT_EDITOR "zed --wait"
else
    set -gx EDITOR "nvim"
    set -gx VISUAL "nvim"
    set -gx GIT_EDITOR "nvim"
end
set -gx SUDO_EDITOR "nvim"

# User-local binaries: cargo, uv tools, chezmoi, …
# mkdir -p so fish_add_path doesn't fail on a fresh machine without the dir.
mkdir -p $HOME/.local/bin
fish_add_path --move --prepend $HOME/.local/bin