#!/bin/sh
set -eu

tmp=${TMPDIR:-/tmp}/declarch-apply-stdin.$$
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

mkdir "$tmp"
mkdir "$tmp/bin"

cat > "$tmp/bin/id" <<'EOF'
#!/bin/sh
if [ "$1" = "-u" ]; then
	printf '1000\n'
	exit 0
fi
exec /usr/bin/id "$@"
EOF
chmod +x "$tmp/bin/id"

cat > "$tmp/bin/sudo" <<'EOF'
#!/bin/sh
exec "$@"
EOF
chmod +x "$tmp/bin/sudo"

cat > "$tmp/bin/pacman" <<'EOF'
#!/bin/sh
case "$1" in
	-Qq)
		if [ -f "$DECLARCH_TEST_TMP/repo-installed" ]; then
			printf '%s\n' linux linux-zen
		else
			printf '%s\n' linux
		fi
		;;
	-Qqe)
		if [ -f "$DECLARCH_TEST_TMP/linux-zen-explicit" ]; then
			printf '%s\n' linux linux-zen
		else
			printf '%s\n' linux
		fi
		;;
	-Si)
		case "$2" in
			linux-zen) exit 0 ;;
			*) exit 1 ;;
		esac
		;;
	-Syu)
		exit 0
		;;
	-S)
		read answer || {
			printf 'pacman could not read confirmation\n' >&2
			exit 3
		}
		[ "$answer" = "y" ] || {
			printf 'unexpected confirmation: %s\n' "$answer" >&2
			exit 4
		}
		shift
		[ "$1" = "--needed" ] || exit 5
		shift
		[ "$1" = "linux-zen" ] || exit 6
		touch "$DECLARCH_TEST_TMP/repo-installed"
		;;
	-D)
		[ "$2" = "--asexplicit" ] || exit 7
		shift 2
		for pkg do
			case "$pkg" in
				linux)
					printf 'already explicit package was marked again: %s\n' "$pkg" >&2
					exit 8
					;;
				linux-zen)
					touch "$DECLARCH_TEST_TMP/linux-zen-explicit"
					;;
				*)
					printf 'unexpected explicit package: %s\n' "$pkg" >&2
					exit 9
					;;
			esac
		done
		exit 0
		;;
	-Qdtq)
		exit 0
		;;
	*)
		printf 'unexpected pacman call: %s\n' "$*" >&2
		exit 2
		;;
esac
EOF
chmod +x "$tmp/bin/pacman"

cat > "$tmp/archpkgs.md" <<'EOF'
# workstation

```archpkgs
linux linux-zen
```
EOF

printf 'y\n' | DECLARCH_TEST_TMP="$tmp" PATH="$tmp/bin:$PATH" ./bin/declarch --file "$tmp/archpkgs.md" --apply > "$tmp/out"

grep -q 'Installing repo packages...' "$tmp/out"
grep -q 'Done.' "$tmp/out"

printf 'apply stdin ok\n'
