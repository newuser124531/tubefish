Modified for TubeFish on 2026-12-13 from FinTube 1.5.3.

# Testing

The maintained checks cover offline behaviour, rendered shared components, the native build and package contents. Device acceptance is a separate requirement.

## Offline suite

```sh
sh test.sh
```

Python 3 and Node.js are required. The runner executes all `tests/test_*.py` modules, function coverage and the JavaScript suites for logic, UI state, icons and playback ownership. It returns a nonzero status on any failure. Fixtures and mocked requests avoid live credentials and provider access.

| Command | Purpose |
| --- | --- |
| `python3 tests/test_engine.py` | Extraction, media proxy, library, helper and session regressions |
| `python3 tests/test_parsers.py` | InnerTube parsers against sanitised recordings |
| `node tests/qml_logic_test.js` | Shared routing, geometry, queue and formatting decisions |
| `node tests/ui_state_test.js` | Asynchronous search, pagination, refresh and retry behaviour |
| `python3 tests/coverage_report.py --check` | Reject newly untested backend functions |
| `git diff --check` | Patch formatting |

The remaining Python suites cover providers, native UI contracts, preferences, bulk operations, accounts and browser-default restoration. Test names describe behaviour rather than the release in which a regression first appeared. All tests and fixtures remain source-only.

## Rendering and native checks

`bash tests/run-qml-runtime.sh` runs Qt Quick tests using Mesa software OpenGL under Xvfb. It needs Qt 5 declarative tools, the QtQuick 2 and QtTest modules, Xvfb, xauth and Mesa. The minimal theme fixture exercises artwork, decode limits, larger text/icons, density and simulated cutout geometry. It does not reproduce full Silica or the phone's GPU.

The [ARM64 workflow](docs/BUILD.md) compiles against the Sailfish SDK, runs native URL-validation cases, checks that invalid routing input does not initialize a GUI, and verifies the RPM's installed runtime files. It rejects packaged tests and probes.

An optional host parser check is `lupdate qml -no-obsolete -ts /path/to/temporary-ui.ts`. It catches syntax errors but cannot replace target component instantiation.

## Live providers and device acceptance

`python3 tests/live_ytdlp.py` is an opt-in live extraction check; `--pot` includes the optional token-provider path. `python3 tests/test_parsers.py --live` checks current parser responses; `--record` refreshes sanitised fixtures. These commands contact third-party services and may download helpers. Provider challenges and rate limits can prevent a conclusive result.

Use the [device checklist](docs/DEVICE-TESTS.md) for installation, upgrades, launch, orientation, media playback, downloads, native links, accounts and sandbox boundaries. Include the package, commit, device OS, steps and unresolved failures in test reports. Host checks complement testing on the phone. See [compatibility and known limitations](docs/STATUS.md) for supported platforms and feature constraints.
