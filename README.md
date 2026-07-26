# C3 plugins for Claude Code

A [Claude Code](https://claude.com/claude-code) plugin marketplace for the
[C3 programming language](https://c3-lang.org).

## Plugins

| Plugin | Description |
|---|---|
| [`c3-lsp`](plugins/c3-lsp) | C3 language server — go-to-definition, hover, references, document symbols |

## Usage

```
/plugin marketplace add tonis2/c3lsp-claude
/plugin install c3-lsp@c3lsp-claude
/reload-plugins
```

Then install the server binary onto your `PATH`:

```bash
sh plugins/c3-lsp/install.sh          # macOS / Linux / Git Bash / WSL
```

```powershell
powershell -ExecutionPolicy Bypass -File plugins\c3-lsp\install.ps1   # Windows
```

See [plugins/c3-lsp/README.md](plugins/c3-lsp/README.md) for supported operations,
manual installation, and troubleshooting.

## License

Apache-2.0
