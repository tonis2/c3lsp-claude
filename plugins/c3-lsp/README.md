# c3-lsp

C3 language server for Claude Code, backed by [tonis2/lsp](https://github.com/tonis2/lsp).

Gives Claude Code's `LSP` tool code intelligence across `.c3` and `.c3i` files —
including `.c3l` library dependencies and the C3 standard library.

## Supported extensions

`.c3`, `.c3i`

## Install

The plugin launches the server by bare name, so `c3-lsp` must be on your `PATH`.

**macOS / Linux** (also works in Git Bash and WSL on Windows):

```bash
sh plugins/c3-lsp/install.sh
```

Override the destination with `INSTALL_DIR=/usr/local/bin` or pin a release with
`VERSION=v0.2.2`.

**Windows** (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File plugins\c3-lsp\install.ps1
```

Accepts `-InstallDir <dir>` and `-Version v0.2.2`, and adds the install
directory to your user `PATH` if it isn't already there.

Both scripts download the right binary for your platform from the
[latest release](https://github.com/tonis2/lsp/releases) and install it to
`~/.local/bin` as `c3-lsp`; on macOS the quarantine flag is cleared too.

To install by hand instead: download the `c3-lsp-<os>-<arch>.zip` asset, unzip it,
rename the `lsp` binary to `c3-lsp`, and put it somewhere on your `PATH`.

Verify:

```bash
c3-lsp --version
```

## Enable

```
/plugin marketplace add tonis2/c3lsp-claude
/plugin install c3-lsp@c3lsp-claude
/reload-plugins
```

## What works

| Operation | Supported |
|---|---|
| `goToDefinition` | yes — resolves into `.c3l` dependencies |
| `hover` | yes — returns full signatures |
| `documentSymbol` | yes |
| `findReferences` | yes, with caveats (see below) |
| `workspaceSymbol` | **no** — server returns `Method not found` |
| `goToImplementation` | **no** |
| call hierarchy | **no** |

Known issues in server v0.2.2: `findReferences` reports each in-file hit twice,
and matches by name across the whole workspace rather than by resolved symbol,
so it can return hits from files outside the build.

## Compiler discovery

The server locates `c3c` and the standard library via `PATH`. If `c3c` is not on
your `PATH`, add `args` to `.lsp.json`:

```json
"args": [
  "--compiler-path=/path/to/c3c",
  "--stdlib-path=/path/to/c3/lib/std"
]
```

`--diagnostics-delay=<ms>` is also accepted if the server feels too eager.

## Troubleshooting

`No LSP server available for file type: .c3` means the plugin isn't loaded —
run `/reload-plugins` and check that it reports at least one plugin LSP server.
If it loads but nothing resolves, confirm `c3-lsp --version` works in the same
shell you launch Claude Code from.
