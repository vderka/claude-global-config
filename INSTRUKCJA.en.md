# Instructions - Claude Code Global Config

## 1. Purpose

This repository provides global instructions and reusable skills for Claude Code. Once installed, the skills are available across the user's projects without copying them into individual repositories.

Skills cover backend, frontend, design systems, databases, DevOps and testing. The Haiku/Sonnet/Opus task split is documented in the [model routing policy](MODEL_ROUTING.md).

Documentation:
- [README - EN](README.en.md)
- [README - PL](README.md)
- [Detailed instructions - PL](INSTRUKCJA.md)
- [Claude model routing policy](MODEL_ROUTING.md)
- [Operational commands](COMMANDS.md)

## 2. Requirements

- Claude Code installed;
- Linux/WSL: Bash 4+, curl, tar and GNU coreutils;
- Windows: PowerShell 5.1 or later.

## 3. Installation

### Linux / WSL

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Preview the planned changes without modifying files:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

The installer downloads the current repository into a temporary directory, displays the proposed changes and requires confirmation before modifying files.

Preview the planned changes without installing:

```powershell
$script = Join-Path $env:TEMP 'claude-global-config-install.ps1'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -OutFile $script
& $script -Audit
```

## 4. Updating

### Without a local clone (recommended)

Run the installation command again. It downloads the current repository version and updates the skills managed by this package.

Linux / WSL:

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1 | iex
```

### From a local clone

If you have cloned the repository, pull the latest changes first and then run the installer.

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

### Audit a local clone

The audit compares files in the local clone with the installed configuration. It does not pull changes or modify files.

Linux / WSL: `./install.sh --audit`

Windows PowerShell: `./install.ps1 -Audit`

To audit the latest GitHub version without installing it, use:

Linux / WSL:
```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/install.sh | bash -s -- --audit
```

Windows PowerShell (execute in the current session without launching a second script file):
```powershell
$source = (Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/vderka/claude-global-config/main/install.ps1' -UseBasicParsing).Content
$source = $source -replace '(?m)\A#requires[^\r\n]*\r?\n', ''
& ([scriptblock]::Create($source)) -Audit
```

## 5. Using skills in projects

After installation, navigate to any project directory and start Claude Code:

```bash
cd ~/projects/project-name
claude
```

Skills are installed globally. You do not need to copy the `.claude/skills` directory into each project repository.

## 6. Configuration directory

The default configuration directory is `~/.claude`.

To use a different location, set the `CLAUDE_CONFIG_DIR` environment variable before running the installer or Claude Code.

## 7. Installing from source

### Linux / WSL

```bash
git clone https://github.com/vderka/claude-global-config.git ~/claude-global-config
cd ~/claude-global-config
chmod +x install.sh
./install.sh --audit
./install.sh
```

### Windows PowerShell

```powershell
git clone https://github.com/vderka/claude-global-config.git "$HOME\claude-global-config"
Set-Location "$HOME\claude-global-config"
.\install.ps1 -Audit
.\install.ps1
```

## 8. Uninstallation

### Linux / WSL

```bash
curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.sh | bash
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.ps1 | iex
```

The uninstaller removes only skills listed in the installed-skill manifest and agent definitions explicitly marked as managed by CGC. It creates a backup, requires confirmation and preserves the global `CLAUDE.md`, unmanaged skills and local agent definitions.

## 9. Available skills

- `cgc-design-system` - reusable design tokens, UI components, templates, visual consistency and role-aware interface patterns;
- `cgc-backend` - PHP backend standards aligned with the project's supported runtime and architecture, HTTP APIs, business logic, validation, authentication, authorization and security;
- `cgc-frontend` - semantic HTML, JavaScript, the existing UI framework, CSS, accessibility, forms and asynchronous browser interactions;
- `cgc-database` - SQL database reviews covering data integrity, queries, indexes, transactions, migrations, locking and concurrency;
- `cgc-devops` - Linux, SSH, networking, DNS, TLS, Docker, CI/CD, deployments, monitoring, backups and infrastructure reliability;
- `cgc-testing` - proportional unit, integration, API, E2E and regression testing without unnecessary test-suite growth;
- `cgc-end-session` - writes and updates `PROJECT_CONTEXT.md` and prepares a work handover;
- `cgc-start-session` - reads the handover, verifies project state and resumes work;
- `cgc-environment-manager` - environment, runtime and dependency auditing;
- `cgc-test-runner` - test discovery and execution;
- `cgc-project-environment-provisioning` - technical assessment and controlled project-environment provisioning.

## 10. Specialist agents

The installer copies subagent definitions from `.claude/agents/` to `~/.claude/agents/` (or `CLAUDE_CONFIG_DIR/agents`). Available agents: `technical-advisor` (Opus), `code-reviewer` (Sonnet), `database-reviewer` (Sonnet), `security-reviewer` (Sonnet), and `performance-analyst` (Sonnet). Agent descriptions and instructions are written in English. Specialist agents preload only the skills assigned to their roles through `skills:`; `technical-advisor` has no mandatory skill preload. The main session is instructed to proactively delegate matching tasks to the best-fit agent, although Claude Code's agent selection remains heuristic. Agent tools are restricted to reading, and `permissionMode: plan` prevents them from carrying out changes. Other local agent definitions are preserved. See [MODEL_ROUTING.md](MODEL_ROUTING.md) for routing details.

## 11. Model selection

The main session defaults to Opus. Haiku handles routine operations, Sonnet handles independent reviews and technical analysis, and Opus handles complex decisions and architecture advice. The technical advisor should run on Opus. See [MODEL_ROUTING.md](MODEL_ROUTING.md) for the full policy.

## 12. Session context management

- `/cgc-end-session` updates `PROJECT_CONTEXT.md` in the project root.
- `/cgc-start-session` reads that file, checks the current project state and resumes unresolved tasks.
- `/context` displays context-window usage and helps identify what consumes the most space.
- `/compact` compacts the conversation. Provide focus instructions describing what to preserve, such as the goal, decisions, open tasks and current change state, and what to omit, such as old logs and repetition.
- Auto-compaction can run as the context window approaches its limit.
- Use subagents for independent, substantial investigations and multi-file reviews; the main session receives a summary instead of the full tool trace.
- `/clear` starts a new conversation. Run `/cgc-end-session` first if you need to preserve project state.
- Context compaction does not reset token usage or plan limits.

## 13. Security and operational scope

The installer and uninstaller display their execution plan and require confirmation before modifying files. The uninstaller removes only manifest-listed skills and agent definitions explicitly marked as managed by CGC; unmanaged skills and local agent definitions are preserved.

Installing skills does not authorize system-level changes, database operations, service modifications or application deployments.
