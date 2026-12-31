# Cityscapes for Ghostty

![Searchlights sweep across Chicago as a comet passes over the moving water of Lake Michigan](docs/images/lakefront.gif)

Watch the lights come on along Lake Michigan. The Ferris wheel turns, searchlights sweep past the towers, and the last lines of your terminal ripple in the water.

**[Download the macOS kit](https://github.com/vmatonis/cityscapes-ghostty/releases/download/v1.0.0/cityscapes-ghostty-v1.0.0.zip)** · **[Download the standalone shader](https://github.com/vmatonis/cityscapes-ghostty/releases/download/v1.0.0/cityscapes.glsl)** · [SHA256SUMS](https://github.com/vmatonis/cityscapes-ghostty/releases/download/v1.0.0/SHA256SUMS) · [Changelog](CHANGELOG.md)

| Choose a version | Scenery and random events | Live sky, clock and battery | Manual events and automatic Eco |
| --- | :---: | :---: | :---: |
| [macOS kit](#macos-kit) · Ghostty and zsh | Yes | Yes | Yes |
| [Standalone shader](#standalone-shader) · one GLSL file | Yes | — | — |

### A firework for failed commands

![A failed command launches a red firework that opens into a circled X above Chicago](docs/images/failure.gif)

In the **macOS kit**, a command that returns a nonzero exit status launches a red circled X when the next prompt appears. Try `false`, then `echo $?`. The exit status stays intact. Successful commands and blank prompts stay quiet.

The hook follows the final status of each interactive zsh command line, including your shell's pipeline rules. It works in Eco and leaves manual events alone. A second failure restarts the burst. To disable it, set `failure_firework = false` under `[fireworks]` and run `cityscapes apply`. The standalone shader has no access to shell exit codes.

## Gallery

| Noon | Sunset | Midnight |
| :---: | :---: | :---: |
| ![Chicago under the winter sun](docs/images/day.png) | ![The sun dipping behind the skyline](docs/images/sunset.png) | ![Moonlight on the lake](docs/images/midnight.png) |

| Aurora | Searchlights |
| :---: | :---: |
| ![Curtains of light reach a passing comet](docs/images/aurora.png) | ![Beams sweep from the waterfront into space](docs/images/beams.png) |

**At the waterline** · Place some text just above the lake. This view turns the reflection up to 100% so you can see the ripples. The default is 30%.

![A sample command and its output reflected below the Chicago skyline](docs/images/mirror.png)

| Random pairing · rain and a ringed planet | Random pairing · drones and a spacecraft |
| :---: | :---: |
| ![Rain falls below a ringed planet](docs/images/storm.png) | ![A formation of drones lights up the city](docs/images/drones.png) |

| Charging · noon | On battery · late evening |
| :---: | :---: |
| ![Battery, charging watts, runtime, clock, and solar and lunar times](docs/images/almanac.png) | ![Battery and remaining runtime with the night clock and almanac](docs/images/battery.png) |

The gold row shows **civil dawn** and **sunset**. The blue row shows **moonrise** and **moonset**. Arrows indicate rise and set. A dash means there is no crossing on that local date. The sky helper estimates the positions and times locally. Battery details depend on the Mac and its current power readings.

| Aurora preset | Ember preset |
| :---: | :---: |
| ![Teal and violet lanterns](docs/images/theme-aurora.png) | ![Warm amber windows and lanterns](docs/images/theme-ember.png) |
| **Moonlight preset** | **Classic skyline** |
| ![Moonlight preset in cool blues](docs/images/theme-moonlight.png) | ![Fireworks over the low-rise classic skyline](docs/images/theme-classic.png) |

All previews were rendered from the release shader with sample terminal text and simulated battery readings. The clock details are enlarged crops. The full kit defaults to Chicago, 150% water height, 30% text reflection, and 92% sky reach.

## macOS kit

Tested on macOS with Ghostty 1.4.0, zsh, Apple's Python 3, and Perl. Install the Xcode Command Line Tools with `xcode-select --install` if `/usr/bin/python3 --version` prompts for them. Ghostty should be in Applications or on your PATH.

Download the [kit ZIP](https://github.com/vmatonis/cityscapes-ghostty/releases/download/v1.0.0/cityscapes-ghostty-v1.0.0.zip) and extract it. From the extracted folder, preview the changes, then install.

```sh
./install.sh --dry-run
./install.sh
```

Quit and reopen Ghostty. In a new local zsh tab, try these commands.

```sh
cityscapes check
cityscapes event
cityscapes event space
cityscapes event searchlights
```

The installer keeps the kit in `~/.config/cityscapes/`. It adds marked blocks to your Ghostty config and zsh startup file, preserving other settings. It looks for `config.ghostty` or `config` in the macOS Ghostty application support directory, then in your XDG Ghostty directory. On a fresh install it creates `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`. It uses `$ZDOTDIR/.zshrc` when set, otherwise `~/.zshrc`. While enabled, Cityscapes replaces the active shader list and sets the palette and window appearance.

**Upgrade** by running the new kit's installer again. It keeps your INI and refreshes the program and shader. Before making changes it saves private, dated backups in `~/.local/state/cityscapes/backups/`, including the previous Ghostty and zsh files when present. These backups can contain private shell settings. Keep them local.

**Remove** with `cityscapes uninstall` or run `./install.sh --uninstall` from the extracted folder. This removes the managed blocks and kit files, keeps unrelated edits and backups, and saves your current INI in the removal backup. Restart Ghostty to finish.

### Tune the scene

```sh
cityscapes edit
cityscapes check
cityscapes apply
```

`edit` opens `~/.config/cityscapes/cityscapes.ini` in `$VISUAL`, `$EDITOR`, or nano, then checks and applies it. If you edit the file separately, `check` validates without installing changes and `apply` rebuilds the theme and shader. Reload Ghostty with **Cmd+Shift+,**. Restart after changing window opacity or blur. The [commented settings](kit/cityscapes.ini) list the controls and ranges.

| INI section | Settings to try |
| --- | --- |
| `[theme]` | Set `active` to `cityscapes`, `aurora`, `ember`, or `moonlight`. Copy a `[theme.name]` section to make your own color overrides. |
| `[city]` | Choose `skyline = chicago` or `classic`. Set `sky_reach` from 50% to 100% to limit the height of aurora and searchlights. |
| `[water]` | Choose `style = realistic` or `pixel`. Set `height` from 50% to 200%, `text_reflection` from 0% to 100%, or `speed` from 0 to 4. |
| `[text]` | Adjust `shadow`, `glow`, and `minimum_contrast` to keep output legible. |
| `[display]` | Toggle `show_clock`, `show_battery`, `show_battery_details`, and `show_almanac` independently. |

### Play an event

Use `cityscapes event` for a surprise, `cityscapes event earth` for the city, or `cityscapes event space` for the sky. Add any individual name instead, such as `cityscapes event comet`. One manual cue plays at a time in the current tab, even in Eco.

| Layer | Event names | Automatic schedule |
| --- | --- | --- |
| City | `aurora`, `lanterns`, `searchlights`, `airship`, `storm`, `drones` | One scene every 60 seconds. Set `[city]` → `effect_seconds` from 5 to 300. |
| Fireworks | `fireworks` | Choose explicitly under `[city]`. Adjust launches under `[fireworks]`. |
| Space | `satellite`, `dogfight`, `meteors`, `comet`, `planet`, `ufo` | One pass in each half of a 60-second cycle. Set `[space]` → `cycle_seconds` from 10 to 3600. |

Both layers default to `effect = random` and shuffle their six events independently. Set `effect` in either section to a name from that layer to repeat it, or `off` for quiet. Turning off an individual space switch skips its scheduled slot. You can still call that event by name.

### Set your sky

Change the three location fields together in the existing `[time]` section. Use an IANA time zone, signed decimal degrees, and negative longitudes west of Greenwich. The location changes the sky and clock. The skyline stays as selected in `[city]`.

```ini
[time]
timezone = America/Chicago
latitude = 41.8781
longitude = -87.6298
force_time = auto
force_date = auto
```

For a two-minute day, use `force_time = 00:00 24:00` and `preview_seconds = 120`. A single time such as `18:30` freezes the scene's solar time. Set `force_date = 2026-12-24` to hold the season and lunar date. Use `clock_source = real` to keep the clock on current time during a preview.

### Power and privacy

| `[performance]` mode | Behavior |
| --- | --- |
| `auto` | Switches between Balanced on AC and Eco on battery. A change reloads Ghostty across tabs. |
| `balanced` | Animated scene, four shadow samples, power readings every 30 seconds. |
| `quality` | Softer twelve-sample shadows and power readings every 15 seconds. |
| `eco` | Stops continuous redraws and automatic events. Clock updates and manual cues still work. Power readings every 60 seconds. |

The zsh hook starts a sleeping Perl helper in each local interactive Ghostty terminal. It reads the system clock and Mac power information and sends small changes to extended palette entries via OSC 4. It leaves ANSI colors 0–15 alone. The helper uses no network, reads no terminal input, and exits when its shell closes. Apps that reset the extended palette may interrupt the display.

## Standalone shader

![Standalone Cityscapes animates the lake, aurora, and a ringed planet without the sky helper](docs/images/standalone.gif)

Save [cityscapes.glsl](https://github.com/vmatonis/cityscapes-ghostty/releases/download/v1.0.0/cityscapes.glsl) next to your Ghostty config. Add these lines to that config and reload Ghostty. Use one installation method at a time.

```ini
custom-shader = cityscapes.glsl
custom-shader-animation = true
```

This version renders a night scene with animated water, text reflections, and shuffled city and space events. Its sequence starts from a fixed seed. It has no shell hook, live celestial data, clock, battery display, power switching, or manual commands. Edit the constants at the top of the GLSL file to customize it. Remove the two lines and the file to uninstall.

## Troubleshooting

- **No motion** — Focus the Ghostty window. On battery, run `cityscapes event searchlights` or select `balanced`. For standalone, check that shader animation is enabled.
- **No clock or command** — Open a new local zsh tab outside SSH, tmux, and screen. Check that your startup file reaches the Cityscapes block. You can also run `~/.config/cityscapes/cityscapes check` directly.
- **No reflection** — Move a bright line of text just above the lake. Try `text_reflection = 100%` for a stronger mirror.
- **Config error** — Run `cityscapes check` and `ghostty +validate-config`. Check for conflicting shader entries, unsupported settings, or an edited installation block. Compare your files with the dated backup before restoring anything.
- **Verify a download** — Put the ZIP, shader, and `SHA256SUMS` together and run `shasum -a 256 -c SHA256SUMS` before extracting. If you downloaded just one file, compare its `shasum -a 256` output with the corresponding line.

[MIT license](LICENSE) · [Release v1.0.0](https://github.com/vmatonis/cityscapes-ghostty/releases/tag/v1.0.0)
