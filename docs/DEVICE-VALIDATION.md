# Device validation record

This record separates reported device use from automated checks. Unless stated
otherwise, confirmations did not include the exact OS build or individual
checklist results. They establish overall use rather than complete provider,
decoder or remembered-session coverage.

## TubeFish 0.5.8

On 14 December 2026 the user reported “Works fine” after the 0.5.8-rc2 candidate
and requested stable publication. Stable 0.5.8 retains the exact tested package:
`harbour-tubefish-0.5.8-1.2612132253.aarch64.rpm`, SHA-256
`2bc2fb6f374d9fa52b387ee4445b9287808c493fbb2fa3ee953a7900b7262889`.

## TubeFish 0.5.8-rc1 feedback

The user reported inverted bell states, a lone More action, collapsed/overlapping
Related rows, an unclear comments expander and a missing video cover. Version
0.5.8-rc2 addressed these reports; the subsequent confirmation is recorded above.

## TubeFish 0.5.7 regression report

On 13 December 2026 the user supplied screenshots showing clipped or split
button labels in Home, video details, Channel, Following, Appearance and Search
filters. The 0.5.8 candidates addressed these reports; the subsequent device
confirmation is recorded above.

## TubeFish 0.5.6 candidate

On 13 December 2026 the user reported “Works great” after installing the
0.5.6-0.1.test1 aarch64 candidate. This confirms device use of the revised
playback, theme and icon build. Version 0.5.6-1 promoted those runtime changes with
licensing/provenance corrections; it retains the same verified native executable.

## TubeFish 0.5.5

The user confirmed testing version 0.5.5 on 13 December 2026. The phone was identified as a Jolla Phone (2026).

Earlier feedback for the 0.5.4 interface confirmed cutout handling, appearance controls and native media-link prompts. Android Signal's direct Jolla Browser handoff was confirmed to bypass the native-default router and remains unsupported in TubeFish.

## Automated validation

The reviewed 0.5.5 build passed the complete offline suite and coverage gate, 12 Qt Quick rendering checks, 16 native URL-validation cases, ARM64 Sailfish SDK compilation and installed-file verification. Later build results are recorded in [release validation](RELEASE-REVIEW.md).

Outstanding remembered-session, provider and device checks are described in
[supported features and limitations](STATUS.md) and the [device checklist](DEVICE-TESTS.md).
