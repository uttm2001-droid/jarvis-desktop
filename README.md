# Jarvis for Roblox Studio and your Mac

Jarvis is a local-first assistant starter project. It combines a Roblox Studio plugin, a local model bridge, a procedural 3D workstation, and an opt-in macOS desktop-control prototype.

## What works in this first version

- **Roblox Studio plugin:** inspect selected Luau scripts, ask a local model for a complete replacement, review the proposed source, then apply it yourself.
- **Local AI:** talks to an Ollama-compatible local server. No paid cloud model API is required. The model name and server URL are configurable.
- **3D workstation:** create a blockout from editable box, cylinder, and sphere primitives in a browser and export a GLB for Roblox Studio's 3D importer.
- **Mac controls:** the companion exposes a small allowlist of actions (open an app, type text, press a key, take a screenshot). Actions are not inferred or run silently: the desktop panel shows a request for you to approve before it executes.

This is a practical starter, not a fully autonomous computer-use agent. It does not read your screen continuously, click arbitrary coordinates, or operate in the background. The computer-control endpoint binds to loopback only. You must grant macOS Accessibility permission to the Python process for keyboard and app actions; screenshot capture may require Screen Recording permission. Jarvis does not change those permissions for you.

## Requirements

- macOS 13 or later for the desktop-control prototype.
- Python 3.10+ for the local bridge.
- Ollama installed locally, or another service that implements Ollama's `/api/generate` shape. Ollama is optional for testing the UI and desktop actions.
- Roblox Studio for the plugin. The plugin needs Studio's **Allow HTTP Requests** setting enabled to contact `127.0.0.1`.
- A modern browser for the modeler.

### Local model hardware

A small quantized 7B/8B model is a reasonable starting point on a machine with 16 GB of unified/system memory; 32 GB gives more room for larger models and context. Larger 14B+ models generally need more memory and run more slowly, especially on CPU. Exact speed and quality depend on the model, quantization, context size, and hardware. Jarvis makes no claim that a local model beats Claude Opus 5.6.

## Quick start

1. Install Ollama from its official site and pull a code model that fits your machine, for example `qwen2.5-coder:7b`.
2. In a terminal, from this repo, run:

   ```sh
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r companion/requirements.txt
   python companion/server.py
   ```

3. Open `http://127.0.0.1:8765/` to use the desktop control panel. Keep the server running while using the Studio plugin.
4. In Roblox Studio, enable **Allow HTTP Requests** in Game Settings → Security.
5. Install `plugin/Jarvis.lua` using Studio's Plugins → Plugins Folder, then restart Studio. Select exactly one Script, LocalScript, or ModuleScript and open Jarvis from the Plugins toolbar.
6. Open `modeler/index.html` in a browser to build and export a GLB.

## Desktop control permissions and safety

The desktop panel starts in preview mode. It displays the selected action and arguments before running it. App launch, typing, and key presses require a separate **Approve and run** click. The bridge only accepts the action names listed in the panel. It is not a remote access service: it listens on `127.0.0.1` and rejects requests from other hosts. Do not expose the port to your network.

macOS may ask you to allow Terminal (or the Python host app) under System Settings → Privacy & Security → Accessibility. Grant that only if you want keyboard and app actions. Screen capture has a separate Screen Recording permission. Without those permissions the API will return an error; Jarvis does not bypass the OS prompt.

Do not use the typing action to submit passwords, payment details, messages, or other sensitive or consequential content. The panel is a local prototype, not an operating-system security boundary.

## Plugin behavior

Jarvis only reads scripts you select and only changes a script after you press **Apply preview**. Each model request contains the selected source and your prompt and stays on the local Ollama endpoint by default. Set `JARVIS_MODEL` and `OLLAMA_URL` before starting the companion to choose the model and server. If you send code to a non-local endpoint, that code leaves your machine.

The first version uses full-source replacement to keep the preview easy to inspect. Back up or version your place before applying generated changes. Review code before applying it.

## Modeler behavior

The modeler uses Three.js from a CDN and exports `.glb` files using the Three.js GLTF exporter. The GLB is a mesh asset; import it into Studio with the 3D Importer and configure collision/rigging there. The workstation does not yet support sculpting, materials, UV editing, or a full CAD workflow.

## Configuration

Environment variables:

- `JARVIS_HOST` (default `127.0.0.1`; keep it loopback-only)
- `JARVIS_PORT` (default `8765`)
- `OLLAMA_URL` (default `http://127.0.0.1:11434`)
- `JARVIS_MODEL` (default `qwen2.5-coder:7b`)

## Project map

```text
plugin/Jarvis.lua       Roblox Studio dock widget and source preview/apply
companion/server.py     Local Ollama bridge and explicit desktop action API
companion/index.html    Desktop control panel with action preview and approval
modeler/index.html      Procedural primitive modeling and GLB export
```

## Current limitations

- No Roblox Studio instance was connected while this starter was built, so the plugin has not been installed or exercised in a live place yet.
- Desktop controls support macOS only and need OS permissions. Actions are user-selected and separately approved; there is no general-purpose autonomous agent loop.
- The modeler is a primitive-based blockout tool. Future work could add templates, materials, richer geometry tools, and direct Studio handoff.
- The local model can return incorrect code. Preview and review every change.

## License

MIT. See [LICENSE](LICENSE).
