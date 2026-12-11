# Claude Code Operational Commands

This document is the complete operational reference for command patterns used in conversations with Claude Code. The self-contained runtime rules are also included in CLAUDE.md so installed global instructions do not depend on this file. Commands express user intent and select a workflow; they are not shell aliases and do not grant automatic permission.

## Available commands

| Pattern | Meaning | Default scope |
|---|---|---|
| `SSH [TARGET]` | Connect to a named environment or server | Connection and read-only diagnostics |
| `STATUS [ENVIRONMENT]` | Check environment status | Read-only |
| `LOGS [ENVIRONMENT]` | Inspect logs | Read-only |
| `TEST [ENVIRONMENT]` | Run relevant tests | Safe tests; tests with side effects require approval |
| `PREVIEW [ENVIRONMENT]` | Prepare or display a preview | No automatic commit, push, or deployment |
| `COMMIT PUSH [ENVIRONMENT]` | Start the commit/push/deployment workflow | Each state-changing step requires separate approval |
| `BACKUP [ENVIRONMENT]` | Prepare a backup | Creating, overwriting, or transferring a backup requires approval |
| `ROLLBACK [ENVIRONMENT]` | Prepare a rollback/recovery plan | Execution requires separate approval |
| `DEL [ENVIRONMENT]` | Start a deletion workflow | Show exact targets and consequences first; execution requires separate approval |

## Parameters and names

- `[TARGET]` means an existing environment name, SSH alias, or server name.
- `[ENVIRONMENT]` means an environment defined in the current project's configuration.
- Use only names and aliases that actually exist in the project configuration. Do not invent hosts, environments, or aliases.
- DEV, TEST, and PROD are common names, but do not assume that every repository or project has all of them. Do not assume STAGING exists unless the configuration confirms it.

## Governing rule: a command is not approval

Entering a command communicates the user's intent and selects a workflow. It does not, by itself, authorize an operation that changes state.

Before any such operation, Claude must present:

1. The exact environment, host, or database.
2. The purpose and rationale for the operation.
3. The exact command or proposed change.
4. The scope of files, data, services, or resources affected.
5. The expected outcome, risks, and recovery options.

Claude must then wait for explicit approval of that specific operation. Approval is single-use and applies only to the presented scope, parameters, host, and environment. Changing any of these requires new approval.

Never infer approval for multiple steps. Commit, push, deployment, promotion to PROD, restart, database write, backup, rollback, and deletion are separate operations. Each requires separate approval unless the user explicitly approved that particular step after its details were presented.

## Detailed behavior

### `SSH [TARGET]`
- Identify the host/alias, environment, and applicable SSH configuration.
- Connecting does not grant permission to modify anything.
- By default, perform read-only operations and safe diagnostics only.
- Before changing files, configuration, permissions, services, networking, or data, show the exact command and obtain approval.

### `STATUS [ENVIRONMENT]`
- Check host and service availability, application status, deployed version, branch/commit (where applicable), and relevant health indicators.
- Do not restart services, repair configuration, or change state.
- Do not expose secrets or full values of confidential variables.

### `LOGS [ENVIRONMENT]`
- Read only the logs needed for diagnosis and limit the time range and output size.
- Redact passwords, tokens, keys, session identifiers, and unnecessary personal data.
- Do not clear, rotate, move, or modify logs without separate approval.

### `TEST [ENVIRONMENT]`
- First inspect the test configuration, commands, and possible side effects.
- Prefer unit, static, and syntax checks that do not modify shared state.
- Integration, E2E, migration, seeding, data-reset, load, and external-system tests require a plan and approval in advance.
- Never run tests against PROD.

### `PREVIEW [ENVIRONMENT]`
- Show changes or prepare a preview without automatically committing, pushing, or deploying.
- Do not write to a remote server merely to create a preview without first presenting the scope and obtaining approval.
- Do not interpret PREVIEW as permission to change data or configuration.

### `COMMIT PUSH [ENVIRONMENT]`
- First inspect Git status, branch, diff, tests, deployment configuration, and the exact target.
- Present separate plans for commit, push, and deployment.
- Each step requires separate, explicit approval after its details have been presented.
- Do not automatically promote TEST to PROD. Production promotion requires a separate plan and approval.
- Do not force-push to `main`.

### `BACKUP [ENVIRONMENT]`
- Determine the exact data/file scope, method, destination, retention, encryption, and required storage location.
- Present the estimated size, system impact, and backup verification method.
- Creating, overwriting, moving, or sending a backup requires approval.
- Do not assume a backup is valid until it has passed appropriate verification.

### `ROLLBACK [ENVIRONMENT]`
- First prepare a plan covering source and target versions, scope, dependencies, data and service impact, required backups, and verification.
- Explain that rolling back code does not automatically reverse schema or data changes.
- Do not execute a rollback, restore a backup, or perform automatic repair after an error.
- Execution requires separate, explicit approval.

### `DEL [ENVIRONMENT]`
- First show the exact list of targets, full paths, scope, dependencies, and expected consequences.
- Do not delete anything based on broad or ambiguous approval.
- Delete only after separate approval of the exact list and operation presented.
- Do not expand the scope or perform automatic cleanup after deletion.

## Execution report

After an approved operation, report the environment, commands/steps performed, verification results, any errors, and actions that were not performed. Clearly distinguish confirmed facts from assumptions. Never claim success without checking the final state.
