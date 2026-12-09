# Jev + Cua for Windows

A local installation of [Cua Driver](https://github.com/trycua/cua) connected to
[TypeSafe's Jev](https://docs.typesafe.ai/introduction). The Python bridge sends
the selected window's accessibility text to Jev, offers a finite set of actions,
and executes the selected action through Cua's official MCP interface.

This is an unofficial bridge. It is not affiliated with Cua or TypeSafe. It uses their
public SDKs and release archives.

## Install

Requirements: Windows 10/11 x64, Python 3.10 or later, and a TypeSafe API key. Jev
requests are billable.

```powershell
git clone <this repository>
cd <repository folder>
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

Setup downloads the pinned Cua Driver release, creates `.venv`, installs the locked
Python dependencies, and copies `.env.example` to `.env`. Put your key in `.env` as
`TYPESAFE_API_KEY=...`.

## Start

Open PowerShell in this folder:

```powershell
.\jev.cmd doctor
.\jev.cmd demo
```

`doctor` checks the local connection without making a Jev request. `demo` opens
a temporary native test window, makes **one billable Jev request**, clicks its
Connect button through Cua, verifies the changed status, and closes the window.
Its result is saved in `outputs/demo-result.json` if the test passes.

## Use an application

```powershell
.\jev.cmd windows
```

Choose the target's `pid` and `window_id` from that output. Use those numbers in
the following commands; the example numbers are placeholders:

```powershell
.\jev.cmd inspect --pid 1234 --window 5678
.\jev.cmd plan --pid 1234 --window 5678 --goal 'Click the Preferences button'
.\jev.cmd run --pid 1234 --window 5678 --goal 'Click the Preferences button' --max-steps 6
```

`inspect` only reads the window locally. `plan` makes one Jev request and prints
the proposed action. `run` performs actions in the selected window, taking a
fresh observation after each action. Ctrl+C stops it; runs are capped at 25
decisions (12 by default), with automatic API retries disabled.

To enter text, provide the exact strings Jev may choose from:

```powershell
.\jev.cmd run --pid 1234 --window 5678 --goal 'Enter hello in the message field' --text 'hello'
```

Repeat `--text` for additional possible values. Jev makes structured choices;
it does not generate prose. This bridge supports accessible click targets and
editable text fields. Canvas-only apps, pixel targeting, arbitrary keyboard
shortcuts, window switching, and automatic text generation are not implemented.
Background input errors stop the run rather than switching focus automatically.

A `DONE` decision is the model's assessment. Check the actual result in the app.
The connection demo additionally checks its expected status independently.

## Configuration and installation

`TYPESAFE_API_KEY` and optional `JEV_MODEL` belong in the gitignored `.env` file.
An existing process environment value takes precedence. The default model is
`jev-1.13.0`. Obtain a key from the [TypeSafe console](https://console.typesafe.ai/).
Never put a key in a command argument or tracked source file.

`plan`, `run`, and `demo` send the selected window's title, accessibility text,
controls, goal, and recent actions to `https://api.typesafe.ai/v1/systemone`.
They do not send screenshots or other applications' window contents. UI text
can contain private information, so select an appropriate target window.

For a fresh installation on Windows x64 with Python 3.10 or later:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

The setup pins and verifies the official Cua Windows release archive:

- Cua Driver **0.28.2** in `.tools/cua-driver/`
- TypeSafe SDK **0.6.0** and MCP SDK **2.2.0** in `.venv/`
- Full resolved Python versions in `requirements.lock.txt`
- Cua archive SHA-256: `3c1fcf10ff9513b94e4af78ad6a216ab62aa95b2c9a3b70dfbdba9f04e021533`

The launcher owns a temporary Cua MCP process and closes it on exit. It does
not register a scheduled task or install a background service. Run from your
normal interactive Windows desktop; an isolated service/sandbox session cannot
see your open windows. Driver diagnostics are kept in `.runtime/driver.log`.
The upstream driver may also keep its own per-user version-check cache.

This installs the native Windows Driver component of Cua. Cloud desktops,
Lume VMs, and the benchmark/training monorepo are not required for this setup.

## Verify offline

```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
.\.venv\Scripts\python.exe -m pip check
```

The tests check stale and disabled controls, exact text entry, payload selection,
window identity, unsupported model output, and driver error handling. They do
not call TypeSafe or operate your desktop.

References: [Cua installation](https://cua.ai/docs/how-to-guides/driver/install),
[Cua MCP connection](https://cua.ai/docs/how-to-guides/driver/connect-your-agent),
[TypeSafe Python SDK](https://docs.typesafe.ai/sdk/python),
[Jev models](https://docs.typesafe.ai/models),
[Cua license](https://github.com/trycua/cua/blob/main/LICENSE.md).

## License

The bridge source is MIT licensed. See [LICENSE](LICENSE). Cua Driver and the TypeSafe
SDK are downloaded at setup time and are covered by their own licenses.
