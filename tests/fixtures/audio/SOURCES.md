# Where each audio fixture came from

Every audio file in this folder has an entry here, headed by its file name, saying where it came from, its license, and what's played. `invoke check-files` fails for a file without one, and `invoke fixture` adds the entry when it makes a fixture.

All audio in the repo is mono FLAC, at most 10 seconds long and at most 1 MB.

## tone.flac
- From: synthesized by tests/fixtures/make_audio.py (`invoke synth-fixtures`)
- License: part of this repo
- Notes: a reedy tone at G5, hole 6 blow on a C harp, for 1 second. Not a real harmonica: used only to test reading and trimming audio, never for accuracy.
- Made: mono FLAC, 44100 Hz, 1.00 s
