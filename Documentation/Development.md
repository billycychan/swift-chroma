# Development guide

Start with [Build from source](../README.md#build-from-source).

## Source layout

- `Chroma/App` composes dependencies. `Chroma/Studio` owns the window content and workflow.
- `Chroma/Library`, `Chroma/Import` and `Chroma/Export` contain the local storage and file workflows.
- `Packages/ChromaCore` contains the standalone color engine.
- `Packages/ChromaIntelligence` contains the provider contract and Apple implementation.
- `ChromaTests` covers the app. Each package owns its tests.

See the [architecture](Architecture.md) and [historical SwiftUI review](SwiftUIReview.md) for implementation details.

## Validate

| Command | Scope |
| --- | --- |
| `./Scripts/build.sh` | Build the Debug app |
| `./Scripts/check.sh --build-only` | Lint and compile the app, packages and test targets without executing tests |
| `./Scripts/test.sh core` | Run deterministic color tests |
| `./Scripts/test.sh intelligence` | Run adapter mapping and availability tests |
| `./Scripts/test.sh app` | Run studio orchestration tests |
| `./Scripts/check.sh` | Lint, build and run all three suites |
| `./Scripts/build-design-package.sh` | Compile both exports in a separate client for macOS and iOS |
| `./Scripts/archive.sh` | Create a [local archive](Release.md#local-archive) |

Scripts locate the root from their own paths. The same full check can run on a macOS CI runner with Xcode selected and a GUI session for the hosted app tests. No model access is needed. See [AGENTS.md](../AGENTS.md#validation) for how agents select and run checks.

## Optional Codex workflow with pstack

Run `./Scripts/setup-pstack.sh` to download pstack with `gh` and copy its skills into this repository’s `.agents/skills/` directory. Pass an absolute path to a local pstack checkout to install from that checkout. The script preserves identical installations and stops if an existing skill differs.

Invoke `$poteto-mode` for substantial work. Chroma uses `gpt-6.2-sol` with high reasoning for delegated pstack roles. Use `$setup-pstack` in this repository to update [Chroma’s model settings](../.agents/pstack-models.md). The [project workflow rules](../AGENTS.md#pstack-workflow-optional) apply to delegation and verification.
