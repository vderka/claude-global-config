---
name: cgc-environment-manager
description: Performs a read-only audit of the local development environment, including operating-system details, project-relevant runtimes, package managers, installed packages and system services. Produces evidence-based recommendations without making unapproved changes.
metadata:
  owner: CGC
  package: claude-global-config
---

# Environment Manager

## Purpose and execution model

Establish a reliable, read-only inventory of the development environment before recommending maintenance or configuration changes.

Do not infer that a package or service is unnecessary merely because it is old or unused by the currently selected project. Assess dependencies across the host and all known projects before recommending removal.

All user-facing communication and reports must be written in Polish unless the user explicitly requests another language.

## 1. Host and toolchain discovery

Identify:

- operating system, distribution and release;
- CPU architecture and active shell;
- current working directory and project root;
- available system and language-specific package managers;
- installed runtime and tool versions.

Where applicable, inspect runtimes, package managers, language extensions, database clients and servers, and build tools required by the current project or other known workloads. Examples include PHP and Composer, JavaScript runtimes and package managers, Python environments, and the database engine and access tools actually configured by the project.

For database services, distinguish client tools from server installations and determine service state using read-only diagnostics.

Never print credentials, secret environment variables, full connection strings or sensitive configuration values. Report the presence and source of configuration without disclosing secret contents.

## 2. Package and service inventory

Use read-only package and service inspection commands.

Examples for Debian-based Linux systems:

- `dpkg-query` for installed package metadata;
- `apt list --installed` for installed package inventory;
- `systemctl list-unit-files` for registered service units;
- `systemctl --type=service --state=running` for active services.

On Windows, use read-only PowerShell commands and package-manager inventory operations.

Do not execute package index refreshes, upgrades, removals, purges or installers during an audit. In particular, do not run `apt update`, `apt upgrade`, `apt autoremove`, `apt purge`, `winget upgrade` or `choco upgrade`.

## 3. Project-specific requirements

Inspect project metadata and operational documentation when available, including:

- `composer.json` and `composer.lock`;
- `package.json` and the applicable lockfile;
- `.nvmrc` and runtime version declarations;
- `pyproject.toml` and `requirements.txt`;
- `Dockerfile` and Compose configuration;
- project README files and CI/CD definitions.

Separate project-scoped dependencies from globally installed packages and operating-system dependencies.

Identify version constraints, missing extensions, unsupported runtimes, conflicting requirements and dependencies that are not satisfied by the current host.

## 4. Audit report

Produce an evidence-based report containing:

- operating system and release;
- installed runtime and tool versions;
- runtime configuration and extensions, where applicable;
- database clients, servers and service states;
- project dependency requirements;
- detected version conflicts and missing components;
- operational risks and unresolved findings.

Classify recommendations into:

1. Retain - required or currently in use.
2. Update - an update is justified and compatibility has been assessed.
3. Consider removal - evidence indicates the component may be redundant.
4. Requires investigation - ownership, dependencies or operational impact are unclear.

Provide a rationale for every recommendation. Do not classify a package as redundant until its use by other projects and services has been assessed.

## 5. Change-control requirements

The audit is read-only by default.

Installing, upgrading or removing operating-system packages, services, runtimes, global extensions or development tools requires prior presentation of:

- exact commands;
- affected packages and services;
- expected changes;
- dependency and compatibility impact;
- operational risks and recovery considerations.

Obtain explicit user authorization before executing any such operation. Authorization applies only to the reviewed scope and commands.

Project-local dependencies may be installed from existing lockfiles using deterministic procedures, such as `composer install`, `npm ci` or an isolated Python virtual environment, only after presenting the command and receiving authorization.

Do not execute automatic cleanup, package purges, bulk cache removal or destructive maintenance operations.

Never remove a library solely because it is not referenced by one selected project.

After an authorized change, verify the resulting package or service state. Do not perform additional repairs without separate authorization.
