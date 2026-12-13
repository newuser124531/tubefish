# Contributing

Changes must preserve the `harbour-tubefish` package name, `org.tubefish.TubeFish` application identity and existing user data. The runtime target is Sailfish OS 5.2 with Qt 5.6.

## Code changes

Read the [architecture](docs/ARCHITECTURE.md) before changing a component. Keep provider access in the backend, shared interface rules in reusable QML components or `qml/logic.js`, and platform-specific operations in the native layer. Explain non-obvious constraints and ownership in comments; avoid narrating individual statements or retaining experimental instructions in runtime code.

1. Start from the reviewed main branch and the current architecture.
2. Make a focused change in the component that owns the behaviour.
3. Add relevant regression coverage and check failure handling and data preservation.
4. Validate native changes against the supported SDK and applicable device checks.
5. Update user-facing documentation, release notes or implementation status where behaviour changes. Use clear, descriptive commit messages and preserve existing copyright and licence notices.

Use synthetic fixtures and sanitised diagnostics; never commit account data, private URLs, credentials or local build output.

For documentation images, follow the [screenshot preparation guide](docs/SCREENSHOTS.md#preparing-screenshots-for-publication). Publish inspected, flattened exports with personal values covered and metadata removed. Keep original captures out of Git and contribution archives. Screenshots illustrate the interface; record behavioural validation separately.

Run `sh test.sh` and `git diff --check`. The ARM64 workflow also checks rendered shared controls, native compilation and package contents. Behaviour changes need relevant regression coverage and the applicable [device acceptance checks](docs/DEVICE-TESTS.md). Do not lower coverage or remove useful regressions to make a build pass.

All regression harnesses and fixtures live in `tests/` and are excluded from the RPM. Temporary experiments and phone probes must not be embedded in runtime modules. Keep maintained developer utilities in `tools/` only when the build or documentation explains their purpose.

## Platform and privacy

Keep Sailjail enabled and request the narrowest permissions needed. Do not access another application's private profile or fall back to plaintext credential persistence. Bind media services to loopback. Provider calls must be explicit and bounded; a failed operation must preserve existing local data and provide useful feedback.

Changes to dependencies, helper downloads, sessions, external links or permissions require focused review. See [privacy](docs/PRIVACY.md), [security](SECURITY.md) and [build and release](docs/BUILD.md).

## Translations and icons

Translations are in `translations/`. Add supported language files to `TRANSLATIONS` in `harbour-tubefish.pro`; preserve `%1`, `%2` and `%n` placeholders. Unfinished entries fall back to English. Qt Linguist can edit the files; the SDK refreshes the translation catalogue during a build.

`tools/generate-ui-icons.py` regenerates the monochrome UI assets using CairoSVG on a development host. CairoSVG is not a runtime dependency. Review generated assets before committing them.
