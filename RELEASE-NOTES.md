# TubeFish 0.5.8 candidate

- Correct button sizing using the rendered Silica label. Keep words whole and
  center text/icons together; grouped controls share heights and adapt columns.
- Apply the fix across Home, video creator actions, Channel, Following,
  Appearance, search/collection filters, playlists, accounts and download actions.
- Align Channel, History and playlist thumbnail proportions with Home/Search.
  Compact Search keeps its empty-state message closer to the controls.
- Underline description web links and open their exact address in Jolla Browser.
  Query parameters are preserved; other provider text is escaped and displayed
  as text. Browser handoff uses the existing sandbox permission.
- Keep Silica icons as the default. TubeFish original remains selectable.

This candidate responds to the phone screenshots showing regressions in 0.5.7.
It requires the new [phone checks](docs/TEST-BUILD.md) before being described as
fully verified on device. Build logs and source/package hashes accompany it.
