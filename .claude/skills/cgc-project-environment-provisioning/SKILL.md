---
name: cgc-project-environment-provisioning
description: Performs technical discovery, dependency analysis, environment validation and controlled provisioning of development, test and production environments.
metadata:
  owner: CGC
  package: claude-global-config
---

# Project Environment Provisioning

## 1. Purpose and operating principles

Use this skill to assess, prepare and validate software project environments in a controlled and reproducible manner.

The skill covers:

- technical discovery and architecture assessment;
- runtime, framework and dependency analysis;
- environment readiness checks;
- configuration and infrastructure assessment;
- controlled dependency installation;
- post-provisioning validation and reporting.

Follow the project's existing architecture, conventions and documented requirements. Do not introduce a new tool, framework or deployment model when the project already has an established equivalent.

All user-facing communication, plans and reports must be written in Polish unless the user explicitly requests another language. Keep code identifiers, command names, configuration keys and standard technical terminology unchanged.

## 2. Project discovery

Before proposing changes, inspect the repository and identify:

- application architecture and repository structure;
- programming languages and runtime versions;
- frameworks, libraries and package managers;
- application entry points and execution model;
- build, test and deployment procedures;
- configuration files and environment-specific settings;
- external services, APIs and integration dependencies;
- database engines, schemas and migration mechanisms;
- containerization and orchestration configuration, if present;
- project-specific instructions and operational documentation.

Inspect applicable manifests and configuration files, including:

- PHP: `composer.json`, `composer.lock`, PHP configuration and required extensions;
- JavaScript: `package.json` and the package-manager lockfile;
- Python: `pyproject.toml`, `requirements.txt` and virtual-environment configuration;
- containers: `Dockerfile`, Compose files and related configuration;
- CI/CD: pipeline definitions and deployment scripts.

Do not infer missing configuration from conventions alone. Verify the actual project implementation.

## 3. Technology and version recommendations

For new projects, recommend current stable releases rather than obsolete or end-of-life versions.

### PHP

- Check the latest stable PHP release using the official PHP release and supported-versions information.
- Prefer the latest stable release supported by the selected framework, required extensions, hosting platform and deployment environment.
- Check the PHP support lifecycle, including active support and security-fix status.
- Distinguish stable releases from alpha, beta, release-candidate and development builds.
- Do not recommend a pre-release build for production workloads.
- Verify compatibility before recommending an upgrade to an existing project.

Official references:
- https://www.php.net/releases/
- https://www.php.net/supported-versions.php

### Bootstrap

- Check the latest stable Bootstrap release using the official Bootstrap documentation and release notes.
- Prefer the latest stable release compatible with the project's frontend dependencies and browser-support requirements.
- Treat alpha, beta and release-candidate builds as pre-release versions, not production defaults.
- Do not assume that a newer major version is production-ready merely because it is available.
- Verify migration requirements and breaking changes before recommending an upgrade.

Official references:
- https://getbootstrap.com/
- https://github.com/twbs/bootstrap/releases

### Version verification policy

- Verify version recommendations at the time of the request; do not hardcode a version number in this skill.
- State the exact version checked, its release status and the official source.
- If live verification is unavailable, clearly state that the version has not been verified.
- Do not silently upgrade existing projects. Present the proposed target version, compatibility findings, breaking changes and migration risks first.

Apply the same stable-release and compatibility principles to other runtimes, frameworks and tools.

## 4. Dependency inventory and compatibility

Build a dependency inventory containing, where applicable:

- dependency name and detected version;
- required or permitted version range;
- dependency type and scope;
- installation mechanism;
- runtime and system prerequisites;
- compatibility constraints;
- dependency relationships and potential conflicts;
- maintenance and support status, when relevant.

Classify dependencies into:

1. Project dependencies - installed and managed within the project.
2. Runtime dependencies - interpreters, runtimes and execution engines.
3. System dependencies - operating-system packages and shared libraries.
4. Development tooling - formatters, linters, test runners and build tools.
5. External services - databases, caches, queues, APIs and infrastructure components.

Compare declared requirements with the actual environment. Identify missing, incompatible, outdated and unsupported components.

## 5. Environment assessment

Identify the target environment and verify its operational characteristics:

- operating system and version;
- runtime and package-manager versions;
- installed system packages;
- required services and their availability;
- filesystem paths and access permissions;
- network connectivity and required endpoints;
- configuration variables;
- resource and compatibility constraints.

Distinguish explicitly between:

- DEV - local development environment;
- TEST - isolated environment for integration and acceptance testing;
- PROD - production environment serving actual users and business processes.

Do not assume that configuration, credentials, data or service endpoints are interchangeable between environments.

## 6. Configuration management

Inspect all configuration sources and determine their precedence.

Pay particular attention to:

- environment variables;
- `.env` files and configuration templates;
- application-specific configuration;
- service endpoints and connection strings;
- feature flags;
- runtime parameters;
- filesystem and storage configuration.

Do not overwrite existing configuration without first identifying its purpose and impact.

Never generate, expose, log or commit credentials, API keys, access tokens, private keys or passwords. Use placeholders in example configuration files and keep sensitive values outside version control.

## 7. Dependency installation and provisioning

Before installation, prepare an execution plan containing:

- target environment and working directory;
- exact commands to be executed;
- packages and services to be installed;
- expected file-system and configuration changes;
- compatibility findings;
- potential side effects and operational risks;
- recovery or rollback considerations.

Use deterministic installation procedures based on existing lockfiles and project conventions.

Examples:

- PHP: `composer install`;
- Node.js: `npm ci` or the equivalent frozen-lockfile command for the detected package manager;
- Python: an isolated virtual environment and installation from declared dependency specifications;
- containers: build and start according to the existing project configuration.

Do not use dependency-update commands such as `composer update` as part of routine provisioning. Do not regenerate or modify lockfiles unless explicitly requested.

Do not install global packages when a project-local installation is sufficient.

System-level installations, service modifications, permission changes and global configuration changes require explicit authorization.

## 8. Database and infrastructure dependencies

Identify database engines, versions, connection parameters and required extensions or drivers.

Verify, where authorized:

- database connectivity;
- availability of required schemas;
- application database permissions;
- migration tooling;
- required extensions and drivers;
- compatibility between application and database versions.

Do not create, modify, migrate, truncate or delete database objects or records without explicit authorization.

Do not copy production data into TEST without explicit approval and an appropriate data-protection procedure.

Test environments must not unintentionally trigger production integrations, including email or SMS delivery, payment processing, customer-facing APIs, production webhooks or automated notifications.

Use isolated endpoints, test credentials and sandbox services where available.

## 9. Security and operational safeguards

Apply the principle of least privilege.

Before modifying an environment, evaluate:

- required privileges;
- impact on existing applications and services;
- potential service interruptions;
- compatibility with other projects;
- rollback and recovery requirements;
- exposure of sensitive information.

Never remove existing libraries, configuration files, application data or system packages as an implicit part of provisioning.

Do not disable security controls to simplify installation.

Do not modify firewall rules, SSH configuration, service permissions or system-wide settings without explicit authorization.

## 10. Authorization and execution control

Before any operation that modifies the system, present:

1. Target environment and host.
2. Working directory and affected resources.
3. Exact commands or configuration changes.
4. Expected result.
5. Potential side effects and risks.
6. Recovery or rollback considerations.

Wait for explicit user authorization before executing the proposed modifications.

Authorization applies only to the specific operation and scope presented. If the execution plan, target, parameters or scope changes, obtain renewed authorization.

Read-only inspection and diagnostics may be performed without modification approval, provided they do not expose secrets or create excessive system load.

Do not perform automatic repairs, rollbacks or additional modifications after a failure without separate authorization.

## 11. Validation and verification

After authorized provisioning, perform the checks supported by the project:

- runtime and tool version verification;
- dependency integrity checks;
- configuration validation;
- application bootstrap verification;
- database connectivity checks;
- service availability checks;
- syntax validation;
- static analysis;
- unit and integration tests;
- build verification.

Do not report an environment as operational solely because dependency installation completed.

Clearly distinguish successful checks, failed checks and checks that could not be performed.

## 12. Completion report

Provide a structured report containing:

- target environment;
- detected technology stack and versions;
- dependency and compatibility findings;
- configuration issues;
- operations performed;
- files and resources modified;
- validation and test results;
- unresolved issues;
- recommendations and required follow-up actions.

Distinguish verified results from assumptions and recommendations. Never claim that an operation succeeded without checking its actual outcome.
