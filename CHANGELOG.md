# EasyPreyProgress Changelog
All notable changes to this project will be documented in this file.

## Version 1.1.11

- Distinguish reported live percentages from stage estimates, objective-derived estimates and ambiguous widget estimates in the bar.
- Add opt-in Nightmare warning audio, deduplicating repeated and combined Echo/Bloody Command warnings, with a short rearm interval.
- Add regressions for progress labels and warning transitions; preserve all themes and existing display controls.

## Version 1.1.10

- Target Retail 12.1.7 (interface 120107); validated with mock regression tests, not in-game.
- Exclude test sources from runtime packages.
- Include the existing repository license and exclude development tests from the runtime package.

## Version 1.1.9 (23/10/2026)
- Guard widget, quest, and text parsing against secret values before comparing, indexing, or calculating.
- Remove the restricted legacy aura scan fallback; unavailable aura data no longer triggers warnings.
- Limit Blizzard widget suppression to identified Prey frames, preserving their original alpha and leaving shared containers and animations alone.
- Defer Blizzard frame visibility changes during combat and skip protected or forbidden frames.
- Update Prey frame detection for the current animation methods and avoid duplicate OnShow hooks after switching hunts.
- Replace the legacy shared theme dropdown with Blizzard's current menu API.

## Version 1.1.8 (15/10/2026)
- Updated the addon interface version to `120105` for World of Warcraft Retail `12.1.5`.

## Version 1.1.7 (12/08/2026)
- Updated the addon interface version for World of Warcraft `120100`.

## Version 1.1.6 (17/06/2026)
- Updated the addon interface version for World of Warcraft `120007`.
- Improved widget cache handling after switching Prey Hunts so old Blizzard widget data is ignored until the new hunt provides fresh zone-relevant data.

## Version 1.1.5 (07/06/2026)
- Fixed old Blizzard widget cache data from a completed Prey Hunt carrying over into the next accepted hunt.
- Bound cached widget progress to the active Prey quest and refreshed state on quest turn-in.

## Version 1.1.4 (07/06/2026)
- Fixed stale progress, stage, and trap text carrying over after turning in a Prey Hunt and accepting a new one.
- Reset transient widget and warning state when the active Prey quest changes.

## Version 1.1.3 (11/05/2026)
- Fixed a `secret string value` error caused by the Echo of Predation nameplate fallback.
- Removed the unsafe nameplate GUID parsing path to avoid taint-related errors in combat.

## Version 1.1.2 (08/05/2026)
- Added Nightmare hunt warning text for `Echo of Predation` and `Bloody Command`.
- Added clearer on-bar warnings for `Kill Something` and combined Echo/Kill mechanic moments.
- Added an option to show or hide warning text.
- Improved warning persistence so `Kill Something` and Echo warnings fade more naturally instead of disappearing too early or lingering too long.
- Refined warning detection using player aura checks and Echo-related nameplate presence.
- Cleaned up the warning logic for easier maintenance.

## Version 1.1.1 (22/04/2026)
- Updated the addon interface version for World of Warcraft `120005`.
- Bumped the addon version for the new WoW client compatibility release.

## Version 1.1.0 (15/04/2026)
- Added a native in-game options panel for EasyPreyProgress.
- Added `/epp options`, `/epp config`, and `/epp settings` to open the options panel.
- Added settings for showing the bar, zone-only visibility, showing the bar without an active Prey Hunt, hiding the default Blizzard Prey widget, and resetting the bar position.
- Added appearance settings for scale, width, theme, title visibility, percentage text, and trap text.
- Added `Blizzard Gold`, `Dark Minimal`, and `Predator Red` theme presets.
- Added a reset appearance button.
- Polished the options panel layout and theme dropdown spacing.
- Simplified movement: the bar can now be moved by holding `Shift` and dragging, without using a lock or unlock command.
- Removed lock/unlock from the public command flow.
- Removed internal debug and inspection slash commands from the public addon build.

## Version 1.0.1 (08/04/2026)
- Improved Blizzard Prey widget suppression to more reliably hide leftover visual elements.
- Added safer handling for Blizzard widget model scenes tied to Prey Hunt UI remnants.
- Refined stage fallback percentages so Stage 1 starts at `0%` instead of appearing partially completed.
- Simplified the stage line to show only `Stage X/4` for a cleaner and more compact display.
- Improved trap text presentation by placing it on its own line beneath the stage.
- Continued visual polish for the bar, title, spacing, and colors.

## Version 1.0.0 (08/04/2026)
- First public release of EasyPreyProgress.
- Added a compact Prey Hunt progress bar with live stage tracking.
- Added stage-based fallback progress when Blizzard does not provide a live percentage.
- Added nearby trap text detection from the live Prey widget and quest text when available.
- Added automatic prey-zone visibility checks with safer subzone handling.
- Added support for hiding the default Blizzard Prey widget.
- Added Shift-drag repositioning and saved bar position.
- Added stage-aware colors and a polished Blizzard-inspired visual style.
- Added slash commands for visibility, locking, reset, debug output, zone-only mode, and Blizzard widget toggling.
