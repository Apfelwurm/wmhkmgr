PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share
SYSTEMDUSERDIR ?= $(PREFIX)/lib/systemd/user
APP_ID = io.github.apfelwurm.wmhkmgr

all:

install:
	install -Dm755 wmhkmgr $(DESTDIR)$(BINDIR)/wmhkmgr
	install -Dm644 $(APP_ID).desktop $(DESTDIR)$(DATADIR)/applications/$(APP_ID).desktop
	install -Dm644 config.example.toml $(DESTDIR)$(DATADIR)/doc/wmhkmgr/config.example.toml
	install -d $(DESTDIR)$(SYSTEMDUSERDIR)
	sed 's|@BINDIR@|$(BINDIR)|' wmhkmgr.service > $(DESTDIR)$(SYSTEMDUSERDIR)/wmhkmgr.service

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/wmhkmgr \
	      $(DESTDIR)$(DATADIR)/applications/$(APP_ID).desktop \
	      $(DESTDIR)$(DATADIR)/doc/wmhkmgr/config.example.toml \
	      $(DESTDIR)$(SYSTEMDUSERDIR)/wmhkmgr.service

.PHONY: all install uninstall
