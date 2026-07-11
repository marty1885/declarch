#!/bin/sh
set -eu

tmp=${TMPDIR:-/tmp}/declarch-parser.$$
trap 'rm -f "$tmp" "$tmp.out"' EXIT HUP INT TERM

cat > "$tmp" <<'EOF'
# sample

```sh
ignored
```

```archpkgs
linux linux-zen base base-devel
# comment
gcc cmake vim # editor
foo.bar baz+qux name=thing pkg@repo x86_64-linux-gnu
bad/slash
```

``` archpkgs
ignored-too
```
EOF

awk '
	BEGIN { in_block = 0 }
	/^```[[:space:]]*archpkgs[[:space:]]*$/ { in_block = 1; next }
	/^```[[:space:]]*$/ { if (in_block) in_block = 0; next }
	in_block {
		sub(/^[[:space:]]*#.*/, "")
		sub(/[[:space:]]+#.*/, "")
		for (i = 1; i <= NF; i++) {
			if ($i ~ /^[A-Za-z0-9@._+:=-]+$/) print $i
		}
	}
' "$tmp" | sort -u > "$tmp.out"

expected='base
base-devel
baz+qux
cmake
foo.bar
gcc
ignored-too
linux
linux-zen
name=thing
pkg@repo
vim
x86_64-linux-gnu'

actual=$(cat "$tmp.out")

if [ "$actual" != "$expected" ]; then
	printf 'parser output mismatch\nexpected:\n%s\nactual:\n%s\n' "$expected" "$actual" >&2
	exit 1
fi

printf 'parser ok\n'
