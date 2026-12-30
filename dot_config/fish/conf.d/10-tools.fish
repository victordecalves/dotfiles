# 10-tools.fish — tooling init, guarded: a missing binary degrades quietly
# instead of erroring on every shell start.
if command -sq zoxide
    zoxide init fish | source
end
if command -sq fzf
    fzf --fish | source  # CTRL-T / CTRL-R / ALT-C bindings + completion
end

# Debian/Ubuntu/Fedora ship fd as `fdfind`; alias it so `fd` works everywhere.
if command -sq fdfind; and not command -sq fd
    alias fd fdfind
end