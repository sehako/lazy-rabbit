# lazy-rabbit

[한국어 문서 (Korean)](README.md)

A starting point for projects developed with Codex and Claude Code. This repository contains agent instructions, reusable skills, and tool settings. It does not yet include application code or a build system.

## Purpose

Use this scaffold to start coding with AI agents without setting up project instructions, skills, and tool permissions from scratch each time. Clone it for a new project, connect the clone to your own remote repository, and adapt the included configuration to your needs.

These READMEs explain the scaffold itself. After setup, delete them or replace them with documentation for your new project.

## Getting started

1. Clone this repository into a directory for your new project:

   ```sh
   git clone https://github.com/sehako/lazy-rabbit.git my-project
   cd my-project
   ```

2. Create an empty remote repository for your project, then replace `origin`. Substitute your repository URL for the example below:

   ```sh
   git remote set-url origin https://github.com/YOUR_ACCOUNT/YOUR_REPOSITORY.git
   git remote -v
   ```

   This changes the remote destination and preserves the scaffold's Git history. It does not push any files.

3. Read [AGENTS.md](AGENTS.md) for the project guidelines and [CLAUDE.md](CLAUDE.md) for the Claude instructions.
4. Install the `lazy-rabbit` plugin, then start code work with `/lazy-rabbit:butler` in Claude Code or the `lazy-rabbit:butler` skill in Codex. On first use, approve personal settings and choose where to store documents. If the profile is missing, approve its creation by `write-profile`. See [Code work workflow](#code-work-workflow) for the full flow.
5. Adapt the instructions and permissions to your project. Delete `README.md` and `README.en.md`, or replace their contents with your project's documentation. Then add your application code and commit and push to your new repository when ready.

## Install as a plugin

Thirteen workflow skills, three Herdr skills, and one setup skill are distributed as the `lazy-rabbit` plugin. Install it into your tool instead of copying skills into each project.

Claude Code:

```sh
/plugin marketplace add sehako/lazy-rabbit
/plugin install lazy-rabbit@lazy-rabbit-market
```

Codex:

```sh
codex plugin marketplace add sehako/lazy-rabbit
```

Then install `lazy-rabbit` from `/plugin` (Claude Code) or `/plugins` (Codex). In both Claude Code and Codex, installed skills carry the plugin name prefix, such as `lazy-rabbit:butler`; in Claude Code you invoke it as `/lazy-rabbit:butler`.

- Permission rules (`git switch`, `git config branch.*`, `git push`, `gh pr create`, and so on) are not distributed by plugins. Merge this repository's settings into the target project's `.claude/settings.json` and `.codex/rules/` yourself.

## Repository contents

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | Project instructions and communication guidelines for agents |
| `CLAUDE.md` | Project instructions for Claude Code |
| `skills/` | Thirteen workflow skills, three Herdr skills, and `setup-agent-environment`, distributed as a plugin |
| `.claude-plugin/` | Claude Code plugin manifest and marketplace |
| `plugin.json` | Codex plugin manifest |
| `.agents/plugins/marketplace.json` | Codex marketplace |
| `.claude/settings.json` | Git and GitHub command permissions |
| `.claude/output-styles/` | Claude communication style instructions |
| `.codex/rules/project.rules` | Codex approval rules for selected Git and GitHub commands |
| `skills-lock.json` | Source and hash metadata for external skills recorded by the installer. It is empty because no external skills are included. |

## Included workflows

### Personal settings and documents

On first setup, `setup-agent-environment` asks where to keep documents and confirms the path. It recommends internal storage if Git tracks `docs/`. All worktrees reuse the choice in `.lazy-rabbit/config.json`.

- **Internal** uses a project-relative `docsDir`. The profile is committed on the current branch. Approved specs are committed on the feature branch and reviewed with code in the same PR.
- **External** uses `docsLink` instead of `docsDir` to store the symlink name. Existing settings keep working. Setup asks for a different name if the path is taken. All worktrees share a separate Git repository outside the code worktrees.

In this internal example, the profile is at `docs/workflow.md`.

```json
{
  "docsDir": "docs",
  "finishMode": "pr",
  "mergeMethod": "squash"
}
```

- All worktrees share the Git-excluded `.lazy-rabbit` settings. External setup also excludes the selected link (default `/docs`) via `.git/info/exclude`. `create-worktree` links both paths to their counterparts in the primary worktree. Run `butler` in an existing worktree to add a missing link. Access to the external target may require permission. The plugin never pushes the docs repository. Back it up separately.
- When upgrading, install the plugin under its new name. Add `/.lazy-rabbit` to `.git/info/exclude` before renaming the previous private settings directory in the primary worktree to `.lazy-rabbit`. Do not overwrite existing settings. Keep the external docs repository and its link in place. Run `butler` in each existing worktree to link the renamed settings directory.
- Use paths relative to the documentation root in either mode. Default directories are `specs/`, `mockups/` and `data-structures/`.
- Code branches record the approval SHA in `branch.<branch>.specCommit`. Implementation and review read that revision until reapproval, which includes changes to referenced documents. In external mode, merging or closing a PR leaves approved designs on docs `main`. Revise abandoned designs manually.

### Code work workflow

Code requests are split into feature (feat), bug fix (fix), and refactor, and you step in only where a person can judge: spec approval, decision questions, and PR review. The agent owns implementation details, and no further human-read documents are produced after the spec.

```text
butler (settings → profile → classification)
├─ feat      write-spec (approval) → create-worktree → [new session] do-feat
├─ fix       confirm request and goal → create-worktree → [new session] do-fix
└─ refactor  confirm request and goal → create-worktree → [new session] do-refactor
Every path ends the same way: write-comments → check-diff → fix commits → deliver-work
```

- feat also covers changes to existing features and refactors that need a spec change. Its target is one independent implementation unit (one backend API, one frontend screen, or one batch step). `feat-ticket` splits multi-unit feature requests and advises in chat.
- `create-worktree` commits approved feature documents in the selected location and creates a code branch and worktree. Fixes and refactors only need a code worktree. butler checks the new worktree’s setup and leaves a recommended prompt with what was agreed, and you start a new session at that path, invoke a `do-*` skill yourself, and paste the recommended prompt.
- If linking settings or recording branch settings fails, give butler the failure report to verify the worktree and approval, then restore only missing settings.
- Project-specific information (what counts as one independent feature per target, required spec items, documents to read, verification commands, and common principles) lives in `workflow.md`, which the skills read.
- The workflow follows `.lazy-rabbit/config.json`: `pr` (default), `local-merge`, or `pr-merge`.

| Skill | What it does | Invoked by |
| --- | --- | --- |
| `butler` | Judges the target and type of a request and points to the next skill. | You |
| `write-profile` | Creates or updates `workflow.md`. | butler (after approval) or you |
| `write-spec` | Writes or edits the spec for one independent unit, without implementation details. | butler or you |
| `write-mockup` | Builds a mockup HTML before the spec without asking when the screen changes, and reports the behaviors and states it assumed. | write-spec |
| `feat-ticket` | Splits a large request into independent units and advises in chat. | butler |
| `create-worktree` | Commits approved feature documents in the selected location and creates the code worktree. | butler (after spec approval or goal confirmation) |
| `do-feat`, `do-fix`, `do-refactor` | Implement. | You (in the worktree session) |
| `write-comments` | Cleans comments on changed functions so they state only the behavior each function is responsible for. Removes only the comments inside functions that this branch added and keeps the ones that were already there. | do-* |
| `check-diff` | Uses subagents to check spec conformance and unnecessary changes. | do-* |
| `deliver-work` | Delivers changes according to the configured mode. | do-* |
| `write-pr` | Pushes and opens the pull request. | deliver-work or you |
| `setup-agent-environment` | Sets up personal settings and document storage, then installs AGENTS.md, CLAUDE.md, the attention-kind output style, and the permission rules (Claude Code, Codex), confirming each item. | butler (after approval) or you |

The skills only you invoke (`butler`, `do-*`, `herdr-*`) are kept from being invoked by the agent on its own through `disable-model-invocation` in Claude Code and `allow_implicit_invocation: false` in Codex.

### Herdr

Inside Herdr, invoke a skill directly with a task or shell command. The calling agent only creates the destination and hands off the request. The new pane runs the task in the current directory by default and receives focus.

- `$herdr-pane Run Codex and review README.md` starts Codex in the new pane and sends the review request.
- `$herdr-workspace Investigate the failing tests` starts a fresh instance of the calling agent when none is specified.
- `/lazy-rabbit:herdr-tab npm test` runs the command directly in a new tab.

| Skill | Where the task runs |
| --- | --- |
| `herdr-workspace` | First pane of a new workspace |
| `herdr-tab` | First pane of a new tab in the current workspace |
| `herdr-pane` | New pane to the right of the calling pane, or below it on request |

### Permissions

The Codex rules and Claude settings preapprove staging, commits, branch switches, worktree creation, origin pushes, and PR creation and viewing. The Claude settings also preapprove `git config branch.*` for recording the base branch and approved feature revision. Force pushes, delete pushes, and pushes to `main` or `master` remain prohibited; PR merges are prohibited in the default `pr` mode. Codex does not preapprove `git config --local`: prefix rules cannot limit it to `branch.*` keys, and allowing all of it would let settings such as `core.fsmonitor` or aliases run arbitrary commands. Recording branch settings may require approval. Prefix rules check standard command forms but cannot block every option order or refspec. Skills must also check push arguments and destinations. These rules are not a security boundary.

`setup-agent-environment` also installs `.codex/config.toml` with `workspace-write`, `on-request`, and `network_access = true`. Project file operations and network-dependent commands run without repeated approval. Protected `.git`, `.agents`, and `.codex` paths and files outside the workspace may still require approval. Start a new session in each worktree. Existing approved installation scope does not require another confirmation. Settings apply to new sessions and remain subject to runtime overrides and managed policy. See the [official approval documentation](https://learn.chatgpt.com/docs/agent-approvals-security).

## Conventions

- Write user-facing project documentation in Korean unless another language is explicitly requested. The default README is in Korean; `README.en.md` provides the English translation.
- Use a single-line Conventional Commit subject: `type(scope): description`, with a concise Korean description and no body.
- Keep changes focused on the requested work and verify results before reporting completion.

Example commit message:

```text
chore(scaffold): 에이전트 작업 지침과 스킬 및 개발 환경 설정 추가
```

## Role models

The main session starts with Codex `codex -m gpt-6.1-sol` or Claude Code `claude --model sonnet`. Design and independent review are delegated to Astra or Opus, while the main session handles implementation, tests, fixes, and PRs. The main model is never switched automatically.

Claude uses the plugin's planner and reviewer. For Codex, install the two role templates into the project's `.codex/agents/` with `setup-agent-environment`, then start a new session. Change models in the role definitions.

Design skills delegate to the planner even when called directly. The main session relays questions and approvals. check-diff runs two reviewers for the spec and slop axes and checks again after fixes. If a role or its assigned model is unavailable, the main session explains why and asks once per session whether to run it with the main model instead. If approved, a new-context agent inheriting the main model runs with the same role instructions, and the step's report records the role, the cause, and the inherited model. Fallbacks in the session that creates the PR (do-*) are also recorded in the PR's verification section. If declined, the step stops and reports. Check the actual model in the run output.

`setup-agent-environment` creates `.lazy-rabbit/config.json` and confirms permissions for the selected mode. `mergeMethod` supports `squash` (default) and `merge`. Existing deny rules require approval before removal. Auto-merge scheduling is reported separately from completed merging.
