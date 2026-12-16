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

The timer warning stops when the timer is paused or reset or the phase changes. Pausing and
resuming inside the last 5 seconds picks the ticks up at the matching point.

## Soundtracks

The host picks the background music (#123):

| Soundtrack | File |
|---|---|
| Board Room (default) | `background_music` |
| Lounge Keys | `music_lounge_keys` |
| Retro Arcade | `music_retro_arcade` |
| Countdown Pulse | `music_countdown_pulse` |

| *Your audio file* | a copy in `Application Support/Macpardy/Music/` |

**Settings > Sound > Your Track > Add Audio File…** takes one MP3, M4A, WAV or AIFF file (anything
`AVAudioPlayer` can play; others are refused with an alert). Macpardy copies it into its own
container and chooses it, so the original can move and no bookmark or new entitlement is
needed. Adding another replaces it; **Remove** deletes the copy and goes back to Board Room.
The file name shows in the menu and Settings and the file picker logs it; other log lines
say only "custom".

Picking another track while the board music plays switches it straight away. **Settings >
Sound** can preview a track: it plays once through, and the board music waits until the
preview ends, is stopped, or Settings closes.

## Settings

The toolbar's **Sound** menu and **Settings > Sound** (⌘,) have the same two switches, *Sound
Effects* and *Background Music*, and the same *Soundtrack* choice. Settings also has the
preview buttons and a *Music Volume* slider (25% by default). All of it is remembered between
launches (`UserDefaults`, `sound.*` keys). Both screens bind straight to `SoundPlayer.shared`
(not `@AppStorage`, since the player caches its values), so they always agree.

## Files

`Macpardy/Resources/Sounds/*.wav` are synthesized placeholders (generated from sine and saw
waves, so nothing to license), not recordings.

To use your own recording, replace the file with one of the same name and format (`.wav`).
No code changes are needed. The file names are the raw values of `SoundEffect` and
`Soundtrack.fileName`. To add a soundtrack, add its `.wav`, a `Soundtrack` case and its
`sound.soundtrack.*` strings.

## Code

- `Services/Sound/SoundEffect.swift` — the effects, and `SoundCue` (what each game phase triggers).
- `Services/Sound/Soundtrack.swift` — the music tracks the host can choose.
- `Services/Sound/SoundPlayer.swift` — `SoundPlayer.shared`: the switches, soundtrack, volume and preview.
- `MacpardyApp` forwards phase changes to `SoundPlayer.handle(phase:)`; `GameTimer` starts the
  warning; the score buttons play the wrong-answer sound.
- Sound uses no new entitlements.
