# Local Extensions

Put machine-specific or private Neovim customizations in `lua/tsp/local/`.

The core config loads this layer with:

```lua
pcall(require, "tsp.local")
```

Use it for:

- local binaries
- private API keys or automation
- personal AI helpers
- host-specific keymaps or commands

The core config must continue to boot cleanly if this directory is absent or empty.
