# Instructions for the agent on the Windows PC

You are on the owner's new Windows PC. Work through the steps in order, and tell the owner the result of each in one or two plain sentences.

**Goal:** run Mac apps on this PC without macOS, using scion (this repository), and make that work well on its Intel Core Ultra X7 processor, Arc B390
graphics and Intel NPU. This repository is a copy of [inigo99/scion](https://github.com/inigo99/scion).

**State on 2026-12-27:** nothing here has been tried on this PC, on an Arc B390 or on an Intel NPU. scion's documents say that it needs a GPU with Vulkan 1.3.
They say nothing about the B390, and scion has no NPU support.

## Rules

- **Ask the owner first** before you install a program or driver, change a setting, restart the PC, or need administrator rights.
- **Never turn off a Windows protection:** Secure Boot, memory integrity, SmartScreen, Smart App Control or the virus scanner. If one of them blocks scion, stop
  and tell the owner which one.
- **This repository is public.** Before each commit (`scion report` in particular puts the user name into its file), remove user names, the computer's name, folders under `C:\Users\NAME`, serial numbers, network addresses and keys.
- **Clean room.** Read the clean-room rule in [CONTRIBUTING.md](CONTRIBUTING.md). Use only public information about Apple's libraries: no Apple files, no disassembly,
  and no code or notes from projects that worked that way.
- **Be exact.** Say "works" only for what you ran on this PC, with the saved output. Mark everything else as a guess.
- Push to a branch here, not to `main`. Send nothing to the original project unless the owner asks.
- Download apps only from their authors.

## What the PC needs

| What | For | Check |
|---|---|---|
| Windows 11, 64-bit, up to date | everything | step 1 |
| Intel graphics driver 32.0.101.9175 or newer | Metal apps; an older one lost the GPU on the smaller Arc B370 ([report](https://github.com/Nwflower/Reims-Go/issues/25)) | step 1 |
| Intel NPU driver | step 5 | step 1 |
| [Git](https://git-scm.com/download/win) and [GitHub CLI](https://cli.github.com), signed in as the owner | fetching and sending files | `git --version`, `gh auth status` |
| Python, 64-bit | step 5 only | `python --version` |
| WSL2 with Ubuntu 24.04 | step 6 only: scion is built on Linux | `wsl --status` |

Do not install the last two before their step.

## 1. Check the PC

```powershell
git clone https://github.com/TomAs-1226/scion
cd scion
git switch -c pc-results
mkdir pc-results
```

Read [pc/check-pc.ps1](pc/check-pc.ps1): it should only read system information. Then run it and keep its report:

```powershell
powershell -ExecutionPolicy Bypass -File pc\check-pc.ps1
move pc-report.txt pc-results\
```

Explain every line marked `CHECK` or `ERROR` to the owner. If the graphics driver is too old, offer Windows Update or Intel's own driver page, and run the check again afterwards.

## 2. Get scion and its tests

GitHub builds both. Take the newest build that has them:

```powershell
$run = gh api "repos/TomAs-1226/scion/actions/artifacts?name=scion-build" --jq '[.artifacts[]|select(.expired|not)][0].workflow_run.id // empty'
gh run download $run --repo TomAs-1226/scion --name scion-build
tar xf build.tar
bin\scion.exe doctor
```

There must now be `bin\scion.exe`, `bin\scion-metal.dll` and `out\tests`. Do not commit them or `build.tar`. If `$run` is empty, the build has not finished or is over 7 days old:
look at the repository's Actions page, and ask the owner before you start one with `gh workflow run ci.yml --repo TomAs-1226/scion`.

## 3. Run the tests

Windows open and close by themselves meanwhile, so ask the owner to leave the PC alone. First Metal, then everything:

```powershell
$env:SCION_METAL_INFO = '1'
powershell -ExecutionPolicy Bypass -File tests\run.ps1 Metal 2>&1 | Out-File -Encoding utf8 pc-results\metal.txt
Remove-Item Env:SCION_METAL_INFO
powershell -ExecutionPolicy Bypass -File tests\run.ps1 2>&1 | Out-File -Encoding utf8 pc-results\all.txt
```

- Full output of failed tests is in `out\tests\failed-logs`. [docs/testing.md](docs/testing.md) explains the tests.
- **Check that the B390 did the work.** Go to `out\tests`, set `$env:SCION_METAL_INFO = '1'` and run `..\..\bin\scion.exe cube_x86_64`. The output names the Vulkan device.
  If it is not the Arc, the Metal results say nothing about the B390. Go back to the repository's folder afterwards.
- If the screen goes black or the driver restarts, stop. Write down the test and the time, and look for event 4101 in the Windows System log.

## 4. Try apps

`bin\scion.exe get` lists apps that scion can fetch from their authors. Ask the owner which Mac apps they want most and try those too, if they have the files. For each app, write into
`pc-results\apps.md`: name, version, Intel or Apple silicon, what worked, what did not, and the error text. Try at least one with `$env:SCION_ARCH = 'arm64'`: that shows how fast translated apps are.

## 5. See whether the NPU answers

This needs Python. Use a separate environment, outside the repository:

```powershell
python -m venv $env:TEMP\npu
& $env:TEMP\npu\Scripts\python -m pip install openvino
& $env:TEMP\npu\Scripts\python -c "from openvino import Core; c = Core(); print([(d, c.get_property(d, 'FULL_DEVICE_NAME')) for d in c.available_devices])" | Out-File -Encoding utf8 pc-results\npu.txt
```

`NPU` in the list means that Intel's library can use it. It does not mean that a Mac app can.

## 6. Report, then fix

1. Write `pc-results\README.md`: the PC, the driver versions, the commit and build used, how many tests passed, failed and were skipped, and the three most important problems.
2. Check all files for personal details (see Rules), commit only `pc-results`, and push the branch `pc-results`.
3. Agree with the owner what comes first. The planned order is:
   1. what fails on the Arc B390;
   2. the apps that the owner wants;
   3. Core ML on the NPU, through Intel's [OpenVINO](https://github.com/openvinotoolkit/openvino). The hard part is reading the compiled models in apps (`.mlmodelc`), whose format Apple
      does not publish. OpenVINO's NPU support needs models with fixed shapes.
4. For changes to scion, follow [docs/building.md](docs/building.md) in WSL2, one branch per change, with a test for each.
