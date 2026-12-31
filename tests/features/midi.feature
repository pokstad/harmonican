@issue-7
Feature: Write the notes as MIDI that any music program plays as they were found
  Issue #7. The transcriber writes the notes it found as a MIDI file, which any music
  program can open, play and show as notes. Each note is held as it was found: its
  pitch, when it starts and ends to the nearest millisecond, how its pitch bends while
  it's held, and how loud it is. Nothing is moved to fit a beat.

  A few MIDI words are used. A note is a "note on" where it starts and a "note off"
  where it ends. Its loudness is its "velocity", from 1, the softest, to 127, the
  loudest. A "bend" slides the pitch of the note playing up or down; with no bend a
  note plays at its plain pitch. Time in the file is counted in "ticks".

  Each scenario says what it's tested on. "A note list" means notes written out in the
  scenario, so the MIDI is checked on its own, with no recording. A note's cents are
  how far its pitch sits from the pitch named, over time, as the transcriber traces
  it. Its loudness is in dB below the loudest a recording can hold, which is 0 dB.
  "VCSL" means phrases built from the VCSL notes, so the whole path from sound to MIDI
  is checked. Every scenario is @pending until it is built.

  Rule: Any music program opens the file and plays it on a harmonica

    @pending
    Scenario: The file opens and plays on a harmonica sound
      Not built yet. Tested on a note list.

      Given this note list:
        | pitch | start | length |
        | C5    | 0.0   | 0.5    |
        | E5    | 0.5   | 0.5    |
        | G5    | 1.0   | 0.5    |
      When it is written as MIDI
      Then it is a Standard MIDI File with one track, holding the notes C5, E5 and G5
      And it asks for General MIDI's harmonica sound
      And its track is closed after the last note, as the standard requires

    @pending
    Scenario: A tick is a millisecond
      Not built yet. Tested on a note list. The file is set to 500 ticks a beat at 120
      beats a minute: a beat is half a second, so a tick is a millisecond. A program
      that shows a beat grid will show 120 beats a minute, which isn't the song's tempo.

      Given this note list:
        | pitch | start | length |
        | C5    | 0.0   | 0.5    |
        | E5    | 1.0   | 0.5    |
      When it is written as MIDI
      Then it has 500 ticks a beat at 120 beats a minute
      And E5 starts at tick 1000

    @pending
    Scenario: Every program bends a note by the same amount
      Not built yet. Tested on a note list. Before its first note, the file sets the
      furthest a bend goes to 2 half steps either way, so no program guesses.

      Given this note list:
        | pitch | start | length |
        | C5    | 0.0   | 0.5    |
      When it is written as MIDI
      Then the furthest bend is set to 2 half steps before C5 starts

    @pending
    Scenario: No notes is still a file that opens
      Not built yet. Tested on a note list with nothing in it, as for a clip where no
      note was found.

      Given an empty note list
      When it is written as MIDI
      Then it is a Standard MIDI File with one track and no notes

    @pending
    Scenario: The same notes always give the same file
      Not built yet. Tested on a note list, written twice.

      Given this note list:
        | pitch | start | length |
        | C5    | 0.0   | 0.4    |
        | D5    | 0.4   | 0.4    |
        | E5    | 0.8   | 0.4    |
      When it is written as MIDI twice
      Then the two files are byte for byte the same

  Rule: Each note starts and ends on the millisecond it was found

    @pending
    Scenario: Notes start and end on the nearest millisecond
      Not built yet. Tested on a note list.

      Given this note list:
        | pitch | start  | length |
        | C5    | 0.123  | 0.2    |
        | E5    | 0.4567 | 0.3    |
        | G5    | 1.001  | 0.5    |
      When it is written as MIDI
      Then the notes start at ticks 123, 457 and 1001
      And they end at ticks 323, 757 and 1501

    @pending
    Scenario: Timing doesn't drift over a whole song
      Not built yet. Tested on a note list. A third of a second isn't a whole number of
      milliseconds, so each start is rounded on its own and the rounding never adds up.

      Given a note list of C5 every third of a second for 5 minutes, each 0.2 s long
      When it is written as MIDI
      Then each note starts at its start rounded to the millisecond
      And the 900th note starts at tick 299667

    @pending
    Scenario: Every note that starts also ends
      Not built yet. Tested on a note list. A note left on plays forever.

      Given this note list:
        | pitch | start | length |
        | C5    | 0.0   | 0.3    |
        | E5    | 0.3   | 0.3    |
        | G5    | 0.6   | 0.3    |
      When it is written as MIDI
      Then each note on has a note off for the same pitch after it
      And nothing is playing after tick 900

    @pending
    Scenario: A note repeated with no gap is still separate notes
      Not built yet. Tested on a note list, as issue #4 finds a hole articulated again:
      each note starts the moment the one before ends.

      Given this note list:
        | pitch | start | length |
        | C5    | 0.0   | 0.3    |
        | C5    | 0.3   | 0.3    |
        | C5    | 0.6   | 0.3    |
      When it is written as MIDI
      Then it holds 3 notes of C5, starting at ticks 0, 300 and 600
      And at ticks 300 and 600, the note off of the note before comes before the note on

    @pending
    Scenario: Tick 0 is the start of the clip
      Not built yet. Tested on VCSL. Only the part of the recording that's transcribed
      is in the MIDI.

      Given 1 second of silence, then hole 4 blow on a C harp for 0.5 seconds
      When I run the transcriber on it with --harp C --from 0.5 --midi lick.mid
      Then the note in lick.mid starts within 50 ticks of tick 500

  Rule: Each note bends and sounds as it was found

    @pending
    Scenario: A note's bends follow its pitch
      Not built yet. Tested on a note list.

      Given a C5 from 0.0 to 1.0 seconds, traced at these cents:
        | time | cents |
        | 0.0  | -10   |
        | 0.4  | -10   |
        | 0.6  | -60   |
        | 0.8  | -10   |
        | 1.0  | -10   |
      When it is written as MIDI
      Then its pitch, read back from its bends, is within 2 cents of each traced time
      And there is no bend once it ends

    @pending
    Scenario: A bend doesn't carry into the next note
      Not built yet. Tested on a note list.

      Given a C5 from 0.0 to 0.5 seconds traced at -50 cents
      And a D5 from 0.5 to 1.0 seconds traced at 0 cents
      When they are written as MIDI
      Then D5 starts with no bend

    @pending
    Scenario: A bend further than 2 half steps stops at 2 half steps
      Not built yet. Tested on a note list. The file can't bend further than its set
      range, so the furthest bend is held until the pitch comes back within it.

      Given a C5 from 0.0 to 1.0 seconds, traced from 0 cents down to -300 cents
      When it is written as MIDI
      Then its bend never goes past 2 half steps down
      And it is within 2 cents of its traced pitch wherever that is within 2 half steps

    @pending
    Scenario Outline: A note at <loudness> dB has a velocity of <velocity>
      Not built yet. Tested on a note list. Loudness is spread evenly in dB from -50 dB,
      the softest a harp is played, to -6 dB, the loudest before a recording distorts.
      Anything softer is 1, and anything louder is 127.

      Given a C5 from 0.0 to 0.5 seconds at <loudness> dB
      When it is written as MIDI
      Then its velocity is <velocity>

      Examples:
        | loudness | velocity |
        | -60      | 1        |
        | -50      | 1        |
        | -28      | 64       |
        | -6       | 127      |
        | 0        | 127      |

  Rule: The MIDI holds the notes the transcriber found

    @pending
    Scenario Outline: <group>: the MIDI holds exactly the notes transcribed
      Not built yet. Tested on VCSL: <clips>. Each clip is transcribed and written as
      MIDI, and the MIDI is read back.

      Given every clip of <group>
      When each is transcribed and written as MIDI
      Then the MIDI holds the same notes as the transcription, with the same pitches
      And each starts and ends on the transcription's millisecond
      And each is within 2 cents of its traced pitch, read back from its bends
      And each has the velocity its loudness gives

      Examples:
        | group          | clips                                                    |
        | phrases        | the phrases in pitch.feature's levels 5 to 9             |
        | repeated notes | the repeated notes in notes.feature, articulated 3 times |
        | slurs          | the slurs in notes.feature                               |

    @pending
    Scenario Outline: <group>: <found>% of the notes played are in the MIDI, with at most <extra>% extra
      Not built yet. Tested on VCSL: <clips>. The same thresholds as the transcriber's
      own. A note counts as found when it's on the right hole and starts within 50 ms
      of when it was played.

      Given every clip of <group>
      When each is transcribed and written as MIDI
      Then at least <found>% of the notes played are in the MIDI
      And at most <extra>% of the notes in the MIDI weren't played

      Examples:
        | group          | found | extra | clips                                                    |
        | phrases        | 95    | 5     | the phrases in pitch.feature's levels 5 to 9             |
        | repeated notes | 95    | 5     | the repeated notes in notes.feature, articulated 3 times |
        | slurs          | 95    | 5     | the slurs in notes.feature                               |

  Rule: --midi saves the MIDI on its own

    @pending
    Scenario: --midi writes the MIDI to a file
      Not built yet. Tested on VCSL.

      Given holes 4 5 6 blow on a C harp, each 0.3 seconds
      When I run the transcriber on it with --harp C --midi lick.mid
      Then lick.mid is a Standard MIDI File holding C5, E5 and G5
      And each starts within 50 ms of when it was played
