@issue-7
Feature: Write the notes as MIDI
  Issue #7. The MIDI holds the notes as played, timed exactly with no snapping to a
  beat, with each note's pitch bends and its hole as a lyric. It follows the conventions
  of the site's listener (site/assets/js/listener/export.js), so a file from either one
  opens the same way in a notation program or a synth.

  Each scenario names what it's tested on. "Notes" means a list of notes written out in
  the scenario, so the MIDI is checked on its own. "VCSL" means phrases built from the
  VCSL blow notes, so the whole path from sound to MIDI is checked. Each scenario
  is @pending until the work it describes is done.

  Rule: The MIDI is the same as the site's listener writes

    @pending
    Scenario: The same notes give the same file as the listener's
      Not built yet. Tested on notes, with a bend, a note off the harp, and two notes at
      the same moment one ends and the next starts. Needs Node, as the harp layout check
      does.

      Given the notes 4 at 0.1 s, -4' bending from -30 to -50 cents, and 5 starting as 4 ends
      When they are written as MIDI on a C harp
      And the site's listener writes the same notes as MIDI
      Then the two files are byte for byte the same

    @pending
    Scenario: The file says how to play it back
      Not built yet. Tested on notes.

      Given the notes 4 5 6 on a C harp
      When they are written as MIDI
      Then it has one track, at 500 ticks a quarter note and 120 beats a minute, so a tick is a millisecond
      And it's played on General MIDI's harmonica, program 22 counting from 0
      And its bend range is set to 2 half steps before the first note

  Rule: Each note is in the MIDI as it was found

    @pending
    Scenario: Notes start and end on the millisecond they were found
      Not built yet. Tested on notes. Nothing is moved to fit a beat.

      Given notes starting at 0.123 s, 0.4567 s and 1.001 s
      When they are written as MIDI
      Then they start at ticks 123, 457 and 1001, and end where they were found to end

    @pending
    Scenario: Each note's hole is its lyric
      Not built yet. Tested on notes, so notation programs show the tab under the notes.

      Given the notes 4 -4 -4' 6 on a C harp
      When they are written as MIDI
      Then their lyrics are 4 -4 -4' 6, each at its note's start

    @pending
    Scenario: A note with no hole has no lyric
      Not built yet. Tested on notes, without a harp key, and with a note the harp can't
      play.

      Given a note of C4 with no harp key, and a note of C#4 on a C harp
      When they are written as MIDI
      Then both notes are in it, and neither has a lyric

    @pending
    Scenario: A note's pitch bends follow its pitch
      Not built yet. Tested on notes. A bend is written each time the pitch moves 2 cents
      or more, and the wheel is centered again after the last note.

      Given a note held at -10 cents, bent to -60 cents, then back to -10 cents
      When it is written as MIDI
      Then its pitch read back from the bends is always within 2 cents of its pitch
      And the bend is back at the center after the note

    @pending
    Scenario: Louder notes are struck harder
      Not built yet. Tested on notes, using the listener's scale: -50 dB is soft and -6
      dB is loud.

      Given a note at -40 dB and a note at -10 dB
      When they are written as MIDI
      Then the louder note's velocity is higher, and both are between 1 and 127

  Rule: The MIDI holds what was played

    @pending
    Scenario Outline: <group>: <found>% of notes played are in the MIDI, with at most <extra>% extra
      Not built yet. Tested on VCSL: <clips>. Each clip is transcribed, written as MIDI
      and read back with mido. A note counts as found when it has the pitch played and
      starts within 50 ms of when it was played.

      Given every clip of <group>
      When each is transcribed and written as MIDI
      Then at least <found>% of the notes played are in the MIDI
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

      Given a recording of holes 4 5 6 blow on a C harp
      When the transcriber is run on it with --harp C --midi lick.mid
      Then lick.mid is a MIDI file that mido reads, with the notes 4 5 6 and their lyrics
