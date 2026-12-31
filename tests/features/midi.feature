@issue-7
Feature: Write the notes as reliable MIDI
  Issue #7. The MIDI is a Standard MIDI File that any MIDI program reads, holding the
  notes exactly as the transcriber found them: each note's pitch, timing to the
  millisecond with no snapping to a beat, pitch bends and loudness.

  Each scenario names what it's tested on. "Notes" means a list of notes written out in
  the scenario, each with its pitch and its start and length in seconds, so the MIDI is
  checked on its own, with no harp or recording involved. "VCSL" means phrases built from the
  VCSL blow notes, so the whole path from sound to MIDI is checked. Each scenario
  is @pending until the work it describes is done.

  Rule: The file is standard MIDI that any program reads

    @pending
    Scenario: The file says how to play it back
      Not built yet. Tested on notes.

      Given these notes:
        | pitch | start | length |
        | C5    | 0.0   | 0.5    |
        | E5    | 0.5   | 0.5    |
        | G5    | 1.0   | 0.5    |
      When they are written as MIDI
      Then it is a Standard MIDI File with one track
      And it has 500 ticks a quarter note at 120 beats a minute, so a tick is a millisecond
      And it's played on General MIDI's harmonica, program 22 counting from 0
      And its bend range is set to 2 half steps before the first note
      And its track ends with an end of track event

    @pending
    Scenario: No notes is still a file that plays
      Not built yet. Tested on notes: a clip where nothing was found.

      Given no notes
      When they are written as MIDI
      Then it is a Standard MIDI File with one track, and no notes

    @pending
    Scenario: The same notes always give the same file
      Not built yet. Tested on notes, written twice.

      Given these notes:
        | pitch | start | length |
        | C5    | 0.0   | 0.4    |
        | D5    | 0.4   | 0.4    |
        | E5    | 0.8   | 0.4    |
        | F5    | 1.2   | 0.4    |
        | G5    | 1.6   | 0.4    |
      When they are written as MIDI twice
      Then the two files are byte for byte the same

  Rule: Each note is in the MIDI exactly as it was found

    @pending
    Scenario: Notes start and end on the millisecond they were found
      Not built yet. Tested on notes. Nothing is moved to fit a beat.

      Given notes starting at 0.123 s, 0.4567 s and 1.001 s
      When they are written as MIDI
      Then they start at ticks 123, 457 and 1001, and end where they were found to end

    @pending
    Scenario: Timing doesn't drift over a whole song
      Not built yet. Tested on notes: one a second for 5 minutes.

      Given a note every second for 5 minutes
      When they are written as MIDI
      Then the last note starts at tick 299000, within 1 tick

    @pending
    Scenario: Every note that starts also ends
      Not built yet. Tested on notes. A note left on plays forever in a synth.

      Given these notes:
        | pitch | start | length |
        | C5    | 0.0   | 0.3    |
        | E5    | 0.3   | 0.3    |
        | G5    | 0.6   | 0.3    |
        | E5    | 0.9   | 0.3    |
        | C5    | 1.2   | 0.3    |
      When they are written as MIDI
      Then each note on has a note off for the same pitch after it
      And no pitch is turned on twice without a note off between

    @pending
    Scenario: A note repeated with no gap is still separate notes
      Not built yet. Tested on notes, as issue #4 finds them for a note articulated
      again: each starts the moment the last ends. Each note's note off comes before
      the next note on at the same tick, so a synth doesn't merge them or leave one on.

      Given these notes:
        | pitch | start | length |
        | C5    | 0.0   | 0.3    |
        | C5    | 0.3   | 0.3    |
        | C5    | 0.6   | 0.3    |
      When they are written as MIDI
      Then it holds 3 notes of C5, and each ends before the next starts

    @pending
    Scenario: A note's pitch bends follow its pitch
      Not built yet. Tested on notes. A bend is written each time the pitch moves 2 cents
      or more, and the wheel is centered again after the last note.

      Given a note held at -10 cents, bent to -60 cents, then back to -10 cents
      When it is written as MIDI
      Then its pitch read back from the bends is always within 2 cents of its pitch
      And the bend is back at the center after the note

    @pending
    Scenario: Each note starts at its own pitch
      Not built yet. Tested on notes. A bend left over from one note mustn't carry into
      the next.

      Given a note bent to -50 cents, then a note at 0 cents
      When they are written as MIDI
      Then the second note starts with the bend at the center

    @pending
    Scenario: Louder notes are struck harder
      Not built yet. Tested on notes. -50 dB is soft and -6 dB is loud.

      Given a note at -40 dB and a note at -10 dB
      When they are written as MIDI
      Then the louder note's velocity is higher, and both are between 1 and 127

  Rule: The MIDI holds what was played

    @pending
    Scenario Outline: <group>: the MIDI holds every note transcribed, and <found>% of the notes played
      Not built yet. Tested on VCSL: <clips>. Each clip is transcribed, written as MIDI
      and read back. The MIDI must hold exactly the notes transcribed: same
      pitch, start and end to the millisecond. Against what was played, a note counts
      as found when it has the pitch played and starts within 50 ms.

      Given every clip of <group>
      When each is transcribed and written as MIDI
      Then the MIDI holds exactly the notes transcribed
      And at least <found>% of the notes played are in the MIDI
      And at most <extra>% of the notes in the MIDI weren't played

      Examples:
        | group          | found | extra | clips                                                     |
        | phrases        | 95    | 5     | the phrases in pitch.feature's levels 5 to 9              |
        | repeated notes | 95    | 5     | the repeated notes in notes.feature, articulated 3 times |
        | slurs          | 95    | 5     | the slurs in notes.feature                                |

  Rule: The MIDI can be saved on its own

    @pending
    Scenario: --midi writes the MIDI to a file
      Not built yet. Tested on VCSL.

      Given a recording of blow holes 4, 5 and 6 on a C harp
      When the transcriber is run on it with --harp C --midi lick.mid
      Then lick.mid is a Standard MIDI File holding the notes C5, E5 and G5
