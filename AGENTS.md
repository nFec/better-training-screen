# Agent notes

Connect IQ data field (Monkey C) for structured running workouts. Read README.md first.

## Commands

- `./build.sh`: sideload build for the FR965 (`bin/BTS.prg`)
- `./build.sh test`: unit tests in the simulator. It must end with `PASSED`.
- `./build.sh check`: compile and type check for all 54 devices. Run it after changing the code or the manifest.
- `./build.sh release`: store package (`bin/better-training-screen-<version>.iq`)
- `./build.sh demo <device>` with `DEMO_THEME`, `DEMO_SIZE`, `DEMO_LANG`: screenshots

The SDK path comes from `~/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg`. The simulator binaries are `connectiq` and `monkeydo` in the SDK's `bin/`.

## Rules

- **Keep logic out of the view.** Decoding, judging and formatting belong in the `Targets`, `Judge` and `Fmt` modules, without device access. Put new logic there and cover it in `tests/`.
- **Rename the key when a default changes.** Setting keys carry a version suffix (`themeV3`). The watch keeps stored values of an existing key across updates, so a changed default needs a new key, in `properties.xml`, `settings.xml` and `Settings.mc`.
- **Every string goes into both languages.** User-visible text lives in `resources/strings/strings.xml` (English) and `resources-deu/strings/strings.xml` (German); keep both complete.
- **Check layout changes on the smallest screen.** Coordinates are for a 454 px screen, scaled by `X()`. After a layout change, look at the demo on `fenix7s` (240 px) and `fenix9pro51mm` (466 px), at font size "Sehr groß".
- **Annotations select the build variant.** `(:log)`/`(:nolog)` and `(:demo)`/`(:nodemo)` pick the variant; each jungle excludes one side. The store build must not contain `:log` or `:demo` code.
- **`compute()` runs once per second.** Sample counts are seconds.
- **Watch logs are private.** Logs copied from a watch (`*.TXT`, `CIQ_LOG.*`) contain personal training data. Never commit them.
- **Only verified API facts.** Do not guess Connect IQ API behaviour. Check the SDK docs, or confirm it in a watch log first.
