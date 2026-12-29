# Working on Chroma

Chroma is a privacy-first native macOS palette studio. Read the relevant code, [README](README.md) and [architecture](Documentation/Architecture.md) before editing. Check the working tree, preserve unrelated changes and make the smallest coherent change. Do not commit, push, publish or deploy unless asked.

## Gitflow and worktrees

- **Never merge into or push to `main` without the user's explicit approval for that specific action and set of changes.** This includes local merges, pull request merges, auto-merge and force pushes. Approval for a merge does not authorize a separate push.
- Reserve `main` for releases. Use `development` for integration. Start `feature/<name>` branches from `development` and target `development` for pull requests.
- Start `release/<version>` from `development` and `hotfix/<name>` from `main`. After an approved merge into `main`, bring the release or hotfix changes back into `development`.
- Prefer a separate Git worktree for each independent task, especially when working in parallel. Check `git worktree list` and `git status` before starting to avoid disturbing existing work.

## Boundaries

- Compose dependencies in `Chroma/App`. Keep SwiftUI, user interaction and main-actor workflow state in `Chroma/Studio`.
- Keep deterministic calculations and validated value types in `Packages/ChromaCore`. No UI, persistence, network or model SDKs there.
- Keep providers and SDK-specific mapping in `Packages/ChromaIntelligence`. It may import Core. Validate model output and respect cancellation. Never silently transmit or log prompts, store keys in code or use fake inference in production.
- Use Swift 6, explicit initializer injection and the project swift-format configuration. Justify new dependencies. Prefer small value types and structured concurrency.

## Validation

Add or update meaningful Swift Testing cases with behavior changes. Use package Tests directories and `ChromaTests`. Keep tests independent of real inference, networking and credentials.

Run the relevant local checks automatically after code changes. Unless the user directs otherwise, run package tests, Xcode unit and UI tests, aggregate checks and reruns without asking for approval.

- For changes scoped to one target, run the matching suite with `./Scripts/test.sh core`, `./Scripts/test.sh intelligence` or `./Scripts/test.sh app`. For changes that affect multiple targets, run the full `./Scripts/check.sh`.
- Build the app with `./Scripts/build.sh`. If tests cannot run in the current environment or the user requests a compile-only check, use `./Scripts/check.sh --build-only` and report which tests did not run.

Before handing off, review the complete change, update affected docs and run relevant authorized checks. Never disable checks or bypass failures. Report actual commands, results, assumptions, limitations and blockers. Never claim success for unexecuted checks.

## pstack workflow (optional)

- Use `$poteto-mode` when explicitly requested for substantial engineering work. Apply the project boundaries and validation above even when a pstack playbook suggests a different workflow.
- For pstack workflows in this repository, use [`.agents/pstack-models.md`](.agents/pstack-models.md) as the settings file in place of the home-directory path named by the skills. Apply its role settings when delegation is explicitly requested. When running `$setup-pstack` for Chroma, read and update that same repository file. Use the current Codex model for work done directly in the session.
- Keep parallel work scoped and independent. Do not delegate, commit, push, change global agent settings or start long-running automation unless requested. Keep the existing build and test scripts authoritative.

Use `gh` for all GitHub access. Use the `cf` CLI for Cloudflare unless the project has a Wrangler configuration file.
