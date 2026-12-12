---
name: cgc-devops
description: DevOps and infrastructure operations for Linux servers, SSH, networking, DNS, TLS certificates, web servers, Docker, CI/CD, deployments, monitoring, backups and environment configuration.
metadata:
  owner: CGC
  package: claude-global-config
---

# DevOps and Infrastructure Standards

## 1. Discover the environment first
- Inspect the repository, deployment documentation, scripts and existing infrastructure before proposing commands or changing configuration.
- Identify the operating system, distribution/version, package manager, runtime versions, service manager, web server, reverse proxy, container runtime and deployment mechanism actually in use.
- Verify host aliases, DNS names, environment and target paths from project configuration. Never guess a production host or infer that similarly named hosts are interchangeable.
- Distinguish DEV, TEST, STAGING and PROD. Confirm the target before any operation that could affect availability or data.
- Prefer existing automation and infrastructure-as-code over undocumented manual changes. Do not introduce a second deployment mechanism.

## 2. SSH and remote command execution
- Use the project's configured SSH aliases, identities, bastions and access controls. Do not print private keys, passwords, tokens or secret files.
- Start with read-only diagnostics when investigating a system. Check command availability and platform-specific syntax before relying on it.
- Treat remote commands as potentially impactful. Before service restarts, package changes, permission changes, file edits, firewall changes or other state changes, show the exact host and command and obtain the approval required by CLAUDE.md.
- Avoid broad wildcards, ambiguous paths, unbounded recursive commands and shell expansion that could exceed the approved scope.
- Do not chain destructive or state-changing commands into an opaque one-liner. Keep operations inspectable and independently verifiable.
- Do not assume SSH access itself authorizes a change.

## 3. Linux services and system administration
- Inspect service status, logs, configuration and dependencies before changing a service.
- Use the service manager and package manager appropriate to the detected distribution.
- Before changing service configuration, validate syntax with the service's supported checker where available.
- Consider startup ordering, dependencies, resource limits, file ownership, permissions, SELinux/AppArmor and systemd sandboxing as applicable.
- For restarts or reloads, identify the affected service and expected impact. Verify health and logs afterward.
- Avoid unplanned OS upgrades, kernel changes, package removals or broad permission changes.

## 4. Networking, DNS and TLS
- Inspect current DNS records, authoritative nameservers, TTLs, routing, firewall rules and reverse-proxy configuration before proposing changes.
- Distinguish DNS propagation from local resolver/cache behavior. Verify results against authoritative and public resolvers where appropriate.
- For TLS, verify hostname coverage, certificate chain, validity dates, key/certificate match, supported protocols and renewal mechanism.
- Never expose private keys or certificate passwords. Do not replace a certificate or alter DNS/firewall settings without explicit approval.
- Consider service dependencies and propagation/rollback timing for DNS, IP, proxy and certificate changes.

## 5. Containers and deployment
- Inspect existing Dockerfiles, Compose files, container orchestration and CI/CD workflows before modifying them.
- Pin or constrain versions deliberately; avoid unreviewed `latest` tags in repeatable production deployments.
- Use health checks, graceful shutdown, resource limits, persistent-volume planning and explicit environment configuration where supported.
- Do not bake secrets into images, build arguments, source files or logs.
- Keep deployment artifacts reproducible and environment-specific configuration external to the image.
- For deployments, identify the exact commit/artifact, target environment, changed services, migration dependencies, expected downtime and verification steps.
- Follow the global approval rules. Do not commit, push, deploy, restart or promote environments without the required explicit authorization.

## 6. CI/CD and release engineering
- Reuse the project's current CI/CD platform and workflow conventions.
- Separate build, automated tests, security/static checks, artifact creation, deployment and post-deployment verification.
- Do not put production credentials in repository files or expose them in job output.
- Use protected environments and scoped credentials where available.
- Do not run database migrations automatically in CI/CD; follow the explicit database approval process.
- Ensure failed health checks or deployment steps stop promotion. Do not report a release as successful until the deployed version and service health are verified.

## 7. Monitoring, logs and reliability
- Use existing monitoring, metrics, logs and alerting before introducing new agents or services.
- Investigate CPU, memory, disk, I/O, network, process and application-level symptoms using bounded diagnostics.
- Check disk capacity, inode usage, certificate expiry, service health, backup status and relevant error rates when diagnosing reliability issues.
- Avoid logging secrets, access tokens, session identifiers or unnecessary personal data.
- For recurring failures, identify the root cause rather than masking symptoms with blind restarts or unbounded retries.
- Consider timeouts, retry limits, backoff, idempotency and graceful degradation for distributed services.

## 8. Backups and recovery
- Identify what is backed up, where backups are stored, retention, encryption, access controls and last successful run.
- Do not assume a backup is valid merely because a job reports success. Use documented integrity checks and restore tests where authorized.
- Before high-risk infrastructure changes, identify the relevant recovery point and restoration procedure.
- A rollback of application code does not automatically restore infrastructure configuration, persistent volumes or database state.
- Never create, overwrite, delete or restore backups, or initiate recovery operations, without the explicit approval required by CLAUDE.md.

## 9. Performance and capacity
- Measure actual resource usage and bottlenecks before changing infrastructure.
- Consider application latency, throughput, concurrency, CPU, memory, disk I/O, network, database load and container limits together.
- Avoid solving application inefficiency solely by increasing server resources without investigating the cause.
- Validate capacity changes against expected workload and monitor after implementation.

## 10. Verification and handover
- Verify configuration syntax before applying changes where supported.
- After an approved change, check service status, logs, health endpoints, DNS/TLS behavior and deployed version as relevant.
- Record the host, environment, commands executed, observed result and any remaining risk.
- Clearly distinguish completed operations from recommendations and unverified assumptions.

## Core rule
Operate infrastructure predictably and reversibly. Discover the real environment, prefer repeatable automation, minimize service impact, obtain approval for state changes and verify every operation.
