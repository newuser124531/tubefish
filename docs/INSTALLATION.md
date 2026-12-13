# Installation and upgrades

## Requirements

- ARM64 Sailfish OS device. The current packaging target is Sailfish OS 5.2 with Qt 5.6 and the native Sailfish multimedia and WebView components.
- Network access for online content, playback-helper provisioning and updates.
- Sufficient storage for media, helper tools and the local library.
- Harpoon and authorised access to the TubeFish release repository.

## Install or update

1. Configure Harpoon to use `newuser124531/tubefish` and grant it the required repository access.
2. Refresh the repository and select the desired `harbour-tubefish` aarch64 RPM.
3. Install the package, then launch TubeFish from the application grid.
4. Review the requested permissions and allow the application to prepare its playback helpers. Use Settings → About and tools to inspect their status if playback fails.

Upgrades use the same RPM name and Sailjail application identity. Do not uninstall or clear application data as a routine upgrade step. Releases are tagged to the corresponding build commit; release RPMs are checksum-verified before publication. A newer source commit on `main` need not have a corresponding RPM yet.

## First use

Search YouTube or select another source. Public viewing does not require an account. For PeerTube discovery, leave the instance setting empty to use the global SepiaSearch index, or enter a specific public HTTPS instance. Accounts, appearance, playback and download preferences are under Settings.

## Android links and native browser defaults

The 0.5.4 native-default setup does **not** fix the confirmed Android handoff. A device trace shows Android calling `org.sailfishos.browser.ui.openUrl` at `/ui` directly, which bypasses native HTTP/HTTPS default selection. Android Signal therefore opens Jolla Browser even while `xdg-mime` reports the TubeFish router as the default. An `enabled: true` setup result describes those native defaults only.

Restore the previous browser defaults as the normal phone user:

```sh
python3 /usr/share/harbour-tubefish/tools/android-links.py disable
```

Restoring preserves any browser chosen subsequently. Native per-domain TubeFish registration remains available independently. Use a copied YouTube link in TubeFish as the current Android fallback. A separate Android receiver or an AppSupport/browser integration change is required to intercept the direct handoff; no such integration is included in TubeFish. Links navigated inside an Android browser also need that browser to offer external-app handling.

The optional native-only chooser remains available through `enable`; `status` reads its configuration. It requires Jolla Browser as the existing HTTP and HTTPS default, sends supported media domains to TubeFish confirmation, and sends other web links directly to Jolla Browser. Installation does not change defaults. Restore routing before uninstalling TubeFish.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Video or download fails | Check connectivity, helper status, storage and the selected quality. Some provider streams are not compatible. |
| Saved session cannot be opened | Open the provider account page, use Unlock saved session if offered, or reconnect if the session has expired. |
| Session not saved | Retry Remember securely and note the numeric error. The device's encrypted storage service may reject or require authentication for the operation. |
| No link-opening prompt | Confirm the installed package version and the system's URL-handler configuration. Android apps may retain links in their own browser. Use Search or paste a link as a fallback. |
| Unexpected layout or blank screen | Record the version, OS, ambience, orientation and exact screen or startup error. Do not disable Sailjail. |

Do not share cookies, passwords, tokens, private video URLs or unredacted logs when reporting a problem. See [device acceptance](DEVICE-TESTS.md) and [security](../SECURITY.md) for maintainer diagnostics.
