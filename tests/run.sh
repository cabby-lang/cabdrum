#!/bin/sh
# CabDrum's tests: its parts (tests/parts.cby: the library, a beat written
# and read again), and its window run by a script with no screen, a
# phone's size, with no sound played (CABBY_SOUND=none: the sequencer
# still goes on with the clock):
#
#   started: counted in, then bar after bar; fills every fourth bar, and
#   faster every four (speeding up); a drum left out; another beat chosen
#   from the list; a step changed, and the beat saved as yours (and there
#   next time); out as MIDI and WAV; the bar's time changed; a drum added;
#   the pads struck.
#
#   tests/run.sh ./cabdrum [where-to-put-the-pictures]
set -eu
EXE=${1:-./cabdrum}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; echo "--- what it printed"; grep -v "^zone" "$WORK/out" | tail -60; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
has() { grep -qF -- "$1" "$WORK/out" || fail "$2"; }
export CABBY_LOOK="$HERE/look" CABBY_SOUND=none CABDRUM_TELL=1 LANG=C.UTF-8
export SDL_VIDEO_DRIVER=${SDL_VIDEO_DRIVER:-offscreen} CABBY_GUI_PHONE=390x844
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
mkdir -p "$HOME"

# where something can be tapped, as it's drawn: "page list|what|n" -> "x y"
# (the last time it was drawn, with what the script before it did)
at() {
	CABDRUM_ZONES=1 CABBY_GUI_SCRIPT="wait 100; ${3:-} wait 100; close" timeout 60 "$EXE" 2>/dev/null |
		grep -F "|$1|$2 " | tail -1 | awk '{print $(NF-1), $NF}'
}
press() {
	xy=$(CABDRUM_PAGE=${PAGE:-play} at "$1" "$2" "${3:-}")
	[ -n "$xy" ] || fail "no '$1 $2' to tap"
	echo "press 1 $xy; wait 50;"
}
# (real time passing, for the sound's clock, and the script's, for its timer)
listen() {
	s=""
	i=0
	while [ $i -lt "$1" ]; do s="$s pause 50; wait 50;"; i=$((i + 1)); done
	echo "$s"
}
run() {
	CABBY_GUI_SCRIPT="$1 close" timeout 120 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
}

# its parts
cabby "$HERE/parts.cby" >"$WORK/out" 2>&1 || fail "the parts ran"
has "library 18" "the library's 18 beats"
has "rows fit their bars: true" "every row as long as its bar"
has "again: true Rock 8ths 5" "a beat written and read again, the same"
has "marks: Xxg." "an accent, a hit, a ghost note, silence"
has "times: 4/4 3/4 6/8" "time signatures"
has "fitted: 12 Open hat" "a bar made shorter; a drum's label"
ok "its parts: the library, a beat written and read again"

# started at 200: counted in (a bar of four), then bar after bar
faster=""
i=0
while [ $i -lt 10 ]; do faster="$faster key page_up;"; i=$((i + 1)); done
run "wait 100; $faster key space; $(listen 80) $(shot playing) key space; wait 50;"
has "beat Rock 8ths 5 drums 4/4" "the beat it starts with"
has "playing 200 counted in" "started at 200, counted in"
has "count 4" "the count-in: four"
has "count 1" "the count-in: one"
has "bar 0 pattern 0" "the first bar"
has "bar 2 pattern 0" "the third bar"
has "stopped" "Space again: stopped"
ok "started: counted in, then bar after bar, as the clock goes on"

# no count-in, speeding up (+2 every four bars), at 250: the fourth bar a
# fill, then a little faster
no_count=$(press "count in" 0)
speed=$(press "speed up" 0)
faster=""
i=0
while [ $i -lt 15 ]; do faster="$faster key page_up;"; i=$((i + 1)); done
run "wait 100; $no_count $speed $faster key space; $(listen 100) key space; wait 50;"
has "practice false false true 0" "the count-in off"
has "practice false false true 2" "speeding up by 2"
has "bar 3 pattern 1" "the fourth bar: the fill"
has "faster 252" "four bars on: 252"
ok "fills every fourth bar, and faster every four"

# the snare left out (for a student to play)
leave=$(press "leave out" 1)
run "wait 100; $leave"
has "left out snare true" "the snare left out"
ok "a drum left out"

# another beat from the list: Funk
chooser=$(press "choose beat" 0)
funk=$(press "pick" 7 "$chooser")
run "wait 100; $chooser $(shot beats) $funk"
has "beat Funk 3 drums 4/4" "Funk chosen from the list"
ok "another beat chosen"

# on Beat: a step changed (the kick's fourth), saved as yours; there next time
cell=$(PAGE=beat press "cell" 3 "$chooser $funk")
save=$(PAGE=beat press "save" 0)
(CABDRUM_PAGE=beat run "wait 100; $cell $(shot beat) $save") || exit 1
has "step kick 3 x" "the kick's fourth step: a hit"
has "saved Funk (yours)" "saved as yours"
ls "$XDG_DATA_HOME"/cabdrum/beats/*.beat >/dev/null 2>&1 || ls "$HOME"/.local/share/cabdrum/beats/*.beat >/dev/null 2>&1 ||
	[ -n "$(find "$HOME" -name 'Funk (yours).beat')" ] || fail "its file"
run "wait 100;"
has "beat Funk (yours) 3 drums 4/4" "yours, there next time"
ok "a step changed, and the beat saved as yours"

# out: MIDI and WAV, into ~/Music/CabDrum
export_at=$(PAGE=beat press "export" 0)
(CABDRUM_PAGE=beat run "wait 100; $export_at") || exit 1
has "exported true true" "a MIDI file and a WAV file"
[ -s "$HOME/Music/CabDrum/Funk (yours).mid" ] || fail "the MIDI file, in ~/Music/CabDrum"
[ "$(wc -c < "$HOME/Music/CabDrum/Funk (yours).wav")" -gt 100000 ] || fail "the WAV file: four bars"
ok "out as MIDI and WAV"

# the bar's time: 3/4; a drum added (the clap)
waltz=$(PAGE=beat press "time" 1)
add=$(PAGE=beat press "add drum" 0)
clap=$(PAGE=beat press "pick" 6 "$add")
(CABDRUM_PAGE=beat run "wait 100; $waltz $add $clap $(shot added)") || exit 1
has "time 3/4" "3/4"
has "added clap" "the clap added"
ok "the bar's time changed; a drum added"

# the pads: A and S, the kick and the snare
(CABDRUM_PAGE=pads run "wait 100; key a; wait 50; key s; wait 50; $(shot pads)") || exit 1
has "pad kick" "A: the kick"
has "pad snare" "S: the snare"
ok "the pads"
