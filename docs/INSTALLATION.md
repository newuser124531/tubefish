# Installation and upgrades

## Requirements

- ARM64 Sailfish OS device. The current packaging target is Sailfish OS 5.2 with Qt 5.6 and the native Sailfish multimedia and WebView components.
- Network access for online content, playback-helper provisioning and updates.
- Sufficient storage for media, helper tools and the local library.

## Install or update

### Through Harpoon

1. Add the public repository `newuser124531/tubefish` to Harpoon.
2. Refresh the repository and select the latest stable `harbour-tubefish` aarch64 RPM.
3. Install the package, then launch TubeFish from the application grid.
4. Review the requested permissions and allow the application to prepare its playback helpers. Use Settings → About and tools to inspect their status if playback fails.

### From an RPM

Download the aarch64 RPM from the [latest stable release](https://github.com/newuser124531/tubefish/releases/latest) into the phone's Downloads folder. Open it with the system package installer, or install it from a terminal using `devel-su rpm -Uvh <rpm-path>`. The release includes `SHA256SUMS` for verifying the download.

### Upgrades

Close TubeFish before updating. Install over the existing package to preserve the library, settings and helper installations; uninstalling or clearing application data is unnecessary. Upgrades retain the `harbour-tubefish` package name and Sailjail identity.

Version 0.5.8 uses the same RPM as 0.5.8-rc2, so users of that candidate already have the stable package. Source changes on `main` may precede the next packaged release.

## First use

Search YouTube or select another source. Public viewing does not require an account. For PeerTube discovery, leave the instance setting empty to use the global SepiaSearch index, or enter a specific public HTTPS instance. Accounts, appearance, playback and download preferences are under Settings.

## Android links and native browser defaults

Native applications can offer TubeFish for supported media links. Android AppSupport may open Jolla Browser directly, bypassing native default handlers. For links received in Android apps, copy the address and paste it into TubeFish's Search field.

The optional native-default router introduced in 0.5.4 cannot intercept that Android handoff. If you previously enabled it and want to restore your browser defaults, run this as the normal phone user:

```sh
python3 /usr/share/harbour-tubefish/tools/android-links.py disable
```

Restoring preserves any browser chosen subsequently. TubeFish's native per-domain registration remains available independently. Links inside an Android browser also depend on that browser offering external-app handling.

The router's `enable` and `status` commands remain available. It requires Jolla Browser as the existing HTTP and HTTPS default, sends supported media domains to TubeFish confirmation, and sends other web links directly to Jolla Browser. Installing TubeFish does not change those defaults. Restore routing before uninstalling if you enabled it.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Video or download fails | Check connectivity, helper status, storage and the selected quality. Some provider streams are not compatible. |
| Saved session cannot be opened | Open the provider account page, use Unlock saved session if offered, or reconnect if the session has expired. |
| Session not saved | Retry Remember securely and note the numeric error. The device's encrypted storage service may reject or require authentication for the operation. |
| No link-opening prompt | Confirm the installed package version and the system's URL-handler configuration. Android apps may retain links in their own browser. Use Search or paste a link as a fallback. |
| Unexpected layout or blank screen | Record the version, OS, ambience, orientation and exact screen or startup error. Do not disable Sailjail. |

Do not share cookies, passwords, tokens, private video URLs or unredacted logs when reporting a problem. See [device acceptance](DEVICE-TESTS.md) and [security](../SECURITY.md) for maintainer diagnostics.
