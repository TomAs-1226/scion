# App results

## Maccy 2.8.0

Source: the author's GitHub release (`p0deje/Maccy`, `Maccy.app.zip`). The ZIP has 5,288,775 bytes and SHA-256 `e684e1ce0c60d7cffd3a2b182dc37bd7e88c29967a64a431a2c71be65b1d27e0`, matching the release metadata. It was added successfully with `scion.exe install`.

| Slice | Result | What worked | What did not / was not tested | Error text |
|---|---|---|---|---|
| Intel / x86_64 | Pass, exit 0 | The app opened its history window and one menu-bar status icon. Output: `APP OK: 1 visible windows ""; documents: 0; icons: 1 (535 pixels)`. | Manual text capture, search, choosing an entry, and preferences were not tested. Image and file clipboard support is not claimed. | No runtime error. `Win+Shift+C` was occupied, so Scion used `Ctrl+Alt+Shift+C`. |
| Apple silicon / arm64, translated | Pass, exit 0 | The same history-window and status-icon check passed with `SCION_ARCH=arm64`. | Same untested functionality as above. This is a compatibility result, not a performance benchmark. | No runtime error. The same shortcut fallback was reported. |

The scripted runs took 20.2 s (x86_64) and 66.1 s (arm64), but used different intentional test delays (`SCION_TEST_CLICK=10`, `SCION_TEST_GUI=20` versus `50`/`65`). These totals must not be read as a speed comparison.

The first `scion get Maccy` attempt ended with `scion: Maccy: The download stopped half way. Check your connection and try again.` This was a network download failure, not an app compatibility failure. Downloading the same author-published asset through the GitHub API succeeded and its digest was verified before installation.
