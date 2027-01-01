# Claude Code - Global Configuration and Skills

This repository provides global instructions and reusable skills for Claude Code.

**Package status: final (stable).** Each skill carries metadata identifying CGC, and `CGC-MANIFEST.json` describes the package and its managed components. Skills are installed in the user's Claude configuration directory and are available across projects.

Skills cover backend, frontend, design systems, databases, DevOps and testing. The Haiku/Sonnet/Opus task split is documented in the [model routing policy](MODEL_ROUTING.md).

Documentation:
- [Polish documentation](README.md)
- [Detailed instructions - PL](INSTRUKCJA.md)
- [Detailed instructions - EN](INSTRUKCJA.en.md)
- [Claude model routing policy](MODEL_ROUTING.md)
- [Operational commands](COMMANDS.md)

## Installation (Linux / WSL)

Requirements: Bash, curl and tar. Node.js, npm and a repository clone are not required.

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

To install a specific tag or commit instead of the current `main`, pass `--ref` to the bootstrap installer:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --ref 'FULL_COMMIT_SHA'
```

You can provide a full commit SHA or an existing tag. The bootstrap script is still fetched from `main`; the parameter selects the repository revision installed from the archive.

The installer downloads the current repository into a temporary directory, displays the proposed changes and requires confirmation before modifying files.

Preview the planned changes without installing:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

## Installation (Windows PowerShell)

Requires Windows PowerShell 5.1 or later.

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

To install a specific tag or commit, fetch the bootstrap script and pass `-Ref`:

```powershell
$source = (irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1) -join "`n"
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Ref 'FULL_COMMIT_SHA'
```

You can provide a full commit SHA or an existing tag. The bootstrap script is still fetched from `main`; the parameter selects the repository revision installed from the archive.

The installer downloads the current repository into a temporary directory, displays the proposed changes and requires confirmation before modifying files.

Preview the planned changes without installing:

```powershell
$source = (irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1) -join "`n"
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## Updating

**Without a local clone (recommended):** run the same one-line installer command again. It downloads the current repository version and updates managed skills.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

**From a local clone:** pull the latest changes, then run the installer.

Linux / WSL:

```bash
cd ~/claude-global-config
git pull --ff-only origin main
./install.sh
```

Windows PowerShell:

```powershell
Set-Location "$HOME\claude-global-config"
git pull --ff-only origin main
.\install.ps1
```

**Audit a local clone:** compares the checked-out files with the installed configuration. It does not pull changes or modify files.

Linux / WSL: `./install.sh --audit`

Windows PowerShell: `./install.ps1 -Audit`

A local-clone audit checks the version already present in that clone. To audit the latest GitHub version without installing it, use the remote installer in audit mode:

```powershell
$source = (Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -UseBasicParsing).Content
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## Using skills in other projects

Installation is global. You do not need to copy the skills directory into individual repositories.

```bash
cd ~/projects/my-project
claude
```

## Configuration directory

The default configuration directory is `~/.claude`. Override it by setting the `CLAUDE_CONFIG_DIR` environment variable.

## Installing from source

Alternatively, clone the repository and run the installer locally.

Linux / WSL:

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh
./install.sh --audit
./install.sh
```

Windows PowerShell:

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
Set-Location "$HOME\claude-global-config"
.\install.ps1 -Audit
.\install.ps1
```

## Uninstallation

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.ps1 | iex
```

The uninstallers remove only manifest-listed skills and agent definitions explicitly marked as managed by CGC. They create a backup, require confirmation and preserve `CLAUDE.md`, unmanaged skills and local agent definitions.

## Available skills

- `cgc-design-system` - reusable design tokens, UI components, templates, visual consistency and role-aware interface patterns;
- `cgc-backend` - PHP backend standards aligned with the project's supported runtime and architecture, HTTP APIs, business logic, validation, authentication, authorization and security;
- `cgc-frontend` - semantic HTML, JavaScript, the existing UI framework, CSS, accessibility, forms and asynchronous browser interactions;
- `cgc-database` - SQL database reviews covering data integrity, queries, indexes, transactions, migrations, locking and concurrency;
- `cgc-devops` - Linux, SSH, networking, DNS, TLS, Docker, CI/CD, deployments, monitoring, backups and infrastructure reliability;
- `cgc-testing` - proportional unit, integration, API, E2E and regression testing without unnecessary test-suite growth;
- `cgc-end-session` - verifies work state, updates `PROJECT_CONTEXT.md`, maintains open tasks and generates a session-resumption prompt;
- `cgc-start-session` - reads `PROJECT_CONTEXT.md`, verifies current project state and identifies or performs the next safe step;
- `cgc-environment-manager` - audits environments, runtime versions, libraries, packages and services;
- `cgc-test-runner` - discovers test configuration and selects and runs relevant tests;
- `cgc-project-environment-provisioning` - technical assessment and controlled project-environment provisioning.

## Specialist agents

The installer also deploys Claude Code subagents to `~/.claude/agents`: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet), and `performance-analyst` (Sonnet). Agent descriptions and instructions are written in English. Each specialist preloads only the skills relevant to its role (the lightweight `technical-advisor` has no mandatory skill preload), and all agents use read-only tools and plan mode. The main session is instructed to proactively delegate matching tasks to the most relevant agent; selection remains heuristic and depends on Claude Code. The installer updates package-managed files while preserving other local agent definitions. See [MODEL_ROUTING.md](MODEL_ROUTING.md) for details.



The main session defaults to Opus. Haiku handles routine operations, Sonnet handles independent reviews and technical analysis, and Opus handles complex decisions and architecture advice. The technical advisor should run on Opus. See [MODEL_ROUTING.md](MODEL_ROUTING.md) for the full policy and escalation rules.

## Managing Claude Code context

- `/context` shows what is consuming the context window.
- `/compact` summarizes the conversation. Add a focus, for example: `/compact preserve the goal, architecture decisions, open tasks and current change state; omit old logs and repetition`.
- Auto-compaction - Claude Code can compact the conversation automatically as the context window fills.
- Subagents - delegate independent, large investigations or multi-file reviews; the main session receives a summary instead of the full tool trace.
- `/clear` starts a new conversation. Run `/cgc-end-session` first if you need to preserve project continuity.

Compaction does not reset token usage or plan limits.

## Installation model

The installer maintains the installed-skill list at `~/.claude/.claude-global-config-managed-skills`. The `owner: CGC` and `package: claude-global-config` metadata in each `SKILL.md` identifies skill provenance, while `CGC-MANIFEST.json` describes the source package. All package skills use the `cgc-` prefix to avoid name collisions with local skills and other packages. Skills outside the installed manifest are left untouched.
