# Changelog

Format: [Keep a Changelog](https://keepachangelog.com). Versions follow [Semantic Versioning](https://semver.org). The release workflow copies a version's section into its GitHub release notes.

## [Unreleased]

## [1.1.0] - 2026-12-24

### Added

- Update check: a link to the download page appears when a newer version is out. Checks GitHub weekly (can be turned off in the app menu) or on "Check for Updates…"
- "Rotation" row for videos stored rotated, like portrait phone clips

### Fixed

- "Display Aspect Ratio" and "On 16:9 TV" take rotation into account: portrait phone clips no longer "fill the whole screen"

- Several files dropped on a window open as tabs in drop order, not reversed
- A file loading slowly no longer replaces the report of a file dropped after it
- Motion JPEG videos (common for camera clips) get their thumbnail from 10% in, not from the first frame
- A file that `ffprobe` can't finish reading in 60 seconds (e.g. on a stalled network drive) shows an error instead of loading forever
- Files that can't be read get a proper error screen, not a nearly empty report
- Thumbnails of anamorphic video (non-square pixels, e.g. DVD rips) keep the displayed shape instead of looking squeezed

## [1.0.0] - 2026-10-02

### Added

- Video file inspector: drop a file on the window or Dock icon, or press `Command`+`O`
- Tabs per stream kind (General, Video, Audio, Subtitles, Cover Art), only those present in the file
- Thumbnail and cover-art previews
- "On 16:9 TV" row and a 16:9 TV guide on the start screen
- Native window tabs: several files open as tabs, `Command`+`T` for an empty one
- Universal app (Apple Silicon and Intel)
