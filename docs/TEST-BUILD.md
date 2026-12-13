# Test candidate: 0.5.7-0.1.test1

This candidate adjusts action icons and queue dragging after feedback on 0.5.6.
It is for device validation; no new public release or version tag is created.

## Changes

- Action menus use three horizontal dots; queue handles use three horizontal bars.
- The complete video-action sheet uses the original artwork shown in
  [the reference screenshot](screenshots/video-actions.png), including Add to
  playlist, the trailing chevrons and the close button. Theme tinting is retained.
- Channel actions use `icon-m-users`; Following uses the distinct notification
  bell. Account and saved-item actions retain their separate meanings.
- YouTube and PeerTube identity marks retain their original red/orange colours.
- Queue rows lift into a floating preview with a destination marker. Holding near
  either edge scrolls the list. Only releasing commits the move; the currently
  playing video and scroll position are preserved. Changed queues, private mode,
  selection, navigation and resizing cancel a pending drag.

The tested 0.5.6 playback-ownership fix, appearance preferences and launcher icon
are retained. No data-format or permission change is introduced.

## Install and test

Close TubeFish, copy the RPM into the phone's Downloads folder, and run:

```sh
devel-su rpm -Uvh "$HOME/Downloads/harbour-tubefish-0.5.7-0.1.test1.aarch64.rpm"
rpm -q harbour-tubefish
```

1. Check three-dot buttons on Search, Home, Library and the queue. Tapping one
   opens the appropriate actions and does not play the row.
2. Compare the video-action sheet with the reference screenshot. Check every
   icon, Add to playlist, and the resulting actions with a light and dark ambience.
   Check the channel/users and Following/bell icons elsewhere in the app.
3. Switch between YouTube and PeerTube in Search. Their marks should remain
   coloured, including when the source button is pressed.
4. Queue enough videos to scroll. Start one in the middle, then drag that item
   and other items up and down using the three bars. The preview must follow your
   finger, the destination must be visible, and edge scrolling must continue
   after the original row has left the screen. Release to move once. Playback
   and its selected video must remain unchanged; the view must not jump to the
   top. Close and reopen the app to check the saved order.
5. Tap a handle without moving, cancel by leaving the page, rotate, or enter
   selection/private mode. There must be no unintended reorder. Ordinary row
   taps, flick scrolling and action buttons must still work.
6. Repeat the earlier playback regression: play A, open and play B, return to A,
   then use Play this video. Also minimise and reopen. Audio and controls must
   belong to the video identified on screen.

Report the package version, OS build and any failing sequence. This checklist
still needs phone feedback; automated Qt fixtures are not full Silica validation.

## Build and rollback

The runtime builder verifies every packaged file and preserves the reviewed
0.5.5 ARM64 executable, also used in 0.5.6. No new native compilation is claimed.
`BUILD-PROVENANCE.json` records the exact source and payload hashes. The licence
texts and current tracked-file inventory are installed with the RPM.

To roll back, close TubeFish and install the published 0.5.6 RPM using
`devel-su rpm -Uvh --oldpackage <rpm-path>`.
