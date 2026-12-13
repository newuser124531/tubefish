# Dependency advisory review

Reviewed on 13 December 2026 for the exact TubeFish 0.5.5 aarch64 RPM. This records applicability and unresolved exposure; it is not a claim that all dependencies are free of vulnerabilities.

## What the RPM contains

The RPM contains the TubeFish executable, QML, seven Python backend modules, translations, icons, link-compatibility files and licence notices. It does not bundle yt-dlp, FFmpeg, Deno or the optional token-provider checkout. Python uses the standard library and the OS-provided PyOtherSide bridge; there is no bundled pip environment or npm runtime dependency tree.

Qt, GStreamer, the WebView engine, TLS libraries and other native libraries come from Sailfish OS. The build SDK version is not evidence that a phone has every current vendor security fix. Keep the phone updated; upstream version numbers alone cannot establish whether vendor backports cover an advisory.

## Downloaded helpers

| Component | Review | Remaining action |
| --- | --- | --- |
| yt-dlp binary and importable zipapp | Separately installed and updateable. Upstream published fixes in 2026.02.21, 2026.06.09 and 2026.07.04 for command-option, external-downloader, filename and shortcut-output issues. TubeFish does not explicitly request `--exec`, `--netrc-cmd`, shortcut-file output, aria2c or curl as the downloader in its normal argument lists. This is a source-based applicability assessment, not verification of every user-supplied configuration or installed helper. | Use a current maintained release for both the binary and zipapp; restart TubeFish after replacing the importable copy. Installed phone versions were not collected for this review. |
| FFmpeg | The optional 0.5.5 installer uses John Van Sickle's legacy ARM distribution with an executable hash pin. The distributor currently lists release 7.0.2. FFmpeg's upstream security page lists fixes in later 7.0 maintenance releases. A hash pin protects executable integrity, not security freshness. Muxing still processes untrusted media, so copy-only usage is not a sufficient basis to dismiss parser exposure. | **Unresolved:** replace and requalify this legacy helper distribution. Do not treat this release as providing an up-to-date FFmpeg. Users who already supply a maintained compatible FFmpeg should verify which executable TubeFish actually selects. |
| Deno | Optional runtime obtained separately, with a distribution checksum check. It is not in the RPM. The installed version is not known from the package. | Keep it current and assess its upstream advisories against the actual installed version. |
| bgutil token provider | Optional, separately checked-out JavaScript service. The default tag is 1.3.2. Its transitive dependencies are installed later and are absent from the RPM. No complete installed-tree audit was available. | Qualification remains open. Leave the optional provider disabled when it is unnecessary. |

Sailjail remains enabled and local media/provider listeners are intended to bind to loopback. These boundaries reduce scope but do not eliminate dependency vulnerabilities. HTTPS and checksums do not replace maintenance and advisory review.

## Primary references

- [yt-dlp security advisories](https://github.com/yt-dlp/yt-dlp/security/advisories)
- [Shortcut-output sanitisation, fixed in 2026.07.04](https://github.com/yt-dlp/yt-dlp/security/advisories/GHSA-6v4j-43gg-vj32)
- [aria2c manifest downloads, fixed in 2026.06.09](https://github.com/yt-dlp/yt-dlp/security/advisories/GHSA-vx4q-3cr2-7cg2)
- [curl cookie forwarding, fixed in 2026.06.09](https://github.com/yt-dlp/yt-dlp/security/advisories/GHSA-f7j3-774f-rfhj)
- [Filename sanitisation, fixed in 2026.06.09](https://github.com/yt-dlp/yt-dlp/security/advisories/GHSA-c6mh-fpjc-4pr3)
- [netrc command handling, fixed in 2026.02.21](https://github.com/yt-dlp/yt-dlp/security/advisories/GHSA-g3gw-q23r-pgqm)
- [FFmpeg upstream security fixes](https://ffmpeg.org/security.html)
- [Configured FFmpeg distributor](https://johnvansickle.com/ffmpeg/)
- [Deno advisories](https://github.com/denoland/deno/security/advisories)
