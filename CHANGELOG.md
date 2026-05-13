# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-05-12

### Added
- Modernized codebase for Ruby 3.2+ and Gosu 1.4.6
- `Projectile` base class with `Bullet`, `Laser`, and `Blaster` subclasses
- `Ship` base class with `Player`, `Enemy`, and `Wingman` subclasses
- `CollisionDetector` module — pure Ruby circle-overlap math, no Gosu dependency
- `WeaponProgression` class — laser unlock at 50 kills, blaster at 150
- Optional AI wingman toggled from the start screen (W key)
- Wingman AI: four-state machine (escorting, engaging, evading, returning)
- `TargetPrioritizer` — scores enemies by proximity and trajectory threat
- `PredictiveAimer` — quadratic intercept calculation for moving targets
- `FormationKeeper` — positions wingman relative to player with screen-edge clamping
- RSpec test suite covering all pure-logic components (~65 examples)
- Scene architecture: `StartScene`, `GameScene`, `EndScene` via `GameWindow`

### Fixed
- `WIDOW_HEIGHT` typo corrected to `WINDOW_HEIGHT`
- `go_backwards` rewrote from broken angle-check logic to clean velocity reversal
- End screen copy cleaned up for readability

### Changed
- Entry point moved out of class body into `sector_five.rb`
- Collision detection extracted from inline loops into `CollisionDetector`
- Weapon unlock messages use a timed display via `WeaponProgression#newly_unlocked`
