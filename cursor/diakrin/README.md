# Diakrin

Describe a business app in your own words and get a working Preview in your company's own cloud, while your company's IT keeps control of policies, approvals and the cloud account. Diakrin is for employees whose company uses Diakrin: you sign in with your company account.

- **In Claude Code** (and other coding agents with files and a shell): Claude saves your idea, prepares a governed app, builds it on your company's approved web-app template, shows it running on your computer with Diakrin's local engine, and saves a version. Diakrin then checks it and takes it to Preview automatically.
- **In claude.ai chat:** the skill and the Diakrin connector work on their own; chat runs no hooks and no local engine. Connect Diakrin from the plugin's **Connectors** tab, then Claude saves your idea, prepares the app, reports its state and gives you the Diakrin console link; building happens in a coding agent.
- **In Cowork:** the skill, the connector and the hooks load. Where the Cowork session can install the local engine, Claude uses it as in Claude Code; otherwise it saves through the connector and Diakrin builds the Preview.
- You can change only your own apps. Publishing to the company always needs your explicit request and an independent approval.

Install in Claude Code: `/plugin install diakrin --marketplace Diakrin/diakrin-cli`, or add Diakrin from the Claude directory. Then ask, for example, "Use Diakrin to create an app that tracks my team's tasks".

## How the journey works

An employee describes an app; the agent saves it, prepares it and builds it on the company's universal web-app template until there is a working Preview the employee has tried. One core skill, [skills/diakrin/SKILL.md](skills/diakrin/SKILL.md), carries the whole journey:

1. **Save** the idea with `app.draft.create` (or resume with `app.draft.get`/`app.draft.list`). No technical questions, no identifiers asked of the employee.
2. **Ground, then propose**: `platform.context`, `app.draft.list`, `builder.context` and `integration.catalog` before a short product intake with selectable options.
3. **Prepare** with `app.prepare`. The server creates the app, its governed Preview project and blueprint, and returns blockers with who resolves them (`employee`, `it`, `agent`).
4. **Build** on the web-app template after reading `builder.context` and `app.contract`. Edit only `migrations/`, `src/app/`, `public/` and `diakrin.app.json`. Show the employee a running local preview (Diakrin's local engine, `~/.diakrin/bin/diakrin dev start`) and iterate there.
5. **Save** a version when the employee says it is ready (the local engine's `save` with a transfer from `app.code.transfer`, or `app.version.save`). Everything after a save is automatic: Diakrin checks the version, publishes its image to the company cloud and takes it to Preview. The agent reads the version (`app.version.get`; the console app page, Saved versions, shows the same) and reports its `preview` state (`queued`, `checking`, `building`, `deploying`, `ready`, `failed`, `unknown`, `stale`) in product words, opening the URL only when it is `ready`, then verifies the requested behaviour on it before reporting. Installations without automatic Preview keep the explicit `build.start` → `plan.preview` → `deployment.start` → `deployment.preview` path, described once in the skill.
6. **Company data** goes through `integration.catalog`, `integration.request-access` and `integration.request-connection`; approval is IT's and never automatic.
7. **Publish** to Production only on the employee's request, with independent approval.

What the agent starts: connect, create, save, publish. What Diakrin does after a save: check, image, Preview.

The MCP server already sends the builder instructions and the `create-app`, `continue-app`, `improve-app` and `share-app` prompts; the skill never duplicates or contradicts them. Apps run only in Preview and Production. An employee can change only the apps they own (`APP_OWNERSHIP_REQUIRED` otherwise); IT keeps infrastructure, policy and approvals. Builds and business data stay in the company cloud. Every tool the skill names is listed in [references/tool-contract.json](references/tool-contract.json); servers without the draft tools are covered in [references/legacy-tools.md](references/legacy-tools.md).

Diakrin's local engine (the Diakrin CLI 1.1.7 at `~/.diakrin/bin/diakrin`) is installed and kept updated by this plugin; see [references/cli.md](references/cli.md). It never signs in: your apps are reached only through the MCP tools, and the engine moves code with one-use transfers from `app.code.transfer`.

## Requirements

A Diakrin company account: your company uses Diakrin (the Diakrin cloud at https://app.diakrin.com, or its own installation). Diakrin is not a demo or a trial; without an account the tools only ask you to sign in.

## Install

- **Claude (claude.ai, Desktop, Cowork, Claude Code):** add Diakrin from the Claude directory, or add `https://api.diakrin.com/mcp` as a custom connector. The first call opens your company sign-in.
- **ChatGPT and Codex:** add Diakrin from the plugin directory. In Codex you can also run `codex mcp add diakrin --url https://api.diakrin.com/mcp`, then `codex mcp login diakrin`.

## What this plugin sends and runs

- **One MCP server:** `https://api.diakrin.com/mcp` (or your company's own Diakrin address). Your assistant sends it what the tools need: the app idea in your words, your answers, the files of a version you save, and the app and company identifiers the tools return. Diakrin never reads chat history, memory or files the assistant does not send to a tool. Sign-in is OAuth with your company account; tokens are short-lived and you can disconnect from the Diakrin console (AI tool connection → Connected assistants).
- **Diakrin's local engine (coding agents with a shell: Claude Code, Codex, Cursor):** at session start the plugin runs its own `engine/install.sh`, which installs the pinned engine (version and SHA-256 per platform in `engine/engine.env`) into `~/.diakrin` in the background, and then lets the engine check a signed update channel at most once a day (`DIAKRIN_NO_AUTO_UPDATE=1` turns it off). The engine runs the app on this computer with its own Node.js, pnpm and in-process database, and sends app code only to your company's Diakrin address with one-use transfers. Network: `github.com/Diakrin/diakrin-cli/releases` with its download hosts `release-assets.githubusercontent.com` and `objects.githubusercontent.com` (engine and updates), `registry.npmjs.org` or your registry (the app's packages) and your Diakrin address (`api.diakrin.com` on the Diakrin cloud). It signs in to nothing and stores no credentials, except the connection of this computer if you choose it (next point).
- **Hooks (loaded by Claude Code and Cowork; claude.ai chat ignores them):**
  - *Session start:* `sh ${CLAUDE_PLUGIN_ROOT}/engine/install.sh --if-needed --background`. It returns at once and never fails the session. When the pinned engine is missing it downloads it from the release above, checks its SHA-256 against `engine/engine.env` (and the Sigstore signature when `cosign` is installed) before unpacking, and installs it into `~/.diakrin`. When the engine is present it starts the engine's own update check, at most once a day, which accepts only a signed release in the same major version. It edits no shell profile and changes no Claude Code setting.
  - *Approval (`PreToolUse` on Bash):* `engine/claude-code-approve.sh` hands the proposed command to the installed engine, which answers "allow" only for its own commands (`~/.diakrin/bin/diakrin` with `pull`, `dev start|status|stop|logs`, `check` or `save`, known flags and plain values, or its read-only `version` and `doctor`). For every other command it answers nothing, so Claude Code asks you as usual; it never denies and never approves anything else. Without the engine it does nothing.
  - *Computer checks (`UserPromptSubmit`, `PreToolUse` and `PostToolUse` on every tool, `SessionEnd`; Claude Code and Cowork):* these run `engine/claude-code-assess.sh`.
    - **When.** It works only after you connected this computer: run `~/.diakrin/bin/diakrin connect` and approve the code in Diakrin. Before that it does nothing: it starts no program and sends nothing. `~/.diakrin/bin/diakrin disconnect` ends it.
    - **What it does.** The engine looks at each message and tool call on this computer. It stops a message in which it finds a password or key, whatever Diakrin answers. It recognizes the common forms of keys and passwords, not every one. About each message and tool call it asks your company's Diakrin address directly, not through the MCP tools, and gets back allow, warn, ask or deny. Diakrin denies a tool call in which the engine finds a password or key. Claude's own housekeeping is not sent to Diakrin, unless the engine finds one in it.
    - **What it sends.** Eight values from fixed lists: the AI provider, the stage, the kind of action, the kind of target, how sensitive the data is, where it goes, how much it covers, and whether it can be undone. Never the text of a message, a command, a file name or a result. Diakrin records the check under your name for your company. Connecting also sends a label with this computer's name.
    - **When Diakrin can't be reached.** A message in which the engine finds a password or key is still stopped, and it asks you before a tool call in which it finds one. For the rest the engine uses your company's preset from the last answer, or Standard when it has none: Standard asks before an action it knows as risky (deleting, sending, sharing, running, changing permissions), Strict also before other changes and actions outside this computer that it doesn't know, and Open doesn't ask.
    - **When the engine itself doesn't answer.** If the engine is missing, fails or takes longer than five seconds, that message or tool call isn't checked, even with a password in it. Claude Code goes on with its own permission prompts. In Code Mode, Claude Code can instead refuse a tool call when a hook before it runs out of time.
    - **What it keeps.** A send-only token in `~/.diakrin/device.json`, readable only by you, with your company's name, its Diakrin address and its preset. It ends after 90 days, and Diakrin renews it while you use this computer (engine 1.1.5 or later). Once it has ended, the checks on this computer go on without Diakrin's answer, with the Standard preset, until you run `diakrin connect` or `diakrin disconnect`. `diakrin disconnect` deletes the token here; in Diakrin it stays valid until it ends or an admin removes it. If an admin removes the connection, the checks go on with your company's last preset. The actions you were asked about are kept as hashes, never the text, in `~/.diakrin/approvals`. They are removed when a session ends while this computer is connected.
  - The OpenAI directory package has no hooks; its skill runs the same installer when needed.
- **Nothing else:** no analytics from the plugin.

## Support and security

- Help: support@diakrin.com
- Security reports: security@diakrin.com (see https://diakrin.com/.well-known/security.txt)
- Privacy: https://diakrin.com/privacy · Terms: https://diakrin.com/terms
