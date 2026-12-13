# TubeFish 0.5.7 device checks

Install the release RPM over the existing app after closing TubeFish. This keeps
settings and collections. Version 0.5.7 supersedes the 0.5.7-0.1.test1 candidate.

1. Open Settings → Appearance → Icon style. Select Sailfish, visit Search,
   Library, Settings, a video action menu and the player, then repeat with
   TubeFish original. The style should change immediately and survive a restart.
   Download, Watch later and playlist actions must use the same glyph wherever
   they appear. A saved item must retain its symbol rather than become a tick.
2. With light and dark ambiences, check the filled Follow bell, foreground
   Unfollow bell, plain CC, audio-track icon and readable action states.
   YouTube and PeerTube marks must retain their colours, including when pressed.
3. With large text/icons, check that Home's Following label is complete. Check
   Search's source name and tabs. In Compact density the per-row quick actions
   are hidden; the same actions must work from the three-dot menu.
4. Queue enough videos to scroll. Start one in the middle, then drag that item
   and others up and down using the smaller three bars. The preview must follow
   your finger, the destination must be visible, and edge scrolling must
   continue after the original row leaves the screen. Release to move once.
   Playback and its selected video must stay unchanged; the view must not jump
   to the top. Reopen the app to check the saved order.
5. Tap a handle without moving, cancel by leaving the page, rotate, or enter
   selection/private mode. There must be no unintended reorder. Ordinary row
   taps, flick scrolling and action buttons must still work.
6. Play A, open and play B, return to A, then use Play this video. Also minimise
   and reopen. Audio and controls must belong to the video identified on screen.
   Open Quality, Audio, Speed, Subtitles and Translate in both icon styles.

Record the package version (`rpm -q harbour-tubefish`), OS build and any failing
sequence. Mock Silica tests do not establish complete target-device rendering
or decoder behaviour. The earlier phone confirmation covers 0.5.6, not 0.5.7.

To roll back, close TubeFish and install the published 0.5.6 RPM using
`devel-su rpm -Uvh --oldpackage <rpm-path>`.
