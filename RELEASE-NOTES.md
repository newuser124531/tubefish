# TubeFish 0.5.8-rc2

- A solid bell denotes Following; a hollow bell denotes not following.
- Move More beside the video title. Keep the four primary actions together or
  in balanced pairs when the labels need more space.
- Repair Related rows with measured thumbnail/text/action geometry and the
  shared playback/action-sheet behaviour.
- Make Comments an explicit Show/Hide control, with loading feedback.
- Show the current video on the app cover with play/pause and Stop actions.
  The existing render items move between the page, mini-player and cover;
  playback ownership and the media source remain unchanged. Existing audio
  playback continues when the cover is hidden.

Earlier responsive-layout and description-link changes are retained. Silica
icons remain the default; TubeFish original remains selectable. This is a
candidate for the [phone checks](docs/TEST-BUILD.md), including cover rendering,
paused-frame restoration and the A/B ownership regression.
