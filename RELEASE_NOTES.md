# Release Notes

## v3.1.1 - macOS 12 Compatibility Fix

### Fixed
- Replaced `mapfile` usage with Bash 3.2-compatible de-duplication logic so the macOS installer works on Monterey/default Bash.
- Added explicit macOS version output at startup for easier troubleshooting.
- Improved failure output loop compatibility for older Bash behavior.

## v3.1 - Mega Cross-Platform Refresh

### Added
- macOS installer flags:
  - `--all`
  - `--chaos`
  - `--dry-run`
- Windows installer flags:
  - `-All`
  - `-Chaos`
  - `-DryRun`

### Improved
- End-of-run failure summary for installs and launches.
- Duplicate package removal before install.
- More robust release-ready docs and usage examples.

### Files
- `install-bloatware-mega.ps1`
- `install-bloatware-macos.sh`
- `README.md`
