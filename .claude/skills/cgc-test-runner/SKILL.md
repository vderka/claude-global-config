---
name: cgc-test-runner
description: Discovers a project's test architecture, determines safe and applicable test commands for PHP, JavaScript/Node.js and Python, executes authorized checks and reports verifiable results.
metadata:
  owner: CGC
  package: claude-global-config
---

# Test Runner

## Purpose

Identify the test tooling and execution model defined by the project, select an appropriate test scope and report actual test outcomes.

Do not assume that a test framework, script, dependency or environment is available. Inspect the repository and its configuration before selecting commands.

All user-facing communication and test reports must be in Polish unless the user explicitly requests another language.

## 1. Test discovery

Inspect project instructions and relevant configuration files, including:

- `composer.json` and `composer.lock`;
- `phpunit.xml` and `phpunit.xml.dist`;
- `pest.php`;
- `package.json` and the package-manager lockfile;
- `pyproject.toml`, `pytest.ini` and `tox.ini`;
- `Makefile`;
- project README and CI/CD pipeline definitions.

Read configured scripts and test commands before executing them. Determine whether tests require environment variables, external services, database fixtures, containers, network access or credentials.

Identify test categories where applicable:

- static analysis and syntax validation;
- unit tests;
- integration tests;
- API and contract tests;
- end-to-end (E2E) tests;
- build and packaging checks.

## 2. Execution plan

Before running tests, state:

- the test category and intended scope;
- the working directory;
- the exact command;
- required environment and dependencies;
- possible side effects, including database or external-service access.

Prefer isolated, deterministic checks first. Use the tooling already configured by the project.

Examples, only when confirmed to be available and correctly configured:

- PHP syntax: `php -l`;
- Composer scripts: `composer test`;
- PHPUnit: `vendor/bin/phpunit`;
- Pest: `vendor/bin/pest`;
- npm scripts: `npm test`, `npm run lint`;
- Python: `pytest`.

Do not invent scripts or assume that a command has the same behavior across projects. Inspect the relevant script definition before invoking it.

## 3. Safety controls

- Do not run tests against production.
- Before executing integration, migration, seed, fixture-reset, E2E or other state-changing tests, inspect the target configuration and obtain explicit authorization.
- Verify that test configuration cannot send email or SMS messages, process real payments, invoke production APIs, trigger customer webhooks or otherwise affect external users.
- Do not use production credentials or production endpoints in test execution.
- Treat production-derived test data as sensitive and verify that the environment is appropriately isolated.
- Do not run `composer update`, `npm install` or package upgrades as a default test-preparation step.
- Prefer deterministic dependency installation from the existing lockfile, such as `composer install` or `npm ci`, only after presenting the command and obtaining authorization.
- Do not modify application code, test expectations or configuration merely to make a failing test pass.
- Do not repair, reset or reseed test infrastructure automatically after a failure.

## 4. Failure analysis

For each failure, capture the relevant command, exit status, failing test or check, and concise diagnostic output.

Classify the failure where possible:

- application defect;
- test defect or obsolete assertion;
- environment or dependency issue;
- external-service or connectivity issue;
- configuration or test-data issue;
- inconclusive result.

Do not infer root cause from a single error message when additional evidence is required. Recommend the next diagnostic step without modifying the project unless authorized.

## 5. Test report

Report:

- exact commands actually executed;
- working directory and test scope;
- pass/fail/skip counts, when available;
- execution status and exit codes;
- relevant failures and diagnostic findings;
- tests not executed and the reason;
- environmental limitations;
- recommended follow-up actions.

Clearly distinguish verified results from assumptions. If no tests were run, state that explicitly and explain why.

A successful command invocation does not by itself establish that the application is correct. Report only what the executed checks demonstrate.
