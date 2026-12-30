# Harmonican

A Python command-line tool, the transcriber, that turns a harmonica recording into a transcription: its audio, MIDI and harmonica tab in one HTML file. It's for making high quality riff and song pages for the [Spit Fid site](https://pokstad.github.io/spitfid/). The plan and progress are in [issue #2](https://github.com/pokstad/spitfid/issues/2) of the site's repo, where the issue numbers below are.

So far it reads a recording, trims it to the clip to analyze (#3), and finds the notes and their holes (#4). It splits a note articulated again with no gap, and keeps a note with vibrato or a slur whole (#5). Bends, noisy and echoing rooms, and writing the transcription come next.

```
python -m transcriber lick.m4a --harp C --from 12.4 --to 15.8 -o lick.html
```

`python -m transcriber --help` lists every option. `--json` prints each note found, with its times and pitch.

## Setup and tests

Set up once with Python 3.12 or later, in a virtual environment:

```
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt -e '.[test]'
```

Tasks run with [Invoke](https://www.pyinvoke.org), the same way locally and in CI, from anywhere in the repo. `invoke --list` shows every task. The main ones:

- `invoke test`: the transcriber's tests
- `invoke requirements`: which requirements are met, by issue
- `invoke check-files`: the file rules
- `invoke ci`: everything CI runs
- `invoke fixture`: make an audio fixture

WAV, FLAC, OGG and MP3 are read without anything else installed. Other formats, such as M4A, need `ffmpeg` (`brew install ffmpeg`); without it, the tests for them are skipped locally. The harp layout test needs Node 22, and is skipped without it. CI installs both, so every test runs there, in `.github/workflows/ci.yml`.

## Layout

- `src/transcriber/`: the package
  - `cli.py`: the command line
  - `audio.py`: reading recordings and trimming them
  - `pitch.py`: finding the pitch over time, and the notes
  - `harp.py`: the harp's layout, matching the site listener's `harp.js`
  - `fixtures.py`: making audio fixtures
- `tests/`: the tests, run with pytest
  - `features/`: the requirements, by issue
  - `recordings.py`: the recorded notes, and phrases built from them
  - `listener/`: a copy of the site listener's harp layout, to check the transcriber's against
- `tests/fixtures/audio/`: audio fixtures, each listed in its `SOURCES.md`
- `tools/`: the file rules and the requirements report, with their own tests
- `tasks.py`: the Invoke tasks

## Requirements

Each issue's requirements are written as scenarios in a feature file in `tests/features`, such as `pitch.feature` for #4, and run as tests with [pytest-bdd](https://pytest-bdd.readthedocs.io). See which are met with:

```
invoke requirements
```

It lists each requirement as met (✓), not met (✗, with why) or pending (…, waiting on what its description says). In CI, the same list is on each run's summary page. A requirement that isn't met yet but is planned is tagged `@pending`. A feature's steps are in the test file of the same name, such as `test_pitch.py`.

### Accuracy

The accuracy requirements in `pitch.feature` have tables of notes and phrases played on real harps, in levels that get harder. To test more playing, add a row to an `Examples` table.

| Level | What's played |
| --- | --- |
| 1 | Steady single notes |
| 2 | Soft and accented notes |
| 3 | Vibrato and hand vibrato |
| 4 | Staccato |
| 5 | Phrases with gaps between notes |
| 6 | Notes run together, and octave leaps |
| 7 | The same note repeated |
| 8 | Fast notes, and mixed styles |
| 9 | Background noise |

The notes are in `tests/fixtures/audio/vcsl`, from [VCSL](https://github.com/sgossner/VCSL) (CC0). They're all blow notes; draw notes and bends aren't covered yet.

The requirements in `notes.feature` test whole kinds of playing against found and extra thresholds. Articulated, slurred and held phrases are built from the VCSL notes by `tests/recordings.py`: an articulation is a 30 ms dip of 20 dB in one held note, and a slur fades one note into the next over 40 ms. A note counts as found when it's on the right hole and starts within 50 ms of when it was played.

## Adding an audio fixture

Fixtures are short segments of recordings, made with:

```
invoke fixture recording.m4a c-harp-bends --start 1:02 --end 1:08 \
  --url https://example.org/recording --license CC0 --credit "Who played it" \
  --notes "C harp: -4 -4' -4 -3' -3"
```

It writes `tests/fixtures/audio/c-harp-bends.flac`, mono FLAC of at most 10 seconds, and adds its entry to `SOURCES.md`. Accuracy checks need real harmonica recordings; synthesized audio is only for testing file handling.

## File rules

Every file in the repo follows these, checked by `invoke check-files` on every push and pull request:

- no file over 1 MB,
- all audio mono FLAC, at most 10 seconds long: no WAV or other formats,
- each audio file listed in a `SOURCES.md` beside it, saying where it came from and its license.
