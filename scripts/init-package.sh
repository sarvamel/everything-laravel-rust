#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "usage: scripts/init-package.sh <package-name> [self-name]" >&2
    exit 1
fi

name="$1"
self="${2:-${name%-laravel}}"

if ! [[ "$name" =~ ^[a-z][a-z0-9-]*$ ]]; then
    echo "package name must be kebab-case (a-z, 0-9, -)" >&2
    exit 1
fi

if ! [[ "$self" =~ ^[a-z][a-z0-9-]*$ ]]; then
    echo "self name must be kebab-case (a-z, 0-9, -)" >&2
    exit 1
fi

if ! grep -q '^name = "everything-laravel"$' Cargo.toml; then
    echo "Cargo.toml is not the pristine everything-laravel template" >&2
    echo "copy the repository first, then run this script in the copy" >&2
    exit 1
fi

repo="${name}-rust"
snake="${name//-/_}"
self_env="${self//-/_}"
self_upper="${self_env^^}"

self_pascal=""
IFS='-' read -ra parts <<< "$self"
for part in "${parts[@]}"; do
    self_pascal+="${part^}"
done

files="$(
    grep -rlI \
        --exclude-dir=target \
        --exclude-dir=.git \
        --exclude=init-package.sh \
        -e 'everything-laravel' \
        -e 'everything_laravel' \
        -e 'EverythingServiceProvider' \
        -e 'EverythingConfig' \
        -e 'everything:greet' \
        -e 'EVERYTHING_' \
        -e 'Hello from everything' \
        -e 'everything playground' \
        . || true
)"

while IFS= read -r file; do
    [ -n "$file" ] || continue

    sed -i \
        -e "s/everything-laravel-rust/$repo/g" \
        -e "s/everything-laravel/$name/g" \
        -e "s/everything_laravel/$snake/g" \
        -e "s/EverythingServiceProvider/${self_pascal}ServiceProvider/g" \
        -e "s/EverythingConfig/${self_pascal}Config/g" \
        -e "s/everything:greet/$self:greet/g" \
        -e "s/EVERYTHING_/${self_upper}_/g" \
        -e "s/Hello from everything/Hello from $self/g" \
        -e "s/everything playground/$self playground/g" \
        -e "s/| Self-reference | \`everything\`/| Self-reference | \`$self\`/g" \
        -e "s/refers to itself as \`everything\`/refers to itself as \`$self\`/g" \
        -e "s/self-reference \`everything\`/self-reference \`$self\`/g" \
        "$file"
done <<< "$files"

echo "Initialized $name"
echo "Repository: $repo"
echo "Crate: $name"
echo "Self-reference: $self"
echo "Next: review Cargo.toml, src/, database/migrations/, and tests/."
