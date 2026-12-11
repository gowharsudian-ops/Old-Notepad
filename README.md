# Old Notepad

A small Windows batch utility that applies a few registry settings intended to make the classic Notepad experience easier to use on supported Windows installations.

> **Important:** This does not install an old Notepad application or guarantee that the legacy Notepad interface is available on every Windows version. Windows may replace or redirect Notepad behaviour depending on the version and installed components.

## Features

- One-file setup using a Windows batch script
- Requests administrator permission only because some settings are under `HKEY_LOCAL_MACHINE`
- Creates timestamped registry backups before changing settings
- Includes a restore script to undo the settings
- Uses the Notepad executable supplied by Windows; no third-party installer is bundled

## Files

| File | Description |
| --- | --- |
| `oldnotepadsetup.bat` | Backs up the relevant registry keys, applies the settings, and opens Windows Notepad |
| `restore-defaults.bat` | Removes the settings applied by setup and imports the saved registry backups |

## Requirements

- Windows 10 or Windows 11
- A Windows account that can approve a User Account Control (UAC) administrator prompt
- Windows Registry access

Compatibility can vary between Windows builds. The script does not replace the modern Notepad app with an older executable.

## Installation

1. Download this repository (for example, using **Code → Download ZIP**) and extract it.
2. Open the extracted folder.
3. Double-click `oldnotepadsetup.bat`.
4. Approve the UAC prompt if Windows asks.
5. Read the prompt and choose **Y** to continue.

The script saves backups under:

`%LOCALAPPDATA%\Old-Notepad\Backup-<timestamp>\`

It also records the latest backup folder in `%LOCALAPPDATA%\Old-Notepad\latest-backup.txt`.

## Undo / restore

1. Open the same extracted repository folder.
2. Run `restore-defaults.bat`.
3. Approve the UAC prompt.
4. Choose **Y** to restore the saved settings.

Keep the backup folder until you are sure you no longer need it. The restore script uses the most recent backup created by setup.

## Registry changes

The setup script changes only these settings:

| Registry location | Change |
| --- | --- |
| `HKCU\Software\Microsoft\Notepad` | Sets `ShowStoreBanner` to `0` |
| `HKLM\SOFTWARE\Classes\Applications\notepad.exe` | Deletes the `NoOpenWith` value if present |
| `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\notepad.exe` | Sets `UseFilter` to `0` |

The setup exports the relevant registry keys before making changes. The script no longer deletes the entire `App Paths\notepad.exe` key.

## Safety notes

- Review the `.bat` files before running them.
- Registry changes can affect Windows behaviour. Create a Windows restore point if you are making system changes.
- Do not run scripts from sources you do not trust.
- This project is provided **as-is**, without warranty.
- If setup reports an error, keep the backup folder and use the restore script.

## Contributing

Bug reports, compatibility notes, and pull requests are welcome. Please include your Windows version/build when reporting an issue.

## Credits

Created by [gowharsudian-ops](https://github.com/gowharsudian-ops).
