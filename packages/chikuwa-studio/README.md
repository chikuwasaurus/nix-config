# Chikuwa Studio

Record your desktop with a voice-responsive avatar in OBS Studio.
Use the browser remote to change expressions, trigger actions, and adjust
lip sync while recording.

## Quick start

Close OBS Studio, then run the following command in a Wayland session.

```sh
chikuwa-studio
```

1. Select the screen or window to capture when prompted.
2. Check the avatar in the lower-right corner of the OBS preview.
   Speak into the microphone and play some audio on your desktop. Check
   that both meters move in the OBS audio mixer.
3. If you capture the entire desktop, move OBS and the remote to another
   workspace to keep them out of the recording.
4. Click **Start Recording** in OBS. Keep the terminal open until you close OBS.

The remote opens in your default browser. You can reopen it at
[http://127.0.0.1:43172/](http://127.0.0.1:43172/). The connection indicator
shows whether the overlay is connected. Check OBS for recording status.

## Controls

Press `?` in the remote to view every key binding. Press `Esc` to close the
list. Shortcuts work while the remote or the OBS **Interact** window has focus.

| Key | Action |
| --- | --- |
| `T`, then `L` | Show the fox expression and sip coffee |
| `←` | Stop the action and keep the expression |
| `Space` | Reset the expression and action |
| `M` | Toggle microphone-driven lip sync unless launched with `--no-lip-sync` |
| `D` | Toggle the lip sync demo |
| `Shift` + `1` through `8` | Trigger a development event |

Press an expression key again to return to the default face.
Press a looping action key again to stop it. When the sensitivity slider has
focus, the arrow keys adjust its value.

### Expressions

The remote has 21 expressions. Each one works with lip sync and can be
combined with an action. For example, press `Shift` + `G`, then `K` to put on
round glasses and start typing.

| Key | Expression |
| --- | --- |
| `4` | Watery eyes with tears pooling along the lower lids |
| `0` | Panic with wide eyes and streams of sweat |
| `Shift` + `F` | Flickering flames in both eyes |
| `Shift` + `A` | A serene smile and a floating halo |
| `S` | A smile with the usual eyes |
| `Shift` + `S` | A wide, open-mouthed smile with closed eyes |
| `Shift` + `G` | Round glasses and two front teeth |
| `Shift` + `L` | Pulsing heart eyes and floating hearts |
| `Shift` + `T` | Look up in thought with one hand under the chin |

Actions take priority over the thinking pose. Press `←` to stop the action
and bring the hand back under the chin.

### Actions

The remote has 22 actions. These shortcuts work with any expression.

| Key | Action | Duration |
| --- | --- | --- |
| `Shift` + `M` | Melt into a puddle and spring back | 3.2 seconds |
| `Shift` + `P` | Cover both eyes and peek out | Loops |
| `Shift` + `B` | Pop like a firecracker with a puff of smoke | 2.5 seconds |
| `Shift` + `I` | Light up a bulb above Chikuwa | 2.4 seconds |
| `Shift` + `D` | Do a double take | 2.1 seconds |
| `Shift` + `K` | Hold up a cue card | Until dismissed |

To show a custom message, open **アクション** (Actions), type up to 12
characters in **カンペ** (Cue card), and press **表示** (Show) or `Enter`.
Use a short message for readability. Shortcuts pause while you type.
Press `Esc` to cancel an edit. The last message stays available until
the launcher exits. Press `Shift` + `K` to show or hide it.

## Recording settings

The launcher creates a separate OBS profile and scene collection for each
resolution on first use. Later launches reuse your settings.

| Command | OBS profile | Initial output |
| --- | --- | --- |
| `chikuwa-studio` | `Chikuwa-4K` | 3840 × 2160 at 30 fps |
| `chikuwa-studio --1440p` | `Chikuwa-1440p` | 2560 × 1440 at 30 fps |

### Audio tracks

By default, OBS saves a single MKV file in `~/Videos/Chikuwa` with three
stereo audio tracks.

| Track | Audio | Use |
| --- | --- | --- |
| 1 | Desktop and microphone | Normal playback |
| 2 | Desktop only | Adjust computer audio in an editor |
| 3 | Microphone only | Adjust voice levels in an editor |

When editing, mute track 1 and use tracks 2 and 3 together to avoid
doubling the sound. The OBS mixer still controls recording levels and
mute settings for each source.

### Lip sync

Lip sync is on by default. When the remote or overlay connects, Chikuwa
Studio measures the default microphone's level locally and sends only the
mouth opening value. This also applies to `--preview`. Use `--no-lip-sync`
to disable microphone access by the launcher. Existing commands with
`--lip-sync` still work.

OBS handles audio recording independently. Muting the microphone in OBS
does not stop lip sync. Turning off lip sync does not mute the recording.

Sensitivity defaults to **2.0×**. Adjust the slider from 0.1× to 10× without
changing the recording volume. The reset button beside the slider restores
the launch value. To start with a different value, run the following command.

```sh
chikuwa-studio --lip-gain 3.5
```

## Other commands

| Command | Behavior |
| --- | --- |
| `chikuwa-studio --no-lip-sync` | Launch OBS and the remote with lip sync disabled |
| `chikuwa-studio --check` | Check the Flatpak installation, Wayland, and audio devices |
| `chikuwa-studio --preview` | Start only the local server. Open the remote manually and press `Ctrl+C` to stop |
| `chikuwa-studio --no-open` | Start OBS with lip sync and leave the browser closed |

If the avatar is missing, check that the **Chikuwa** browser source is
visible in OBS and uses `http://127.0.0.1:43172/?bridge&overlay`.

## Nix integration

The package targets Linux with Wayland and PipeWire. The Nix wrapper supplies
Node.js, the Flatpak CLI, PipeWire tools, WirePlumber, and xdg-utils.
The OBS Studio Flatpak (`com.obsproject.Studio`) is managed separately in
`modules/nixos/flatpak.nix`.

To include the launcher in Home Manager, add the following entry to the
`home.packages` list in `home/linux/desktop.nix`.

```nix
(callPackage ../../packages/chikuwa-studio { })
```

For a quick test from the package directory before rebuilding, run
`node ./chikuwa-studio.mjs --preview` and open the remote in your browser.
The launcher includes the avatar and remote. You can skip `npm install`.
