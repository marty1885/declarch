#!/bin/sh
set -eu

tmp=${TMPDIR:-/tmp}/declarch-dry-run.$$
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

mkdir "$tmp"
mkdir "$tmp/bin"

cat > "$tmp/bin/pacman" <<'EOF'
#!/bin/sh
case "$1" in
	-Qq)
		printf '%s\n' linux base gcc cmake vim oldtool libfoo aur-installed
		;;
	-Qqe)
		printf '%s\n' linux gcc oldtool aur-installed
		;;
	-Si)
		case "$2" in
			linux-zen|base-devel) exit 0 ;;
			*) exit 1 ;;
		esac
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
	*"arg[]=aurpkg"*)
		printf '{"version":5,"type":"multiinfo","resultcount":1,"results":[{"Name":"aurpkg"}]}\n'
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
linux linux-zen base base-devel
gcc cmake vim
aurpkg
```
EOF

PATH="$tmp/bin:$PATH" ./bin/declarch --file "$tmp/archpkgs.md" --dry-run > "$tmp/out"

grep -q 'Declared packages: 8' "$tmp/out"
grep -q 'Already installed declared packages: 5' "$tmp/out"
grep -q 'Declared packages installed as dependencies: 3' "$tmp/out"
grep -q 'Missing repo packages: 2' "$tmp/out"
grep -q 'Missing AUR packages: 1' "$tmp/out"
grep -q 'Installed explicit packages not declared: 2' "$tmp/out"
grep -q 'Would mark explicit:' "$tmp/out"
grep -q '  base cmake vim' "$tmp/out"
grep -q '  base-devel linux-zen' "$tmp/out"
grep -q '  aurpkg' "$tmp/out"
grep -q 'Outside profile; would be demoted and removed if unused:' "$tmp/out"
grep -q '  aur-installed oldtool' "$tmp/out"
grep -q 'No changes made' "$tmp/out"

printf '\n' | PATH="$tmp/bin:$PATH" ./bin/declarch --file "$tmp/archpkgs.md" > "$tmp/default-out"

grep -q 'Proceed with changes? \[y/N\]' "$tmp/default-out"
grep -q 'No changes made' "$tmp/default-out"

printf 'dry-run ok\n'
