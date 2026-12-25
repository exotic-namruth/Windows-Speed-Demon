# Windows Speed Demon

Two batch scripts that clear temporary files and caches on Windows 10 and 11. Both need administrator rights, try to create a restore point first, and write a log.

| Script | Notes | Logs |
|:--|:--|:--|
| `windows_deep_cleaner.bat` | Coloured output; also runs `sfc /scannow` and Disk Cleanup | `C:\WindowsCleaner\logs` |
| `UltraDeepClean.bat` | Plain output; also removes CBS logs older than 14 days | `C:\UltraDeepClean\logs` |

## Before you run it

- **The Recycle Bin is emptied in both modes.** Restore anything you need first.
- Temp folders and browser caches are cleared for every user profile on the PC. Close your browsers and save your work; Explorer restarts at the end.
- Check that the script reports `[+] Restore point created`. If it shows `[-]`, System Protection is probably off. The script continues anyway, so close the window if you want a restore point.
- A restore point covers system files and settings. It does not bring back deleted personal files.

## Usage

1. Download the script and read through it.
2. Right-click it and choose **Run as administrator**.
3. Press `S` for Safe or `A` for Aggressive.
4. Restart when it finishes.

## What each mode does

**Safe**
- Temp files, thumbnail and icon caches
- Edge, Chrome and Firefox caches (default Edge/Chrome profile)
- Windows Update download cache
- Recycle Bin and DNS cache
- Component store cleanup
- Recent files list (`windows_deep_cleaner.bat` only)

**Aggressive** does all of that, plus:
- Component store `ResetBase`: installed updates can no longer be uninstalled
- Clears all Windows event logs, which removes troubleshooting history
- Turns hibernation off, which also disables Fast Startup. Undo with `powercfg -h on`
- Clears Prefetch, so the next few app launches may be slower
- Deletes crash dumps (`windows_deep_cleaner.bat` only)

Use Safe unless you need the extra space. How much is freed depends on the PC; the script prints the figure at the end.

## License

MIT. See [LICENSE](LICENSE).
