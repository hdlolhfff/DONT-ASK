# Ultimate Bloatware Mega Deluxe

A deliberately over-the-top app installer for chaos testing in disposable environments.

## Release

Current release: **v3.1.1** (see `RELEASE_NOTES.md`).

## What this repo includes

- **Windows mega installer** (`install-bloatware-mega.ps1`)
  - Category-based install menus.
  - Uses **winget + Chocolatey**.
  - Supports flags: `-All`, `-Chaos`, `-DryRun`.
  - Optional **Chaos Mode** to launch installed apps.
  - End-of-run failure summary.
- **macOS installer** (`install-bloatware-macos.sh`)
  - Category-based install menus.
  - Uses **Homebrew** (`brew install` + `brew install --cask`).
  - Supports flags: `--all`, `--chaos`, `--dry-run`.
  - Compatible with macOS default Bash 3.2 (including macOS 12 Monterey).
  - Optional **Chaos Mode** to launch GUI apps.
  - End-of-run failure summary.
- **Windows package-manager helper** (`install-choco-winget.ps1`)
  - Checks and helps bootstrap winget/choco prerequisites.

## Safety warning

These scripts install a large number of packages and are intended for **VMs or throwaway systems** only.

## Usage

### Windows

1. Open **PowerShell as Administrator**.
2. Optionally run prerequisite helper:

```powershell
.\install-choco-winget.ps1
```

3. Run interactively:

```powershell
.\install-bloatware-mega.ps1
```

4. Or run fully scripted:

```powershell
.\install-bloatware-mega.ps1 -All -Chaos
```

### macOS

1. Ensure Homebrew is installed: <https://brew.sh>
2. Run interactively:

```bash
./install-bloatware-macos.sh
```

3. Or run fully scripted:

```bash
./install-bloatware-macos.sh --all --chaos
```

4. Dry-run preview:

```bash
./install-bloatware-macos.sh --all --dry-run
```
