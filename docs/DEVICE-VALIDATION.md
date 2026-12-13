# Device validation record

## TubeFish 0.5.8-rc1 feedback

The user reported inverted bell states, a lone More action, collapsed/overlapping
Related rows, an unclear comments expander and a missing video cover. The next
candidate addresses these specific reports. No successful cover/decoder test on
this phone is inferred from native layout checks.

## TubeFish 0.5.7 regression report

On 13 December 2026 the user supplied screenshots showing clipped or split
button labels in Home, video details, Channel, Following, Appearance and Search
filters. Earlier desktop fixture results did not establish correct phone
rendering. Version 0.5.8 addresses these reports and requires fresh phone checks;
no successful 0.5.8 device result is claimed.

## TubeFish 0.5.6 candidate

On 13 December 2026 the user reported “Works great” after installing the
0.5.6-0.1.test1 aarch64 candidate. This confirms device use of the revised
playback, theme and icon build. The exact OS build and individual checklist
results were not supplied. Version 0.5.6-1 promotes those runtime changes with
licensing/provenance corrections; it retains the same verified native executable.

## TubeFish 0.5.5

The user confirmed testing version 0.5.5 on 13 December 2026. The phone was previously identified as a Jolla Phone (2026). The confirmation did not specify the exact Sailfish OS build or enumerate individual test cases; it is not a completed feature-by-feature qualification matrix.

Earlier feedback for the 0.5.4 interface confirmed cutout handling, appearance controls and native media-link prompts. Android Signal's direct Jolla Browser handoff was confirmed to bypass the native-default router and remains unsupported in TubeFish.

## Automated validation

The reviewed 0.5.5 build passed the complete offline suite and coverage gate, 12 Qt Quick rendering checks, 16 native URL-validation cases, ARM64 Sailfish SDK compilation and installed-file verification. These checks do not substitute for all phone, provider or secure-session acceptance tests.

Remembered-session save/restore, the complete provider matrix and full device acceptance remain limited as described in STATUS.md. No additional successful device test is inferred from the user's brief confirmation.
