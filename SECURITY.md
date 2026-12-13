# Security policy

## Reporting

Report suspected vulnerabilities privately to the repository maintainer. Use a private security advisory if the repository offers that facility; otherwise use an agreed private contact channel. Do not disclose an exploitable issue or live credentials in a public issue. Include the TubeFish version, device architecture, Sailfish OS version, affected component, a minimal reproducible scenario and expected versus actual behaviour. Redact account cookies, tokens, passwords, signed URLs and personal media identifiers.

## Scope

Priority areas include sandbox escape, unintended cross-application access, credential disclosure or restoration after sign-out, unsafe URL and provider inputs, local service exposure, unsafe helper provisioning, and unauthorised destructive library operations. Third-party provider and platform vulnerabilities should also be reported to their respective maintainers through appropriate channels.

TubeFish targets Sailfish OS 5.2 ARM64. It has not completed a comprehensive security review; no support lifetime or response-time guarantee is implied. Do not install untrusted RPMs or disable sandboxing to resolve a functional problem.

The [privacy documentation](docs/PRIVACY.md) explains storage and network behaviour. [Device acceptance](docs/DEVICE-TESTS.md) and [testing](TESTING.md) define validation requirements.
