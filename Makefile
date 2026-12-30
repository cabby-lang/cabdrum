# CabDrum: a drum machine for practice and teaching, in Cabby.
#
#   make            cabdrum, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts, and its window run
#                   by a script with no screen
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#   make apk        cabdrum.apk, an Android app (Cabby's android/README.md
#                   says what that needs)
#
# Needs Cabby 1.131.0 or newer (sound.sequencer), with its gui and sound
# libraries.

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabdrum

cabdrum: $(SOURCES)
	$(CABBY) -c src/cabdrum.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabdrum.cby --android --app-name CabDrum --app-id org.cabby.cabdrum -o cabdrum.apk

check:
	$(CABBY) --check src/cabdrum.cby
	$(CABBY) --style src/cabdrum.cby src/beats.cby

test: cabdrum
	tests/run.sh ./cabdrum

# CabDrum as a Mac app (CabDrum.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabDrum.app: cabdrum data/cabdrum.svg
	$(CABBY_MAC_APP) CabDrum ./cabdrum data/cabdrum.svg

install: cabdrum
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabdrum $(DESTDIR)$(PREFIX)/bin/cabdrum
	install -m 644 cabdrum.desktop $(DESTDIR)$(PREFIX)/share/applications/cabdrum.desktop
	install -m 644 data/cabdrum.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabdrum.svg
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabDrum.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabDrum.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabDrum.app && \
		cp -R CabDrum.app $(DESTDIR)$(APPLICATIONS)/CabDrum.app && \
		echo "CabDrum is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabDrum.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabDrum.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabdrum $(DESTDIR)$(PREFIX)/share/applications/cabdrum.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabdrum.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabdrum cabdrum.apk
	rm -rf CabDrum.app shots

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabdrum apk: $(CABBY_BUILT)
