# conf.d/30-cd.fish — parent-directory navigation.
#
# These live in conf.d/ rather than functions/ on purpose: fish autoloads a
# function only from a file named exactly after it, so `..`/`...`/`....` would
# need files like `..fish` — awkward names that chezmoi's `dot_` convention
# doesn't map cleanly. conf.d files are sourced unconditionally, so plain
# function definitions here work for any name.

function .. --description 'go up one directory'
    cd ..
end

function ... --description 'go up two directories'
    cd ../..
end

function .... --description 'go up three directories'
    cd ../../..
end