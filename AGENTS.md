# Working on Chroma

Chroma is a privacy-first native macOS palette studio. Read the relevant code, [README](README.md) and [architecture](Documentation/Architecture.md) before editing. Check the working tree, preserve unrelated changes and make the smallest coherent change. Do not commit, push, publish or deploy unless asked.

## Boundaries

- Compose dependencies in `Chroma/App`. Keep SwiftUI, user interaction and main-actor workflow state in `Chroma/Studio`.
- Keep deterministic calculations and validated value types in `Packages/ChromaCore`. No UI, persistence, network or model SDKs there.
- Keep providers and SDK-specific mapping in `Packages/ChromaIntelligence`. It may import Core. Validate model output and respect cancellation. Never silently transmit or log prompts, store keys in code or use fake inference in production.
- Use Swift 6, explicit initializer injection and the project swift-format configuration. Justify new dependencies. Prefer small value types and structured concurrency.

## Validation

Add or update meaningful Swift Testing cases with behavior changes. Use package Tests directories and `ChromaTests`. Keep tests independent of real inference, networking and credentials.

**Get explicit user approval immediately before each specific test run**, including Xcode unit or UI tests, package tests and aggregate checks. Earlier approvals do not apply to reruns. Without approval use non-test checks and explicitly report that tests were not run.

- Build the app with `./Scripts/build.sh`. Lint and compile all targets without running tests with `./Scripts/check.sh --build-only`.
- With approval, run `./Scripts/test.sh core`, `./Scripts/test.sh intelligence`, `./Scripts/test.sh app` or the full `./Scripts/check.sh` as appropriate.

Before handing off, review the complete change, update affected docs and run relevant authorized checks. Never disable checks or bypass failures. Report actual commands, results, assumptions, limitations and blockers. Never claim success for unexecuted checks.

## pstack workflow (optional)

- Use `$poteto-mode` when explicitly requested for substantial engineering work. Apply the project boundaries and validation above even when a pstack playbook suggests a different workflow.
- For pstack workflows in this repository, use [`.agents/pstack-models.md`](.agents/pstack-models.md) as the settings file in place of the home-directory path named by the skills. Apply its role settings when delegation is explicitly requested. When running `$setup-pstack` for Chroma, read and update that same repository file. Use the current Codex model for work done directly in the session.
- Keep parallel work scoped and independent. Do not delegate, commit, push, change global agent settings or start long-running automation unless requested. Keep the existing build and test scripts authoritative.

Use `gh` for all GitHub access. Use the `cf` CLI for Cloudflare unless the project has a Wrangler configuration file.
