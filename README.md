# CabDrum

A drum machine for practice and teaching, in [Cabby](https://github.com/cabby-lang/cabby), for the desktop and for a phone, in the suite's look (cards apart, in Cabpatch's Cabby style). Beats to play along with, each with a fill, and beats of your own.

```sh
cabdrum
```

## Play

- **The beat**, at the top: 18 to choose from, by style. Starting out (a first beat, eighths), Rock (eighths, sixteenths, a ballad), Pop and disco (four on the floor), Soul (Motown), Funk (with ghost notes), Hip hop (swung), Shuffle and blues (a shuffle, a slow blues in 12/8), Jazz (swing on the ride), Reggae (one drop), Latin (bossa nova), Country (the train beat), Punk, and Waltz and 6/8. Your own beats are at the end, under Yours.
- **The count**, as big as it goes, to read from across a room: the beat of the bar, the first one lit. Under it, the beat's parts as they're counted (1 e & a, or 1 & a in a shuffle), the one now lit, and the bar, with "fill" when it's the fill.
- **The tempo**, with − and +, the track under it, the wheel, the arrow keys, or **Tap** it in.
- **Count-in**: a bar of clicks before the beat starts, so you know when to come in.
- **Click**: a click on every beat, with the beat.
- **Fills**: every fourth bar is the beat's fill.
- **Speed up**: two (or five) beats a minute faster every four bars, for working a part up to speed.
- **Leave out**: tap a drum to leave it out of the beat, for a student to play it.

## Beat

Every drum's row of steps, small, with the step playing outlined. Tap a step to change it: off, a hit, an accent, and off again. The drum being changed is shown big underneath, a row for each beat (1 e & a), to tap with a finger.

- **Beat** or **Fill**: which of the two you're changing.
- **4/4**, **3/4**, **6/8**, or **Shuffle** (4/4 in triplets): the bar's length.
- **+ Drum** and **Remove**: drums from the whole General MIDI kit (toms, cymbals, cowbell, tambourine, congas, a triangle...).
- **Swing**: every other step a little late, from 50% (straight) to 75%.
- **Save** keeps it as one of yours ("Funk (yours)", for a library beat you've changed). **Delete** takes one of yours away.
- **Export** saves four bars of it as a MIDI file and a WAV file, in `~/Music/CabDrum` (on a phone, CabDrum's own folder).
- **To CabBus** saves it, then opens the MIDI file in CabBus as a drum track.

## Pads

The beat's drums as big pads, to play along on, with the beat or without it. On a computer, **A S D F J K L ;** play them too.

## Its time

The beat is played by Cabby's sound sequencer. Each hit is played by the sound itself at its exact moment, not by a timer in the program, so the beat is steady however busy the computer or phone is. On a phone, a tapped pad sounds a little after the tap (10 to 40 milliseconds, as phones go); the beat itself is exact.

The drums are the SoundFont's kit on a computer that has one (FluidR3: `soundfont-fluid` on Arch, `fluid-soundfont-gm` on Debian). Otherwise, as on a phone, they're Cabby's own drums.

## Keys

| | |
|---|---|
| **Space** | started, or stopped |
| **Tab** | Play, Beat, Pads |
| **Up**, **Down** | a beat a minute faster, or slower (**Page Up**, **Page Down**: ten) |
| **T** | the tempo tapped in |
| **A S D F J K L ;** | on Pads: the pads |
| **Escape** | a list closed, or stopped (a phone's Back) |

Its settings are kept in `~/.config/cabdrum/settings`: the beat, the count-in, the click, fills, speeding up. Your beats are kept in its save folder (`~/.local/share/cabdrum/beats`), one file each, as text:

```text
beat Rock 8ths
style Rock
tempo 100
steps 16 4
swing 50
kick      | X.......X.x..... | X.......X.......
snare     | ....X.......X... | ....X...........
hi-hat    | X.x.x.x.X.x.x.x. | X.x.x.x.........
high tom  | ................ | ........x.x.....
floor tom | ................ | ............x.XX
```

Each drum's line has its name, its steps in the beat, and its steps in the fill. `X` is an accent, `x` a hit, `g` a ghost note (a quiet one), and `.` silent.

## Building it

```sh
make                # cabdrum
make test           # its tests (tests/run.sh)
sudo make install   # with a .desktop file (sudo make uninstall takes it out again)
```

It needs Cabby 1.131.0 or newer (`sound.sequencer`), built with its gui and sound libraries.

### On Android

`make apk` makes `cabdrum.apk`: CabDrum on a phone. CI builds it and runs it in Android's emulator.
