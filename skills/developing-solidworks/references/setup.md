# Setting up the SolidWorks API documentation

This Codex port of `developing-solidworks` contains only the core `SKILL.md`. The original
skill bundles a large generated API reference across these folders:

- `types/`     — one folder per interface, e.g. `types/IModelDoc2/CreateArc2.md`
- `enums/`     — one folder per enum (`_overview.md` + one file per value)
- `docs/`      — programming guide / best practices
- `examples/`  — proven C# implementations
- `learnings/` — documented solutions to common problems

claudskills.com serves only `SKILL.md`, so those folders are not included here. The grep-driven
workflow in `SKILL.md` depends on them. Populate them with one of these approaches:

## Option A — Copy from the original skill source
If you have the original skill (e.g. from the author's repo or a Claude Code install at
`~/.claude/skills/developing-solidworks/`), copy those five folders into this skill directory:

```
%USERPROFILE%\.codex\skills\developing-solidworks\
```

## Option B — Re-run the doc scraper
The original skill provides a `/download-solidworks-docs` slash command backed by a scraper
(`scripts/find_api_redist.py` + a documentation downloader). Run it in the original environment,
then copy the resulting `types/`, `enums/`, `docs/`, `examples/`, `learnings/` folders here.

## Option C — Use SolidWorks API Help directly (no local docs)
Until the folders exist, resolve signatures from:
- Official SolidWorks API Help: https://help.solidworks.com/
- The `SolidWorks.Interop.*` assembly type libraries (add as COM/assembly references in the
  `.csproj`; locate via the SolidWorks install path, e.g.
  `C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\SolidWorks.Interop.*.dll`).

## SDK reference location (Codex note)
The SolidWorks SDK targets .NET Framework. Find the `SolidWorks.Interop.*` assemblies from the
SolidWorks installation directory or a referenced SDK/NuGet package, and add the appropriate
`<Reference>`/COM entries to the `.csproj`. This replaces the original
`scripts/find_api_redist.py` helper.
