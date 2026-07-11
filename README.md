# declarch

Declaration-based Arch Linux package management from Markdown notes.

`declarch` reads `~/.archpkgs.md`, extracts every fenced code block whose language is `archpkgs`, and treats the package names inside those blocks as the packages you intentionally want to keep installed.

````markdown
## base system

```archpkgs
linux linux-zen base base-devel
```

## C/C++ work

```archpkgs
gcc cmake vim
```
````

On sync it:

- upgrades the system with `pacman -Syu` when run with `--apply`
- installs declared packages that are missing from official repos
- installs declared packages that are missing from AUR using `paru`, `yay`, or `--aur-helper`
- marks declared installed packages as explicit
- marks installed explicit packages that are not declared as dependencies
- removes unused dependencies reported by `pacman -Qdtq`

The default mode compares the current system to the profile, prints what
would be installed, demoted, and removed if unused, then asks before making
changes. Use `--dry-run` to scan without the confirmation prompt.

```sh
declarch
declarch --dry-run
declarch --apply
declarch --apply --yes
declarch --file ./archpkgs.md --aur-helper paru --apply
```

## Manifest format

Only fenced blocks marked `archpkgs` are read.

````markdown
This prose is ignored.

```archpkgs
# comments are allowed
linux
base base-devel
gcc cmake vim
```
````

Package names are whitespace-separated. Inline comments beginning with ` #` inside an `archpkgs` block are ignored.

## Install

```sh
make install
```

Set `PREFIX` if you want another destination:

```sh
make PREFIX="$HOME/.local" install
```

## Notes

This tool intentionally uses pacman's install reason database. Anything not listed in your Markdown file can be demoted to a dependency, and unused dependencies can then be removed. Run without `--apply` first and keep core packages such as `base`, kernels, bootloader tools, network tools, and your shell in the manifest.
