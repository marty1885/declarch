PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

.PHONY: install uninstall test

install:
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 0755 bin/declarch "$(DESTDIR)$(BINDIR)/declarch"

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/declarch"

test:
	sh test/parser.sh
	sh test/dry-run.sh
	sh test/unknown-package.sh
	sh test/apply-stdin.sh
