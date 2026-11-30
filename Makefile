PREFIX ?= /usr
SYSCONFDIR ?= /etc
DESTDIR ?=

BINDIR = $(DESTDIR)$(PREFIX)/bin
APPDIR = $(DESTDIR)$(PREFIX)/share/applications
ICONDIR = $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
CONFDIR = $(DESTDIR)$(SYSCONFDIR)/hackerrank-desktop
DOCDIR = $(DESTDIR)$(PREFIX)/share/doc/hackerrank-desktop

.PHONY: install uninstall

install:
	install -Dm755 hackerrank-desktop "$(BINDIR)/hackerrank-desktop"
	install -Dm644 hackerrank-desktop.desktop "$(APPDIR)/hackerrank-desktop.desktop"
	install -Dm644 hackerrank-desktop.svg "$(ICONDIR)/hackerrank-desktop.svg"
	install -Dm644 config.env "$(CONFDIR)/config.env"
	install -Dm644 README.md "$(DOCDIR)/README.md"
	install -Dm644 howto.md "$(DOCDIR)/howto.md"

uninstall:
	rm -f "$(BINDIR)/hackerrank-desktop"
	rm -f "$(APPDIR)/hackerrank-desktop.desktop"
	rm -f "$(ICONDIR)/hackerrank-desktop.svg"
	rm -f "$(CONFDIR)/config.env"
	rm -rf "$(DOCDIR)"
