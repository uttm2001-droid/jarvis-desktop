# Jarvis Desktop

Jarvis is a local-first desktop assistant starter for macOS. It can launch installed apps, move the visible pointer, click, scroll, type, press selected keys, and capture the screen. Each command is shown with its arguments; pressing **Run action** executes it directly. The normal OS cursor is used, so you can watch it move and take control at any time.

This is an early, user-steered desktop controller, not an autonomous agent. It does not yet look at a screenshot and decide the next action on its own. You tell it where to move/click and what to type. Its keyboard and pointer actions can be sent to a foreground app, including games, but compatibility varies and this project has not been validated across apps or games.

## Features

- **Visible desktop control:** use the actual Mac pointer with adjustable travel time, clicks, scroll, keyboard input, and app launch.
- **Local AI bridge:** configurable Ollama-compatible local model endpoint. A paid cloud model API is not required for the local setup.
- **3D workstation:** create a blockout from box, cylinder, and sphere primitives in a browser and export GLB for Studio's 3D importer.
- **Optional Roblox Studio plugin:** inspect a selected Luau script and preview a full source replacement before applying it. Jarvis is a desktop assistant; this plugin is one optional tool.

The local model bridge is currently used for the optional Luau script workflow, not for autonomous screen understanding. Blood is not an AI model or an AI-specific language. It is an early pre-alpha systems language, so Python remains the companion runtime for this prototype.

## Requirements

- macOS 13 or later for desktop controls.
- Python 3.10+ for the local companion.
- Ollama installed locally for AI requests. It is optional for using the desktop controls.
- A modern browser for the modeler.
- Roblox Studio only if you want to use the optional plugin.

### Local model hardware

A small quantized 7B/8B model is a reasonable starting point on a machine with 16 GB of unified/system memory; 32 GB gives more room for larger models and context. Larger 14B+ models generally need more memory and run more slowly, especially on CPU. Exact speed and quality depend on the model, quantization, context size, and hardware. Jarvis makes no claim that a local model beats Claude Opus 5.6 or operates faster than OpenAI Skydive.

## Quick start

1. Install Ollama locally and pull a code model that fits your machine, for example `qwen2.5-coder:7b`. The AI model is optional for desktop controls.
2. In a terminal, from this repo, run:

   ```sh
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r companion/requirements.txt
   python companion/server.py
   ```

3. Open `http://127.0.0.1:8765/`.
4. Choose an action, review its request preview, and select **Run action**. For pointer actions, use screen coordinates. Use **Capture screenshot** to see the current screen in the panel.
5. If macOS asks, grant Accessibility permission to the Python host app for mouse/keyboard control. Screen capture may separately require Screen Recording permission.

## Cursor and app control

Jarvis moves the system pointer, so its path and clicks are visible in the app you are using. Set the travel time to make movement easier to follow or nearly immediate. The app launch action accepts an installed macOS app name. Pointer, scroll, and key actions target the foreground app.

Each action runs when you click **Run action**, with no second confirmation prompt. Keep the computer visible and interrupt an action if the screen is going somewhere unexpected. This starter has no autonomous loop, no continuous screen feed to the model, and no global stop-key hook yet.

## Local model configuration

Set these environment variables before starting the companion:

- `JARVIS_HOST` (default `127.0.0.1`; keep it loopback-only)
- `JARVIS_PORT` (default `8765`)
- `OLLAMA_URL` (default `http://127.0.0.1:11434`)
- `JARVIS_MODEL` (default `qwen2.5-coder:7b`)

The optional Studio plugin sends selected script source and your prompt to that endpoint. If you configure a non-local URL, that code leaves your machine.

## Optional Roblox Studio plugin

Enable **Allow HTTP Requests** in Studio's Game Settings → Security. Install `plugin/Jarvis.lua` using Studio's Plugins → Plugins Folder, then restart Studio. Select exactly one Script, LocalScript, or ModuleScript, open Jarvis from the Plugins toolbar, inspect the source, generate a preview, and apply only after reviewing it. The plugin uses full-source replacement; back up or version your place first.

## 3D workstation

Open `modeler/index.html` in a browser to arrange editable primitives and export `jarvis-model.glb`. Import the GLB with Studio's 3D Importer and configure collision/rigging there. The workstation uses Three.js from a CDN, so it needs an internet connection to load that library. It is a primitive-based blockout tool; it does not yet include sculpting, UV editing, or a full CAD workflow.

## Safety and privacy

The companion binds to `127.0.0.1` by default and rejects non-loopback requests. Keep it on loopback; do not expose its port to your network. Mouse and keyboard control require macOS permissions, and Jarvis cannot grant or bypass them. A click or key can submit or change things in the foreground app. Do not type passwords, private information, or consequential content with the prototype.

## Project map

```text
companion/server.py     Local model bridge and Mac input actions
companion/index.html    Desktop control panel, action preview, and screenshot view
plugin/Jarvis.lua       Optional Roblox Studio script preview/apply plugin
modeler/index.html      Procedural primitive modeling and GLB export
```

## Current limitations

- No Roblox Studio instance was connected while the plugin was built, so it has not been exercised in a live place.
- Desktop input is macOS-only and uses manually chosen actions and coordinates. It does not visually plan or play games autonomously.
- Response time depends on the action and machine. Native pointer/key actions are local; AI generation needs model inference and is not instant.
- Blood is in pre-alpha and is not the model or the speed engine for this project. The desktop input path uses Python's OS automation library.

## License

MIT. See [LICENSE](LICENSE).
