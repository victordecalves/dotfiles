# direnv: load/unload per-directory env (.envrc) when entering a directory.
# Guarded so a machine without direnv installed yet stays quiet.
if status is-interactive; and command -sq direnv
    direnv hook fish | source
end