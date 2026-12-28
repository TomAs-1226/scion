# Windows PC results — 2026-12-28

## PC

- Lenovo IdeaPad Pro 5 14IPH11 (machine type 83SH)
- Windows 11 Home (Simplified Chinese), build 26200, 64-bit
- Intel Core Ultra X7 358H, 16 cores / 16 threads
- 32 GB memory
- Intel Arc B390 GPU, PCI device ID B080
- Intel AI Boost NPU

## Drivers and software

- Intel graphics driver: **32.0.101.9175 WHQL**. The OEM driver 32.0.101.8860 was updated with Intel's signed package; its SHA-512 matched Intel's published value. The new driver became active after a restart.
- Vulkan loader: **1.4.350.0**
- Intel NPU driver: **32.0.100.4841**
- GitHub CLI: 2.108.0
- Python: 64-bit 3.13.14
- OpenVINO: 2026.5.1, installed only in a separate temporary environment

`pc/check-pc.ps1` reports OK for every check after the graphics update and restart. There are no CHECK or ERROR lines in `pc-report.txt`.

## Source and build tested

- Source checkout: `4877c776b22232de4f2de01848a391fa173ad80f` (`main` when the PC work started)
- Scion version: **0.6.3**
- GitHub Actions build: [52186889602](https://github.com/TomAs-1226/scion/actions/runs/52186889602), which completed successfully
- Build commit: `3a53060b4782f0b87d244025db4708d279af5915`
- Artifact: `scion-build`, artifact ID `18007857732`

`scion.exe doctor` passed every check. It identified the Arc B390 with Vulkan 1.4, found the Metal and MSL libraries, and confirmed that the data directory is writable. The separately saved `cube.txt` run names `Intel(R) Arc(TM) B390 GPU` as the Vulkan device and ends with `METAL CUBE OK`.

## Tests

| Run | Passed | Failed | Skipped |
|---|---:|---:|---:|
| Metal only | 14 | 0 | 0 |
| Full Windows suite | 171 | 3 | 75 |

The full output is in `metal.txt` and `all.txt`; complete failure logs are in `failed-logs/`.

### Three most important problems

1. **`signals + Mach x86_64` fails in `thread_suspend/get_state`.** The thread suspend stop check returns 0 where 1 is expected, and the saved program counter is 0. The process exits 1.
2. **AppKit fails the same mouse-down check on both architectures.** At view coordinate `(10,280)`, `mouseDown` is not delivered correctly; mouse-up, scrolling, keyboard input, resizing, Metal drawing, display-link ticks and closing all pass in these runs.
3. **Coverage is incomplete.** The full suite skipped 75 cases. This includes both terminal cases (`openpty: Invalid argument`) and cases whose optional test programs or third-party apps were not present. These skips must not be counted as working compatibility.

## App tried

Maccy 2.8.0 passed the automated history-window/status-icon check as both x86_64 and translated arm64. The default global shortcut was occupied, so Scion selected `Ctrl+Alt+Shift+C`. Manual clipboard capture, search, entry selection and preferences remain untested. See `apps.md` for exact scope and the download recovery note.

## NPU

OpenVINO listed:

```text
CPU: Intel(R) Core(TM) Ultra X7 358H
GPU: Intel(R) Arc(TM) B390 GPU (iGPU)
NPU: Intel(R) AI Boost
```

This proves only that OpenVINO can address the NPU on this PC. It does **not** show that Scion, Core ML or a Mac app can use it. Scion currently has no NPU support.
