# 90-prompt.fish — starship. Loaded last (alphabetical) so it owns the prompt.
if command -sq starship
    starship init fish | source
end