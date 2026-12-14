# Device validation record

## TubeFish 0.5.8

On 14 December 2026 the user reported “Works fine” after the 0.5.8-rc2 candidate
and requested stable publication. Stable 0.5.8 retains the exact tested package:
`harbour-tubefish-0.5.8-1.2612132253.aarch64.rpm`, SHA-256
`2bc2fb6f374d9fa52b387ee4445b9287808c493fbb2fa3ee953a7900b7262889`.

This confirms overall device use of the candidate. The exact OS build and
individual checklist results were not supplied; the brief confirmation is not a
completed per-case matrix or additional provider/hardware-decoder qualification.

## TubeFish 0.5.8-rc1 feedback

The user reported inverted bell states, a lone More action, collapsed/overlapping
Related rows, an unclear comments expander and a missing video cover. Version 0.5.8-rc2 addressed these specific reports; its subsequent user
confirmation is recorded above. Native layout checks alone did not qualify
cover/decoder rendering.

## TubeFish 0.5.7 regression report

On 13 December 2026 the user supplied screenshots showing clipped or split
button labels in Home, video details, Channel, Following, Appearance and Search
filters. Earlier desktop fixture results did not establish correct phone
rendering. These reports were addressed in the 0.5.8 candidates; the subsequent brief
device confirmation and its limits are recorded above.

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
