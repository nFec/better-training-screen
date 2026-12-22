# Better Training Screen

A Connect IQ data field for structured running workouts on Garmin watches. One screen, the numbers that matter during an interval, large enough to read at threshold pace.

![Better Training Screen on a Forerunner 965](store/screenshots/en-fr965-standard.png)

German: [README.de.md](README.de.md)

## Why this exists

I run structured workouts from TrainingPeaks on a Forerunner 965. The built-in workout screens didn't work for me:

- it was unclear whether a value was the average or the current one
- nothing could be adjusted
- the target range was hard to see
- there was no view of the previous or next step

This field shows what I want during an interval and nothing else:

- the current step: name, target, time or distance left, my average for this step
- the live value, coloured green or red, with an arrow saying faster or slower
- one line for the previous step (with my average) and one for the next

It is built for my own training. It is a deliberately bare-bones screen, not a general workout app. If it fits how you train, great.

## Status and honesty

- **Version 1.1.0, first public release.** It is my first Garmin app. I use it in my own training on a Forerunner 965. All other watches are only tested in the Connect IQ simulator.
- **Built with AI.** I wrote this together with Claude (Anthropic's AI model) in Claude Code. I set the requirements, tested on the watch and decided what goes in; the code was written by the AI. I am not an experienced Monkey C developer, so read the code with that in mind.
- **Tested against TrainingPeaks plans.** Targets from Garmin Connect, Runna, Final Surge and others should work, because they arrive as the same FIT values. I have not tried them.

## Features

- Pace, heart rate and power targets, as ranges or single values
- Ranges count exactly. Single values get a small tolerance: ±2 s/km, ±2 bpm, ±2 % power.
- **Exact target detection.** TrainingPeaks exports a single pace like 3:27 /km as a ±5 % range, which is about 3:17 to 3:38. The field recognises that pattern and goes back to the exact value. You can turn this off in the settings.
- The step average stays neutral for the first 10 seconds of a step.
- Live power as a 1, 3, 5 or 10 s average (default 5 s)
- Metric or imperial and 12 or 24 h clock, following the watch settings
- Colour schemes: Standard, High contrast, Light, Blue/Orange (for red-green colour blindness)
- Three font sizes
- English and German

What it does not do: no workout name (the Connect IQ API doesn't provide it), no lap or total-time fields, no charts, no cycling-specific layout.

## Supported watches

It runs on 54 round Garmin watches with scalable fonts, AMOLED and MIP, from 240 to 466 px:

- Forerunner 165, 170, 265, 570, 955, 965, 970, 70
- fēnix 7, 8, 9, E
- epix 2
- Enduro 3, 4
- Venu 4, vívoactive 6
- MARQ 2, 3
- D2 Mach
- Descent Mk3
- Approach S70, S72

The full list is in [manifest.xml](manifest.xml). On the smallest screens (240 px) the text is tight but fits.

## Install

**Connect IQ Store:** link follows after approval.

**Sideload:**

1. Build the field: `./build.sh` (see below).
2. Copy `bin/BTS.prg` to `GARMIN/Apps` on the watch over USB. On macOS that needs an MTP tool, for example OpenMTP.
3. On the watch, add the field to your running activity profile as a data screen with one field.

## Settings

In the Connect IQ app on the phone:

| Setting | Default |
| --- | --- |
| Colour scheme | Standard |
| Font size | Large |
| Power average | 5 s |
| FTP (only for targets given as % FTP) | not set |
| Detect exact pace targets | on |

## Development

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) (installed via the SDK Manager) and a developer key at `~/.garmin/developer_key.der`. `build.sh` is written for macOS.

```sh
./build.sh                 # sideload build for the FR965, with step log: bin/BTS.prg
./build.sh test            # unit tests in the simulator
./build.sh check           # compile and type check for every watch in the manifest
./build.sh demo fenix7     # demo state for the simulator
DEMO_LANG=de DEMO_THEME=3 DEMO_SIZE=1 ./build.sh demo fr965   # fixed variant for screenshots
./build.sh release         # store package for all watches, without log: bin/better-training-screen-<version>.iq
```

Hooks run through [prek](https://github.com/j178/prek), or plain pre-commit with the same config. `prek install` sets up a compile and type check before each commit; the unit tests run before each push.

### Code layout

| File | Contents |
| --- | --- |
| `source/Targets.mc` | Raw workout step to `StepData`: target decoding, exact target detection |
| `source/Judge.mc` | Value against target: in range, too slow, too fast |
| `source/Format.mc` | Pace, time, distance and target text |
| `source/View.mc` | Data field: per-step averages, drawing |
| `source/Settings.mc`, `source/Theme.mc` | Settings and colour schemes |
| `source/DebugLog.mc` | Raw step fields to the watch log (sideload build only) |
| `source/Demo.mc` | Fixed demo state for screenshots (demo build only) |
| `tests/` | Unit tests for decoding, judging and formatting |

### How targets arrive

Connect IQ passes workout targets as raw FIT values:

- Speed: in m/s.
- Heart rate: % of max HR (1-100), bpm + 100, or a zone number.
- Power: % FTP (up to 1000) or watts + 1000.

The step name from the plan comes in `WorkoutStepInfo.notes`, not `name`. Heart rate targets need the `UserProfile` permission to read zones and max HR.

The sideload build writes all raw step fields to `GARMIN/Apps/LOGS/BTS.TXT` when that file exists on the watch. These logs contain your training data. `.gitignore` keeps them out of the repository.

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/nFec/better-training-screen).

## License

Copyright (C) 2026 trailwerk. Licensed under the [GPL-3.0](LICENSE).
