---
name: cgc-end-session
description: Captures the verified state of the current project, updates its handover context, identifies outstanding work and generates a concise session-resumption prompt. Run explicitly with /cgc-end-session.
argument-hint: "[project] | [next-session objective]"
disable-model-invocation: true
metadata:
  owner: CGC
  package: claude-global-config
---

# End Session

## Purpose

Create or update a durable project handover so that a subsequent Claude Code session can resume work without reconstructing prior decisions and execution state.

The primary handover artifact is a single `PROJECT_CONTEXT.md` file in each affected project root.

All user-facing communication and reports must be in Polish unless the user explicitly requests another language. Keep code, command names, file paths, configuration keys and established technical terminology unchanged.

## Safety and data-integrity requirements

- Execute this skill only when explicitly invoked by the user. Do not trigger it automatically.
- Read the current handover file before modifying it. Preserve valid information and update it incrementally; do not replace an existing document with an empty template.
- Retain only information that is current and useful for continuing the work. Remove superseded priorities and contradictory decisions. Do not create a chronological session log or duplicate existing notes.
- Never store passwords, access tokens, API keys, private keys, credentials or unnecessary personal data. If relevant, record only the location of a secret, for example: "The credential is stored in the project's .env file."
- Do not delete, rename or relocate existing context files without separate explicit authorization.
- Do not execute Git operations that modify the index, working tree or remote repository, including `git add`, `git commit`, `git push`, `git reset` or `git checkout`. The user controls commit and push decisions.
- Do not claim that a file was written, synchronized or copied to the clipboard until the result has been verified.

## 1. Identify the affected project

Determine the current date and working directory. Identify the project covered by the session using this order of precedence:

1. Project explicitly supplied as an argument to `/cgc-end-session`.
2. Project directories and files actually inspected or modified during the session.
3. Conversation context that can be mapped to an existing project directory.

If multiple plausible projects remain, ask one concise clarification question and list the candidates. Do not guess or create a project directory solely to store a handover note.

If the session covered multiple projects, maintain a separate `PROJECT_CONTEXT.md` file in each project. Never merge unrelated project contexts.

## 2. Locate the handover artifact

For each project:

- If `PROJECT_CONTEXT.md` exists in the project root, read and update it.
- If another handover document such as `STATUS.md` or `kontekst.md` exists, inspect it and migrate only information that remains valid. Preserve unrelated source files.
- If no handover document exists, create `PROJECT_CONTEXT.md` using the template below.
- Do not treat an installation or architecture `README.md` as a session handover document or overwrite it.

## 3. Update the handover content

Record the update date and next-session priorities near the beginning of the file. Maintain these sections:

### Next-session priorities

List 1-5 actionable tasks. The first item must specify the exact first action to perform when work resumes. If work is incomplete, resuming that task takes precedence. Avoid vague statements such as "continue working".

### Current state

Summarize completed work, verified behavior and the actual project state. Explicitly distinguish confirmed facts from items that have not been verified.

### Decisions and agreements

Record durable technical and functional decisions with concise rationale. Remove decisions that have been explicitly superseded.

### Parameters, paths and operational notes

Retain only information required to resume work, such as relevant paths, commands, service names, dependencies and known failure modes. Exclude secrets.

### Open items

List unresolved defects, missing information, pending decisions and external dependencies. Remove resolved items.

### Project objective

Retain 1-3 sentences describing the project's purpose and intended outcome.

Do not add empty or redundant sections. Never fabricate statuses, test results, dates or decisions. Mark unknown or unverified information explicitly.

## 4. Git status and cross-machine synchronization

If the project is a Git repository:

1. Inspect `git status --short` and determine whether `PROJECT_CONTEXT.md` is tracked, untracked or ignored.
2. Do not overwrite unrelated working-tree changes or modify repository configuration.
3. If the file is ignored, report that fact. Do not modify `.gitignore` automatically.
4. If the file is not ignored, explain that cross-machine synchronization requires the user to add and commit it, subject to project policy.
5. Never create a commit or push without a separate, explicit user instruction.

If the project is not a Git repository, explain that the handover remains local and will not be synchronized automatically. Do not upload project context to the global Claude configuration repository; project context belongs to the project itself.

## 5. Report the update

After writing the file, report:

- the full path of each updated file;
- a concise summary of additions, modifications and removals;
- the first priority for the next session;
- Git state: tracked, untracked, ignored or not applicable;
- any limitations or information that could not be verified.

## 6. Generate a session-resumption prompt

Generate a concise prompt containing the project name, the path to `PROJECT_CONTEXT.md` and the specific first task. Do not duplicate the entire handover document in the prompt; the next session must read the file.

Display the prompt in a code block. Attempt to copy it to the clipboard using the command appropriate for the detected operating system:

| Environment | Copy command | Verification |
|---|---|---|
| macOS | `pbcopy < file` | `pbpaste` |
| Windows PowerShell | `Get-Content -Raw file | Set-Clipboard` | `Get-Clipboard` |
| Windows Git Bash | `clip < file` | `powershell -NoProfile -Command Get-Clipboard` |
| Linux X11 | `xclip -selection clipboard < file` | `xclip -selection clipboard -o` |
| Linux Wayland | `wl-copy < file` | `wl-paste` |

Use a temporary file outside the project repository and remove it only after successful clipboard verification. If the clipboard utility is unavailable, do not install packages without authorization. State that copying failed and leave the prompt visible in the conversation.

Finally, instruct the user to start a new session or run `/clear`, then paste the generated prompt. Never execute `/clear` on the user's behalf.

## PROJECT_CONTEXT.md template

```markdown
# <Project name> - context

> Updated: <YYYY-MM-DD>

## Next-session priorities

1. <Exact first action>
2. <Next action>

## Current state

<Completed work, verified behavior and items requiring verification.>

## Decisions and agreements

- **<Decision>** - <Concise rationale>.

## Parameters, paths and operational notes

- <Relevant information; no secrets>

## Open items

- <Unresolved issue or dependency>

## Project objective

<One to three sentences.>
```
