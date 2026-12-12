# Claude Code Model Routing Policy

This document defines the default division of work between models. The goal is to preserve high-quality technical decisions while controlling cost and unnecessary delegation.

## Default allocation

| Model | Task type | Examples |
|---|---|---|
| **Haiku** | Routine, mechanical and well-defined tasks | Reading/listing files, simple Bash commands, status and basic Git operations, searching names and references |
| **Sonnet** | Medium- or high-complexity technical analysis | Code review, security analysis, SQL review, performance and test analysis, integration review, diagnosing common errors |
| **Opus** | Complex reasoning, design and high-impact decisions | System architecture, implementation planning, refactoring, difficult debugging, concurrency problems, risky changes and technical decisions |

## Main session
- By default, the main Claude Code session should use **Opus**.
- This is a working policy and recommendation, not an automatic model switch performed by `CLAUDE.md`. Set the session model in Claude Code with `/model opus` or in user configuration. CLI, environment or organization settings may take precedence.
- The main session remains responsible for understanding the objective, planning, coordinating work, integrating subagent results and final verification.
- Routine tasks may be delegated to Haiku; independent reviews and analysis may be delegated to Sonnet.
- Do not delegate simple work without a real benefit. A subagent should reduce cost/context or provide independent expertise, not merely add steps.

## Technical advisor - Opus
For difficult decisions or an independent critical opinion, launch the **technical advisor** subagent and explicitly select **Opus** (model: opus).

The advisor should:
- independently analyze requirements and assumptions;
- assess architecture and meaningful alternatives;
- identify trade-offs, risks, dependencies, maintenance costs and performance implications;
- examine security, data consistency, compatibility and scalability;
- challenge the main session's solution when a better or safer approach exists;
- provide a recommendation, rationale and confidence level.

The advisor is read-only by default: it analyzes and recommends but does not edit files, run migrations, deploy or change system state. Implementation requires a separate user instruction.

## When to escalate to Opus
- A decision changes module boundaries, API contracts or architecture.
- A change spans multiple layers or materially affects compatibility.
- Diagnosis is difficult, ambiguous or requires combining multiple sources.
- The issue concerns critical security, concurrency, data integrity or a production database.
- A solution may materially affect performance, scalability or maintenance costs.
- Sonnet has not solved the problem or the proposed options have significant consequences.

Do not escalate every task. Routine fixes, simple CRUD, formatting, file reads and standard operations do not automatically require Opus.

## Delegation rules
- Git/file/Bash operator: Haiku when the task is routine and clearly scoped.
- Code reviewer: Sonnet; Opus only for architectural or critical changes.
- Database/security/performance review: Sonnet as the first level; Opus for complex or high-risk cases.
- Technical advisor: Opus.
- Give each subagent a concrete objective, scope, constraints and expected output format.
- A subagent must not bypass consent, security, access or operational restrictions in the global `CLAUDE.md`.

## Configuration and availability
- Select a subagent model using the frontmatter field: `model: haiku`, `model: sonnet`, `model: opus` or `model: inherit`.
- A model may also be specified explicitly for an individual invocation if the current Claude Code version supports it.
- An explicit invocation model may take precedence over the model in the subagent definition. Organization configuration, model availability and environment variables may restrict the choice.
- A model alias does not pin a specific version. Claude Code resolves the alias to the currently available model in that family.
- Do not hard-code model version numbers in the global policy. Verify current capabilities in Claude Code documentation and account settings.

## Project agents and functional routing

The repository contains ready-to-use subagent definitions in `.claude/agents/`. The installer copies them to `~/.claude/agents/` (or the directory specified by `CLAUDE_CONFIG_DIR`) while preserving other local agent definitions.

| Area / need | Agent | Model | Preloaded skills | When to use |
|---|---|---|---|---|
| Architecture and independent opinion | `technical-advisor` | Opus | None by default | Cross-layer decisions, material risk, difficult problems, second opinion |
| Code review | `code-reviewer` | Sonnet | `cgc-testing`, `cgc-backend`, `cgc-frontend` | After material implementation, before merging or when diagnosing regressions |
| Database | `database-reviewer` | Sonnet | `cgc-database`, `cgc-backend`, `cgc-testing` | SQL, indexes, transactions, migrations, concurrency and integrity |
| Security | `security-reviewer` | Sonnet | `cgc-backend`, `cgc-database`, `cgc-devops` | Authentication, authorization, data, APIs, integrations and attack surface |
| Performance | `performance-analyst` | Sonnet | `cgc-backend`, `cgc-frontend`, `cgc-database`, `cgc-devops` | Slowdowns, expensive queries, APIs, rendering and resource consumption |

### How agents use skills
- Specialized agents preload only the skills required for their role through the `skills:` field in YAML frontmatter.
- `description` is used for agent selection and automatic routing; `skills:` adds domain instructions to the agent context after launch. These fields serve different purposes.
- `technical-advisor` intentionally does not preload skills to keep its context neutral and lightweight. It can inspect available materials and ask the main session for missing information.
- Do not preload every skill into an agent. Excessive preloading increases context and token use without guaranteeing better analysis.
- Names in `skills:` must match skill directories available in the global configuration.

### Agent boundaries
All agents listed above have the restricted tool set `Read, Grep, Glob` and `permissionMode: plan`. They do not receive write tools or Bash. Their role is analysis and recommendation, not implementation. This is a technical tool restriction, not merely a prompt instruction.

There is no permanent Haiku agent. Perform routine operations without delegation when that is cheapest, or delegate to a lightweight agent only when the configuration and task genuinely benefit. Haiku remains an option for simple delegated tasks but is not automatically enforced by `CLAUDE.md`.

### Automatic selection and delegation rules
- The main session should identify the task area and proactively delegate independent analysis to the agent whose `description` best matches the problem. The user does not need to name the agent.
- Backend/frontend and material code changes: the main session implements; `code-reviewer` performs an independent review after implementation or before merging.
- SQL, schemas, migrations and data consistency: use `database-reviewer`; escalate to Opus for data-architecture changes, high risk or complex concurrency.
- Authentication, authorization, sensitive data and attack surface: use `security-reviewer`. Do not launch it for every code change; use it when the scope touches security boundaries.
- Slowdowns and changes with material resource impact: use `performance-analyst`; require metrics/profiling before claiming an actual improvement.
- Architecture, cross-system integrations and high-impact decisions: main session on Opus; use `technical-advisor` as an independent check when a second opinion reduces material risk.
- DevOps: routine diagnostics may be handled by the main session or a suitable agent; use `technical-advisor`/Opus for infrastructure changes with a large blast radius.
- Choose one default reviewer. Add a second only when it examines a different, independent risk dimension. Never launch all agents routinely.
- After receiving results, the main session must critically verify them, resolve disagreements and summarize. Delegation does not transfer responsibility for the final outcome.

### Launching and verification
Subagents are globally available after installation. In Claude Code, select them by name (for example, `technical-advisor`, `database-reviewer`) or ask the main session to delegate to the relevant type. Claude Code loads their definitions as subagents; restart the session after installation if new agents do not appear in the list.

The frontmatter model is the agent's target model. The actual model and availability depend on the Claude Code version, account and organization policies. Verify actual execution in the session interface or `/tasks`. Do not report delegation unless it actually occurred.

## Claude Code documentation
- [Custom subagents - model selection and configuration](https://code.claude.com/docs/en/sub-agents)
- [Settings and model selection](https://code.claude.com/docs/en/settings)

## Execution checks
- During work, check the actual subagent model in the `/tasks` view when available in the installed Claude Code version.
- Do not assume the model changed merely because a prompt mentioned it.
- Report delegation only when it actually happened.

## Overriding principle
Choose the smallest model that can reliably perform the task. Reserve Opus for reasoning, architecture and high-stakes decisions; use Sonnet for solid analysis and Haiku for simple, repeatable operations.
