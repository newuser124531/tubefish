# Modified for TubeFish on 2026-12-13; derived from FinTube 1.5.3: rpm/harbour-fintube.spec.
Name:       harbour-tubefish
Summary:    An account-free video client for Sailfish OS
Version:    0.5.16
Release:    1
License:    GPLv3 and LGPLv2+ and CC-BY-3.0
URL:        https://github.com/newuser124531/tubefish
Source0:    %{name}-%{version}.tar.bz2

Requires:   sailfish-components-webview-qt5
Requires:   sailfish-components-webview-qt5-popups
Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   pyotherside-qml-plugin-python3-qt5
Requires:   qt5-qtdeclarative-import-multimedia
Requires:	git
Requires(post): desktop-file-utils
Requires(postun): desktop-file-utils
# Playback tools are provisioned in app-private storage at launch; see README.

BuildRequires:  pkgconfig(sailfishsecrets)
BuildRequires:  pkgconfig(sailfishwebengine)
BuildRequires:  pkgconfig(qt5embedwidget)
BuildRequires:  pkgconfig(sailfishapp) >= 1.0.2
BuildRequires:  pkgconfig(Qt5Core)
BuildRequires:  pkgconfig(Qt5DBus)
BuildRequires:  pkgconfig(Qt5Qml)
BuildRequires:  pkgconfig(Qt5Quick)
BuildRequires:  pkgconfig(Qt5OpenGL)
BuildRequires:  pkgconfig(gstreamer-1.0)
BuildRequires:  pkgconfig(gstreamer-app-1.0)
BuildRequires:  pkgconfig(gstreamer-video-1.0)
# Hardware-decode path (droideglsink -> EGLImage -> external-OES texture); only used at
# runtime when YOUFISH_HWDEC=1, but always compiled/linked in. GLESv2 comes via Qt5OpenGL.
BuildRequires:  pkgconfig(egl)
BuildRequires:  pkgconfig(nemo-gstreamer-interfaces-1.0)
BuildRequires:  desktop-file-utils
# lupdate/lrelease for the translations (CONFIG += sailfishapp_i18n).
BuildRequires:  qt5-qttools-linguist

%description
TubeFish is a native Sailfish OS video client with YouTube and experimental
public video sources. It uses an external yt-dlp binary, managed by the
application, to resolve video streams and plays them with the device's
native media stack.

%prep
%setup -q -n %{name}-%{version}

%build
%qmake5
make %{?_smp_mflags}

%install
%qmake5_install
install -Dm644 LICENSE %{buildroot}%{_datadir}/%{name}/LICENSE
install -Dm644 NOTICE %{buildroot}%{_datadir}/%{name}/NOTICE
install -Dm644 UPSTREAM.json %{buildroot}%{_datadir}/%{name}/UPSTREAM.json
install -Dm644 provenance.json %{buildroot}%{_datadir}/%{name}/provenance.json
install -Dm644 docs/LICENSING-AUDIT.md %{buildroot}%{_datadir}/%{name}/docs/LICENSING-AUDIT.md
install -Dm644 licenses/LGPL-2.0-or-later.txt %{buildroot}%{_datadir}/%{name}/licenses/LGPL-2.0-or-later.txt
install -Dm644 licenses/CC-BY-3.0.txt %{buildroot}%{_datadir}/%{name}/licenses/CC-BY-3.0.txt

# Refresh native URL-handler registration after an install, upgrade or removal.
%post
/usr/bin/update-desktop-database %{_datadir}/applications || :

%postun
/usr/bin/update-desktop-database %{_datadir}/applications || :

%files
%defattr(-,root,root,-)
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/applications/harbour-tubefish-links.desktop
%config(noreplace) %{_sysconfdir}/sailjail/permissions/harbour-tubefish.profile
%config(noreplace) %{_sysconfdir}/sailjail/permissions/harbour-tubefish-links.profile
%{_datadir}/icons/hicolor/86x86/apps/%{name}.png
%{_datadir}/icons/hicolor/108x108/apps/%{name}.png
%{_datadir}/icons/hicolor/128x128/apps/%{name}.png
%{_datadir}/icons/hicolor/172x172/apps/%{name}.png

%changelog
* Sun Dec 20 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.16-1
- Safely replace a saved YouTube session in Sailfish Secrets.
- Remember the opt-in to use a saved YouTube account for search and playback.

* Sat Dec 19 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.15-1
- Import YouTube playlist videos with the connected account and fill older empty imports on retry.
- Keep wrapped History titles above the creator name.
- Use peertube.org as the default PeerTube server.

* Sat Dec 19 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.14-1
- Focus the search field and open the keyboard when opening Search from Home.

* Fri Dec 18 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.13-1
- Close the sign-in window before browser shutdown and return to TubeFish after Connect.

* Fri Dec 18 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.12-1
- Allow Google Account setup and recovery suggestions during YouTube sign-in.

* Fri Dec 18 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.11-1
- Allow Google Account pages and documented Google sign-in paths after password entry.
- Show the destination of a blocked sign-in redirect without URL credentials or parameters.

* Fri Dec 18 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.10-1
- Allow YouTube's first-party account redirect during sign-in.
- Show a reason and a retry action when sign-in navigation is blocked.

* Mon Dec 14 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.9-1
- Use compact native selectors in search and library filter sheets.
- Offer Shorts-only YouTube search when Hide Shorts is disabled.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.8-1
- Correct button text measurement, wrapping, alignment and responsive groups.
- Align collection thumbnails and compact Search spacing.
- Add underlined description links with explicit external browser handoff.
- Keep Silica icons as the default and check layouts with the native SDK.
- Correct bell states, Related rows, video actions and comments expansion.
- Present the existing video on the cover with playback controls.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.7-1
- Offer consistent Sailfish and TubeFish original icon styles in Appearance.
- Fix Following clipping, compact Search spacing and queue drag handle sizes.
- Add floating queue dragging with a destination marker and edge scrolling.
- Preserve player icon compatibility and correct legacy raster provenance.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.6-1
- Fix shared-player ownership when returning from a second video.
- Use ambience defaults, themed actions and native touch minimums.
- Revise the Sailfish launcher icon and complete the pinned-source licence audit.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.5-1
- Remove embedded development probes and obsolete publishing utilities.
- Consolidate maintained tests, build instructions and application documentation.
- Keep playback errors out of system logs and ship licence and provenance notices.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.4-1
- Respect portrait cutouts in custom headers and inverted-portrait navigation.
- Widen appearance scales and resize controls, spacing and media rows.
- Add reversible Jolla Browser link routing with explicit TubeFish confirmation.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.3-1
- Remove thumbnail shader layers after a reported Sailfish interface restart.
- Bound thumbnail decoding and exercise artwork rendering and lifecycle changes.

* Sun Dec 13 2026 newuser124531 <362872423+newuser124531@users.noreply.github.com> - 0.5.2-1
- Improve browsing, collection navigation and request recovery.
- Retain account, privacy, playback and appearance updates.
