# Sounds

The Control window plays sound effects and board music through the host's Mac. The Display
window and the phones are silent.

| Sound | File | When it plays |
|---|---|---|
| Wrong answer | `incorrect` | A team is marked wrong (clue, Daily Double, or Final) |
| Timer running out | `timer_warning` | The last 5 seconds of the clue timer; ticks speed up and end with a tone at zero |
| Daily Double | `daily_double` | The game enters the Daily Double phase |
| Final Macpardy | `final_macpardy` | The Final Macpardy category is revealed |
| Background music | the chosen soundtrack | Looping, quietly, while the board is showing |
| Final Macpardy music | the chosen Final soundtrack | Looping, quietly, while the Final Macpardy question is up |

The timer warning stops when the timer is paused or reset or the phase changes. Pausing and
resuming inside the last 5 seconds picks the ticks up at the matching point.

## Soundtracks

The host picks the board music and, separately, the Final Macpardy music (#123):

| Soundtrack | Plays on | File |
|---|---|---|
| Board Room (default) | Board | `background_music.wav` |
| The Thinking Room | Board | `music_thinking_room.mp3` |
| Lounge Keys | Board | `music_lounge_keys.wav` |
| Retro Arcade | Board | `music_retro_arcade.wav` |
| Countdown Pulse | Board | `music_countdown_pulse.wav` |
| *Your audio file* | Board or Final | a copy in `Application Support/Macpardy/Music/` |
| Sudden Death Finale (default) | Final Macpardy question | `final_sudden_death_finale.mp3` |
| The Last Tally | Final Macpardy question | `final_the_last_tally.mp3` |

`SoundCue.music` says which list a phase plays from. The Final music starts when the Final
question is revealed and stops when the game moves on to the answers. The *Background
Music* switch turns both off.

**Settings > Sound > Your Track > Add Audio File…** takes one MP3, M4A, WAV or AIFF file (anything
`AVAudioPlayer` can play; others are refused with an alert). Macpardy copies it into its own
container and chooses it for the board, so the original can move and no bookmark or new
entitlement is needed. It can also be picked as the Final Macpardy music. Adding another
replaces it; **Remove** deletes the copy and puts the board and Final choices back to their
defaults (Board Room, Sudden Death Finale) where it was chosen.
The file name shows in the menu and Settings and the file picker logs it; other log lines
say only "custom".

Picking another track while the board music plays switches it straight away. **Settings >
Sound** can preview a track: it plays once through, and the board music waits until the
preview ends, is stopped, or Settings closes.

## Settings

The toolbar's **Sound** menu and **Settings > Sound** (⌘,) have the same two switches, *Sound
Effects* and *Background Music*, and the same *Soundtrack* and *Final Macpardy Music* choices. Settings also has the
preview buttons and a *Music Volume* slider (25% by default). All of it is remembered between
launches (`UserDefaults`, `sound.*` keys). Both screens bind straight to `SoundPlayer.shared`
(not `@AppStorage`, since the player caches its values), so they always agree.

## Files

`Macpardy/Resources/Sounds/*.wav` are synthesized placeholders (generated from sine and saw
waves, so nothing to license), not recordings. The three `.mp3` soundtracks are recordings
added by the maintainer, who has the rights to ship them with the app.

To use your own recording, replace the file with one of the same name and format.
No code changes are needed. The file names are the raw values of `SoundEffect` and
`Soundtrack.fileName`. To add a soundtrack, add its file, a `Soundtrack` case (with its
`fileExtension`), put it in `Soundtrack.board` or `Soundtrack.final`, and add its
`sound.soundtrack.*` strings.

## Code

- `Services/Sound/SoundEffect.swift` — the effects, and `SoundCue` (what each game phase triggers).
- `Services/Sound/Soundtrack.swift` — the music tracks the host can choose.
- `Services/Sound/SoundPlayer.swift` — `SoundPlayer.shared`: the switches, soundtrack, volume and preview.
- `MacpardyApp` forwards phase changes to `SoundPlayer.handle(phase:)`; `GameTimer` starts the
  warning; the score buttons play the wrong-answer sound.
- Sound uses no new entitlements.
