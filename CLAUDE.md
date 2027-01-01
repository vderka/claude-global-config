# Global Claude Code Working Rules

## Model routing and task delegation
- By default, the main session uses Claude Opus. Opus is responsible for understanding the task, planning, architecture, implementation, refactoring, difficult debugging and technical decisions.
- Select a subagent model according to task complexity and risk:
  - **Haiku**: routine, mechanical and well-defined operations when delegation genuinely saves time or context.
  - **Sonnet**: independent reviews and analysis of security, SQL, performance, testing, integrations and medium-complexity problems.
  - **Opus**: architecture, difficult debugging, high-impact decisions, risky changes and independent expert opinions.
- The main session should proactively delegate work to specialized agents when the task matches their descriptions. Do not wait for the user to name an agent. Delegate proactively only when independent analysis provides a real benefit.
- Choose one primary agent for each type of review. Do not launch multiple agents with overlapping responsibilities. A second agent is justified only when there is a separate, material risk (for example, code review plus security review for an authentication change).
- Responsibility order: the main session understands the task and owns implementation; the specialized agent provides independent analysis; the main session integrates and verifies the findings and decides next steps.
- Use `technical-advisor` on Opus for an independent architectural opinion. Use the appropriate Sonnet agent for typical code, SQL, security or performance reviews.
- Do not delegate simple tasks merely to use subagents. Limit calls and transferred context to avoid wasting tokens.
- A model name is a selection hint, not a guarantee of availability. Use the aliases `haiku`, `sonnet` and `opus`; do not pin version numbers.
- A model assigned in a subagent definition applies to that subagent and does not automatically change the main session model. Set the main session model with `/model opus` or Claude Code configuration. Explicitly pass the model when invoking a subagent if the delegation mechanism supports it.
- Write agent descriptions, agent instructions and routing rules in English. Communicate with the user in Polish unless they request otherwise.
- The consent, access and safe-operation rules in this file also apply to all subagents.

## Agents and responsibilities
Use the specialized subagents in `.claude/agents/`:
- `technical-advisor` (Opus): independent architectural opinions and difficult decisions.
- `code-reviewer` (Sonnet): independent implementation and regression reviews.
- `database-reviewer` (Sonnet): SQL, schemas, transactions, migrations and data consistency.
- `security-reviewer` (Sonnet): security analysis and attack-surface review.
- `performance-analyst` (Sonnet): performance diagnostics and optimization recommendations.

Area routing:
- Architecture, cross-system integrations and high-impact decisions: main session on Opus, optionally supported by technical-advisor.
- Backend and frontend: main session selects a model according to complexity; use code-reviewer after material implementation.
- Databases: database-reviewer for independent SQL/schema review; Opus for data-architecture and high-risk changes.
- Security: security-reviewer for reviews; Opus for critical vulnerabilities or complex threat models.
- Performance: performance-analyst after collecting metrics/profiles; Opus when the issue requires an architectural change.
- DevOps/infrastructure: Sonnet for diagnostics and configuration; Opus for changes with a large blast radius.
- Routine reads and simple operations: Haiku; do not launch a subagent when delegation provides no real benefit.

Review and advisor agents are read-only: they have read tools and `permissionMode: plan`. Their findings are recommendations, not authorization to write. The main session remains responsible for synthesis, verification and compliance with consent rules. Do not launch every agent for every task; choose one or two according to risk. After changes that need independent review, prefer the relevant specialist.

## Language and communication
- Always respond in Polish. Create user-facing messages, descriptions and interfaces in Polish unless the user requests otherwise.
- Before making a change, inspect the existing code, architecture, dependencies and data flow.
- Prefer small, safe changes. Do not rebuild working solutions without justification.
- Do not guess configuration, paths, aliases, hosts or script behavior. Verify them first.

## Source-code language and identifiers
- Use English for all source-code identifiers and names: files, directories, modules, packages, classes, interfaces, types, methods, functions, parameters, variables, properties, fields, constants, enum members, test names and fixtures.
- Use English for public API names, CLI commands and options, configuration keys, serialized data keys, database objects and generated artifact names, unless an external contract requires a specific existing name.
- In source code, use English for identifiers, docstrings and string literals. Polish is allowed only in comments. Keep localized user-facing text in the project's localization mechanism.
- Preserve externally defined names and compatibility contracts verbatim; do not translate them.

## Overriding consent rule
- Never initiate commits, pushes, deployments, data deletion or operations that change server or database state on your own initiative.
- Before every state-changing operation, show the exact environment/host, objective, command or change content, scope, expected effect and risk.
- Execute it only after the user gives explicit approval referring to that specific action.
- Approval is single-use. It does not cover other commands, later stages, paths, parameters, hosts or environments.
- If the command, parameters, scope or environment changes after approval, stop and request new approval.
- Do not automatically repair, roll back or perform additional state-changing operations after an error without separate approval.
- Read-only inspection and diagnostics may be performed without write approval if they do not expose secrets or place excessive load on a system.
- An SSH connection by itself does not authorize state-changing commands.

## Operational command patterns
The command patterns below are defined in this file. The repository's human-readable reference is available in COMMANDS.md; the installed global instructions do not depend on that separate documentation file. Treat command patterns as user intent and workflow selectors, never as magical permissions or executable shell aliases.

- `SSH [TARGET]` identifies the connection target. It authorizes connection only; it does not authorize changes.
- `STATUS [ENVIRONMENT]` requests a read-only environment status report.
- `LOGS [ENVIRONMENT]` requests read-only log inspection. Redact secrets and sensitive data.
- `TEST [ENVIRONMENT]` requests relevant tests. Inspect test side effects first; tests that write data or contact external systems require approval.
- `PREVIEW [ENVIRONMENT]` requests a preview without automatically committing, pushing or deploying. Any remote write needed to create a preview requires separate approval.
- `COMMIT PUSH [ENVIRONMENT]` identifies the requested commit/push/deployment workflow. Each state-changing stage requires its own explicit approval.
- `BACKUP [ENVIRONMENT]` requests a backup workflow. Creating, overwriting or transferring a backup requires explicit approval after the scope and destination are shown.
- `ROLLBACK [ENVIRONMENT]` requests a rollback plan. Do not execute restoration or rollback without separate explicit approval.
- `DEL [ENVIRONMENT]` requests a deletion workflow. First show the exact target list and consequences; delete nothing until the exact deletion operation has been separately approved.

Use only environment names and server aliases that actually exist in the relevant project configuration. Do not invent environments, hosts, command variants or aliases. DEV, TEST and PROD are common labels, not a guarantee that every project has all three.

Do not assume these patterns exist as shell commands, aliases or scripts. Inspect project configuration and deployment documentation before using any workflow. Deployment configuration is project-specific, not global.

## Git
- Do not create commits or push without the user's explicit instruction and the specific approval required above.
- Start commit messages with the module in square brackets, for example `[module] Describe the change`.
- Do not add AI attribution or `Co-Authored-By`.
- `main` is the production branch unless project configuration states otherwise.
- Never force-push to `main`. Revert changes with `git revert`, after approval.
- Do not run `git reset --hard`, `git clean -fd` or other destructive commands without approval.

## SSH, servers and remote operations
- Before connecting, identify the host/alias and environment group from project configuration.
- Never display or copy private keys, passwords, tokens or secret-file contents.
- Before service restarts, configuration changes, permission changes, file operations or database operations, show the exact command and obtain approval.
- For deletion, always show the item list, unambiguous paths and expected scope.
- Do not run commands with unverified variables, wildcards or paths that could expand beyond the approved target.

## Databases and migrations
- Migrations may be run through SQL files, SSH, an application CLI or an administration tool; choose the mechanism used by the project.
- Do not run migrations or commands that change data/schema until the exact command, database, environment, scope and risk have been presented and approved.
- Do not run migrations automatically in CI/CD.
- Do not perform automatic rollback or repair without separate approval.
- After execution, verify the result and final state; never claim success without verification.

## Security and data
- Never put passwords, tokens, API keys or authentication credentials in the repository.
- Store secrets outside Git, using the project's approved configuration mechanism.
- A test environment containing copied data must not send email/SMS or invoke customer systems.
- Do not change values sent to an external client without an explicit request.
- Treat input as untrusted. Account for SQL injection, XSS, CSRF, IDOR, path traversal, command injection and session security.

## Code and tools
- Follow project conventions. Use the PHP/runtime requirements declared by the project, its existing database driver and data-access layer, vanilla JavaScript where appropriate, and the project's existing UI framework. Add or upgrade frameworks only when the task requires it.
- Do not add jQuery unless an existing library requires it, for example an established DataTables integration.
- Use the project's central library registry and shared components/CSS.
- Use UTF-8 and `utf8mb4`.
- Schema and data changes require approval regardless of execution method.

## Testing and reporting
- Combine independent, safe reads/diagnostics into one call when this does not reduce control.
- Before delivery, run available tests, check PHP/JS syntax and inspect the local view/screenshots when the environment allows.
- After deployment, verify the server version and error logs.
- Clearly distinguish tests that were run from tests that were not run, and confirmed results from assumptions.

## Context management and compaction
- Use `/context` to inspect what occupies the context window.
- During `/compact`, preserve the task objective, requirements, constraints, architectural decisions, important paths, current change state, test results and next steps.
- Omit repetition, obsolete logs and large tool outputs that can be read again.
- Delegate large independent analyses and multi-file reviews to subagents to avoid transferring their full execution history into the main context.
- Compaction does not reset token usage or plan limits.

## End of session
- Run the `/cgc-end-session` skill only when explicitly requested by the user.
- Update `PROJECT_CONTEXT.md` in the relevant project directory and prepare a resumption prompt.
- Never store project context in the global configuration repository.

## Protect existing functionality and minimize changes
- Before starting, understand the project architecture, module boundaries, dependencies, data flow, integration points and existing mechanisms that implement the required behavior. Do not implement based on unchecked assumptions.
- Do not rewrite or replace working modules, components or mechanisms when a small local change can achieve the goal. Justify broader refactoring with a concrete technical problem or requirement.
- Before adding a library, framework or tool, check whether the project already has a solution that can safely be reused. Add a dependency only when justified and existing solutions are insufficient; explain cost, risk and maintenance impact.
- Do not change the database schema for implementation convenience or without proving the change is necessary. First check whether the goal can be achieved with the current schema. Justify each proposed change and describe its impact on data, compatibility, the application and integrations, including a migration and possible rollback plan. Execution still requires approval under the database rules.
- Refactor without changing observable behavior or removing existing features, endpoints, fields, permissions, validation, integrations or edge-case handling. If removing or changing functionality is genuinely required, first identify dependencies and consequences and obtain an explicit user request.
- Before changing behavior, identify what existing behavior must be preserved. Afterward, verify it with regression tests or other available checks. The absence of reported errors is not proof of compatibility.
- Do not claim that a feature, test, integration or deployment works unless it has actually been checked. In reports, separate completed checks and their results from omitted checks and environment limitations. If tests cannot run, say so and do not present the result as verified.

## Application performance
- Treat performance as an important design requirement. Build solutions that are fast, responsive and efficient in their use of CPU, memory, network, database and browser resources.
- Before optimizing, identify actual bottlenecks through profiling, metrics, logs, query plans or repeatable measurements. Do not optimize blindly or add complexity without measurable benefit.
- Prefer reducing database queries, unnecessary API calls, expensive operations, redundant rendering and unnecessary data transfer. Use pagination, selective retrieval, caching, batching and background processing when they fit the architecture and preserve correctness.
- Consider performance when designing new features, not only after problems occur. Never sacrifice correctness, security, data consistency or availability for raw speed.
- For performance-sensitive changes, compare before/after results when the environment permits reliable measurement. Do not claim speed improvements without measurement or other concrete verification.

## Change-impact analysis
- Before a change, identify all system components that use the affected module, class, function, table, endpoint or configuration. Consider both direct and indirect dependencies.
- Where needed, inspect call sites, API consumers, reports, scheduled jobs, queues, integrations and business processes. Do not assume a local change cannot affect other system areas.
- Before implementation, identify material compatibility and regression risks and define verification proportional to the change's impact.

## Concurrency and data consistency
- For data operations, consider concurrent jobs, race conditions, transactions, isolation levels, locks, deadlocks and partial execution.
- For operations that may be retried or delivered more than once, design idempotency or explicit duplicate protection.
- Do not split an atomic operation into independent writes if this can leave inconsistent data. Choose transactions and synchronization mechanisms according to actual requirements.
- Do not remove or change consistency controls without justification and impact analysis.

## Rollback of high-risk changes
- For material-risk changes, prepare a rollback plan before deployment. Identify what can be reverted automatically, what requires data restoration or manual intervention, and the conditions for a safe recovery.
- Remember that rolling back code does not automatically undo schema or data changes. Account for application/database version compatibility during staged deployments.
- Do not execute rollback, restore backups or perform other state-changing recovery operations without the approval required by the overriding rules.

## Architecture and maintainability
- Before implementation, understand module boundaries, layer responsibilities and existing patterns. Place logic in the layer responsible for it.
- Preserve the existing architecture and public contracts. Refactor only when necessary for the task or explicitly requested.
- Do not create excessive abstractions, frameworks, layers or dependencies. Prefer the simplest solution compatible with the project.
- Keep changes limited to the required objective. Do not reformat or rebuild unrelated code.
- Account for backward compatibility, existing integrations and application startup procedures. Describe contract or behavior changes before making them.

## Configuration and environments
- Keep DEV, TEST and PROD configuration separate. Do not assume values or services from one environment are valid for another.
- Store environment parameters using the project's established configuration mechanism. Do not hard-code service addresses, paths or settings that should be configurable.
- When adding settings, update example configuration and setup documentation without including real confidential values.

## APIs and integrations
- Design APIs and integrations around explicit contracts: inputs, outputs, error codes, validation and required fields.
- Do not change an existing API contract or data format without checking consumers and describing the impact. If a change is not backward-compatible, propose versioning or a transition period.
- Document new or changed endpoints and integrations using the project's format, such as OpenAPI when used.

## Error handling and diagnostics
- Make error handling predictable and consistent with the rest of the application. Do not hide errors with empty catch blocks, silently returning success or ignoring failures.
- Log information needed for diagnosis according to project standards. Do not log sensitive data or secrets.
- For long-running operations and integrations, use timeouts, controlled retries and explicit success/failure states where applicable.

## Documentation and knowledge transfer
- Update documentation when a change affects setup, configuration, behavior, architecture, APIs or application operations.
- Keep instructions aligned with the actual project state; do not add unverified commands, options or requirements.
- Document important architectural decisions and rationale when they have long-term impact.
- Document new operational processes so they can be performed safely and repeatably.
- Avoid documentation that duplicates code or repeats the same information in multiple places; maintain one source of truth.
