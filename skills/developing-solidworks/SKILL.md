---
name: developing-solidworks
description: Writes, modifies, and debugs C# code that interacts with SolidWorks via the SolidWorks SDK / SolidWorks.Interop COM interop. Use for .cs/.csproj work that references SolidWorks or for SolidWorks automation tasks. Do NOT use for general C# or non-SolidWorks CAD work.
metadata:
  short-description: SolidWorks C# API development
---

# Developing SolidWorks C# Code

> Ported from the `developing-solidworks` skill on claudskills.com
> (https://claudskills.com/skills/developing-solidworks/) for use in Codex.
> The core workflow and code patterns below are faithful to the original; Claude-specific
> paths and commands have been adapted to Codex conventions and are noted inline.

## API documentation setup (read first)

The original skill ships with a large generated API reference (thousands of files under
`types/`, `enums/`, `docs/`, `examples/`, `learnings/`). claudskills.com distributes only this
`SKILL.md`, so those directories are **not** included in this Codex port.

To make the grep-driven workflow below functional, populate these folders inside this skill
directory (`~/.codex/skills/developing-solidworks/`):

- `types/`     — API reference, one folder per interface (e.g. `types/IModelDoc2/CreateArc2.md`)
- `enums/`     — enum directories with `_overview.md` plus one file per value
- `docs/`      — programming guide / best practices
- `examples/`  — proven C# implementations
- `learnings/` — documented solutions to common problems

In the original skill these are produced by a `/download-solidworks-docs` slash command (a doc
scraper) or copied from the skill's source repo. Until those folders exist, fall back to the
official SolidWorks API Help (https://help.solidworks.com/) and the `SolidWorks.Interop.*`
assembly type libraries for signatures. See `references/setup.md` for step-by-step options.

If documentation is unavailable and cannot be obtained, state that clearly and proceed with the
official API Help rather than guessing signatures.

## Documentation-First Workflow

**CRITICAL**: Base knowledge of the SolidWorks API is inconsistent. Always consult the
documentation before writing code. You ABSOLUTELY MUST run your code before claiming success.
Don't bother with `dotnet build`; use `dotnet run` immediately after code changes. JUST
COMPILING IS NOT ENOUGH.

### Workflow checklist

Copy and track progress through complex SolidWorks tasks:

```
SolidWorks Development Progress:
- [ ] Step 1: Review API documentation for required methods
- [ ] Step 2: Write code with named parameters
- [ ] Step 3: Add error handling and null checks
- [ ] Step 4: Verify functionality via `dotnet run`
- [ ] Step 5: Add cleanup and resource disposal
```

### Required steps before writing code

1. **Use grep to explore the docs** (paths are relative to this skill folder):
   - API Reference in `./types/` and `./enums/` (method signatures, parameters, enum values)
   - Programming Guide in `./docs/` (best practices, patterns)
   - Code Examples in `./examples/` (proven implementations)
   - Troubleshooting Guide in `./learnings/` (documented solutions to common problems)

2. **Read documentation** for the exact method/enum you intend to use.

3. **Verify approach** against current SDK conventions and the examples.

### Grep use cases (run from this skill folder)

```bash
# Find CreateArc method documentation
grep -r "CreateArc" types/IModelDoc2/

# Get just that method's file
cat types/IModelDoc2/CreateArc2.md

# Get all methods in IModelDoc2
ls types/IModelDoc2/*.md | grep -v "_overview"

# Extract all method signatures
grep "^**Signature**:" types/IModelDoc2/*.md

# Find all members in "Application Interfaces" category
grep -r "category: Application Interfaces" types/

# Find all methods (not properties)
grep -r "kind: method" types/

# Find enum directory
ls enums/ | grep -i "endconditions"

# Read enum overview
cat enums/swEndConditions_e/_overview.md

# Find specific enum value
grep -r "swEndCondBlind" enums/
cat enums/swEndConditions_e/swEndCondBlind.md

# Find enum usage in examples
grep -r "swEndConditions_e" examples/
```

## Troubleshooting Guide

**IMPORTANT**: When encountering errors or unexpected behavior, consult `./learnings/` first.
This directory contains documented solutions to real issues encountered during development,
including problem symptoms, root-cause analysis, working solutions, and best practices. When you
hit a new issue not covered there, document the problem, investigation, and solution in a new
file with appropriate frontmatter.

## SolidWorks-Specific Patterns

### SDK library references

The SolidWorks SDK works with .NET Framework only. In the original skill a
`scripts/find_api_redist.py` helper locates the installed `SolidWorks.Interop.*` assemblies. In
Codex, locate them via the SolidWorks install path (e.g.
`C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\SolidWorks.Interop.*.dll`) or the project's
referenced SDK/NuGet package, then add the appropriate `Reference`/`COM` entries in the
`.csproj`.

### Code quality requirements

**Named parameters** (required for methods with many parameters):

```csharp
// Good - clear what each value represents
IFeature extrudeFeature = swFeatureMgr.FeatureExtrusion3(
    Sd: true,   // Single direction
    Flip: false,
    Dir: false,
    // ...
);

// Avoid - unclear what values mean
IFeature extrudeFeature = swFeatureMgr.FeatureExtrusion3(true, false, false, (int)swEndConditions_e.swEndCondBlind, (int)swEndConditions_e.swEndCondBlind, 0.1, 0, false, false, false, false, 0, 0, false, false, false, false, false, false, true, (int)swStartConditions_e.swStartSketchPlane, 0, false);
```

**Error handling** (the SolidWorks API frequently returns null):

```csharp
IModelDoc2 doc = swApp.ActiveDoc as IModelDoc2;
if (doc == null)
{
    throw new InvalidOperationException("No active document");
}
```

**Return value checks** (many methods return bool for success):

```csharp
bool success = doc.Extension.SelectByID2(
    Name: "Face1",
    Type: "FACE",
    X: 0, Y: 0, Z: 0,
    Append: false,
    Mark: 0,
    Callout: null,
    SelectOption: 0);

if (!success)
{
    throw new Exception("Selection failed");
}
```

**Type casting** (consult documentation for exact return types, cast appropriately):

```csharp
// Enum casting - cast to int for API input, cast from int for readable output
Dir1: (int)swEndConditions_e.swEndCondBlind                          // API parameter
var status = (swSketchCheckFeatureStatus_e)sketch.CheckFeatureUse(); // Return value

// Interface casting - check docs for return type, chain casts as needed
ISketch sketch = (ISketch)((IFeature)doc.SelectionManager.GetSelectedObject6(1, -1)).GetSpecificFeature2();

// Always verify return types in documentation before casting
```

**Run code before claiming success** (you MUST run your new code with `dotnet run` or similar.
Just building it is NOT enough).

### Common patterns

**Part creation** - use `GetUserPreferenceStringValue` to avoid hardcoding template paths:

```csharp
swModel = (ModelDoc2)swApp.NewDocument(
    TemplateName: swApp.GetUserPreferenceStringValue((int)swUserPreferenceStringValue_e.swDefaultTemplatePart),
    PaperSize: 0,
    Width: 0,
    Height: 0);
```

**Document state** - check before operations:

```csharp
if (doc.GetType() != (int)swDocumentTypes_e.swDocPART)
{
    throw new InvalidOperationException("Operation requires part document");
}
```

## Code Verification Checklist

Before delivering code:

```
Code Quality:
- [ ] Consulted API documentation (types/, enums/, docs/, examples/, learnings/)
- [ ] Used latest SDK library references
- [ ] Applied documented API patterns
- [ ] Used named parameters
- [ ] Added null checks and error handling
- [ ] Included SolidWorks-specific comments
- [ ] Handled units correctly
- [ ] Code is complete and runnable
- [ ] Code was validated at least once via `dotnet run` or `dotnet test`
```

## When to Ask for Clarification

- Requested functionality may not be possible with the SolidWorks API
- Multiple significantly different approaches exist
- Task requires a specific SolidWorks version or configuration details
- Documentation is ambiguous or contradictory

## Quick Example: Creating a part with extrusion

1. Consult API documentation for `CreateExtrudeFeatureSolid2` (search in `./types/`).
2. Write code:

```csharp
using SolidWorks.Interop.sldworks;
using SolidWorks.Interop.swconst;

// Get application and create new part
ISldWorks swApp = new SldWorks.SldWorks();
IModelDoc2 doc = swApp.NewDocument(
    TemplateName: swApp.GetUserPreferenceStringValue((int)swUserPreferenceStringValue_e.swDefaultTemplatePart),
    PaperSize: 0,
    Width: 0,
    Height: 0);

if (doc == null) throw new Exception("Failed to create document");

// Create sketch on front plane
doc.Extension.SelectByID2(Name: "Front Plane", Type: "PLANE", X: 0, Y: 0, Z: 0, Append: false, Mark: 0, Callout: null, SelectOption: 0);
doc.SketchManager.InsertSketch(true);
doc.SketchManager.CreateCenterRectangle(0, 0, 0, 0.05, 0.05, 0);
doc.SketchManager.InsertSketch(true);

// Create extrude
doc.Extension.SelectByID2(Name: "Sketch1", Type: "SKETCH", X: 0, Y: 0, Z: 0, Append: false, Mark: 0, Callout: null, SelectOption: 0);
IFeature feature = doc.FeatureManager.FeatureExtrusion2(
    Sd: true,                                          // Single direction
    Flip: false,                                       // Don't flip side to cut
    Dir: false,                                        // Don't flip extrusion direction
    Dir2: (int)swEndConditions_e.swEndCondBlind,       // End condition for direction 2
    Dir1: (int)swEndConditions_e.swEndCondBlind,       // End condition for direction 1
    D1: 0.1,                                           // Depth in meters
    D2: 0,                                             // Depth for direction 2
    Dchk1: false, Dchk2: false,
    Ddir1: false, Ddir2: false,
    Dang1: 0, Dang2: 0,
    Offstatus: false);                                 // Offset from surface

if (feature == null) throw new Exception("Extrusion failed");
```
