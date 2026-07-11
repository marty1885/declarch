#!/bin/sh
set -eu

tmp=${TMPDIR:-/tmp}/declarch-unknown-package.$$
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

mkdir "$tmp"
mkdir "$tmp/bin"

cat > "$tmp/bin/pacman" <<'EOF'
#!/bin/sh
case "$1" in
	-Qq|-Qqe)
		printf '%s\n' linux
		;;
	-Si)
		exit 1
		;;
	*)
		printf 'unexpected pacman call: %s\n' "$*" >&2
		exit 2
		;;
esac
EOF
chmod +x "$tmp/bin/pacman"

cat > "$tmp/bin/curl" <<'EOF'
#!/bin/sh
case "$*" in
	*"arg[]=does-not-exist"*)
		printf '{"version":5,"type":"multiinfo","resultcount":0,"results":[]}\n'
		;;
	*)
		printf 'unexpected curl call: %s\n' "$*" >&2
		exit 2
		;;
esac
EOF
chmod +x "$tmp/bin/curl"

cat > "$tmp/archpkgs.md" <<'EOF'
# workstation

```archpkgs
linux does-not-exist
```
EOF

if PATH="$tmp/bin:$PATH" ./bin/declarch --file "$tmp/archpkgs.md" > "$tmp/out" 2>&1; then
	printf 'declarch unexpectedly accepted unknown package\n' >&2
	exit 1
fi

grep -q 'error: declared packages not found in configured repos or AUR:' "$tmp/out"
grep -q '  does-not-exist' "$tmp/out"
grep -q 'remove unknown packages from the manifest or fix their package names' "$tmp/out"

printf 'unknown-package ok\n'
