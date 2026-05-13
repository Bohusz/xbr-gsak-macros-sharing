# Copilot Instructions – GSAK Makra

## Project overview

A **Windows PowerShell static-site generator** for sharing GSAK geocaching macros.
`generate.ps1` reads local macro files, copies assets, and emits a self-contained `dist/` folder
that is uploaded as-is to a PHP shared hosting (no server-side runtime needed on the host).

## Running the generator

```powershell
powershell -ExecutionPolicy Bypass -File generate.ps1
```

This is the only "build" command. There are no tests, linters, or package managers.

Output is written to `dist/` (wiped and recreated on every run).

## Architecture

```
generate.ps1          ← single source file; reads config, copies assets, writes dist/
PRD.md                ← product requirements document
dist/                 ← generated output (not committed; upload to hosting)
  index.html
  photo.jpg
  macros/*.gsk
```

All HTML and CSS live **inline inside `generate.ps1`** as a PowerShell here-string (`@"…"@`).
There is no separate template file.

## Key conventions

- **Configuration block at the top of `generate.ps1`** — all user-specific paths and strings
  (`$MacrosDir`, `$PhotoSrc`, `$AuthorName`, `$PageTitle`, `$Description`) are declared there.
  Change only those variables, never hardcode values elsewhere in the script.

- **Macro filter:** only files whose names match `^(XBR_|BR_)` are included.
  Source folder: `C:\Users\roztocil\AppData\Roaming\gsak\Macros`

- **File encoding:** `generate.ps1` must be saved as **UTF-8 with BOM**.
  PowerShell 5 (the target runtime) reads scripts as the system code page (CP1250 on this machine)
  unless a BOM is present. After editing with a tool that saves UTF-8 without BOM, re-encode:
  ```powershell
  $c = [IO.File]::ReadAllText("generate.ps1", [Text.Encoding]::UTF8)
  [IO.File]::WriteAllText("generate.ps1", $c, (New-Object Text.UTF8Encoding $true))
  ```

- **Output encoding:** `Set-Content … -Encoding UTF8` (PS5) writes UTF-8 **with** BOM —
  that is intentional so browsers render Czech characters correctly.

- **No external dependencies** — the generated page must work without CDN or JS frameworks.
  Keep all CSS inline in the `<style>` block inside the here-string.

- **PS5 compatibility** — avoid PowerShell 7-only syntax (`&&`, `??`, `??=`, `?.`, `?[]`).
