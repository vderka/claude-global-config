---
name: cgc-backend
description: PHP backend engineering standards for supported PHP runtimes, HTTP endpoints, APIs, business logic, validation, authentication, authorization, error handling and secure server-side application development.
metadata:
  owner: CGC
  package: claude-global-config
---

# Backend Development Standards

## 1. Engineering principles
- Inspect the existing application architecture, dependencies, data flow and conventions before changing code.
- Preserve established patterns and make narrowly scoped, backward-compatible changes.
- Target the PHP/runtime/framework versions actually supported by the project.
- Use `declare(strict_types=1);` and explicit types where compatible with the codebase.
- Keep responsibilities separated: controllers handle transport concerns, services implement business rules, and repositories/data-access layers handle persistence.
- Avoid unnecessary abstractions, hidden global state and side effects.

## 2. PHP implementation
- Use the PHP version and language features declared and supported by the project.
- Follow existing namespaces, autoloading, dependency injection and formatting conventions.
- Prefer small, cohesive functions and classes with explicit inputs and outputs.
- Handle exceptions at appropriate application boundaries; do not suppress errors indiscriminately.
- Validate file paths and uploaded-file metadata before filesystem operations.
- Use secure password hashing APIs and constant-time comparisons where appropriate.
- Preserve configured timezone, locale and encoding behavior.

## 3. HTTP, APIs and input validation
Treat all external input as untrusted, including query parameters, request bodies, cookies, headers, uploaded files and external service responses.
- Validate and normalize input on the server before applying business rules.
- Enforce authorization independently of frontend visibility.
- Use appropriate HTTP methods, status codes and consistent response formats.
- Handle malformed payloads, missing fields, unsupported content types and unexpected downstream responses.
- Avoid leaking stack traces, secrets, SQL details or internal infrastructure in client-facing errors.
- Keep API contracts backward-compatible unless a breaking change is explicitly requested.

## 4. Authentication, sessions and authorization
- Distinguish authentication (who the user is) from authorization (what the user may do).
- Inspect and reuse the project's established identity provider and authentication architecture before implementing login. Support local authentication, SSO/OIDC/SAML or external identity providers only as required by the project.
- Use secure password hashing (for example PHP `password_hash()` with a supported modern algorithm) and `password_verify()`; never store plaintext or reversibly encrypted passwords.
- Implement secure session lifecycle controls: regenerate session ID after authentication and privilege changes, invalidate sessions on logout, enforce idle/absolute timeouts where required, and use Secure, HttpOnly and appropriate SameSite cookie settings over HTTPS.
- Protect state-changing browser requests against CSRF. Apply rate limiting and abuse controls to login, MFA, password reset and other sensitive endpoints.
- Design password reset and account recovery as expiring, single-use, securely generated token flows. Do not reveal whether an account exists.
- Support MFA/2FA and SSO according to project requirements; do not invent or weaken identity-provider policy.
- Enforce authorization on every protected server-side request and at the resource/object level. Never rely on hidden buttons, frontend route guards or client-supplied role names.
- Prefer explicit permissions/capabilities and policy checks for sensitive operations. Roles should group permissions, not replace resource ownership and contextual checks.
- Apply least privilege and deny by default. Check tenant, organization, ownership and record scope to prevent IDOR/BOLA and cross-tenant access.
- Keep role/permission definitions centralized and consistent across backend, frontend and database. Avoid scattering hard-coded role-name checks throughout the application.
- Log security-relevant events (login success/failure, logout, MFA changes, password reset, role/permission changes and denied sensitive access) without logging passwords, tokens, session IDs or other secrets.
- Audit administrative role and permission changes and protect audit records from unauthorized modification.

## 5. Application security
Assess and mitigate, as applicable:
- SQL injection (coordinate query construction with the `cgc-database` skill);
- XSS and context-appropriate output encoding;
- CSRF;
- IDOR/BOLA and broken access control;
- session fixation and session hijacking;
- path traversal and command injection;
- unsafe file uploads;
- sensitive-data exposure.

Store secrets outside source control. Exclude credentials, tokens and sensitive personal data from logs and exception messages. Apply least privilege to service accounts and filesystem permissions.

A test environment containing production-derived data must not send email/SMS or invoke production customer integrations. Use isolated endpoints, sandbox credentials and explicit test-mode configuration.

## 6. Integrations and side effects
- Inspect existing integration clients and retry/idempotency behavior before modifying external calls.
- Set explicit timeouts and handle network failures.
- Do not silently change payloads delivered to external consumers.
- Prevent duplicate processing where requests may be retried.
- Keep credentials and environment-specific configuration outside source code.

## 7. Git and change management
- Do not commit or push without explicit user instruction.
- Do not run destructive Git operations without explicit authorization.
- Do not add AI attribution or Co-Authored-By metadata to commits.
- Follow repository-level workflow and deployment requirements in CLAUDE.md.

## 8. Verification and delivery
- Run PHP syntax checks on modified PHP files.
- Run relevant automated tests that are available and safe.
- Test authorization boundaries, including anonymous users, authenticated users without permission, users with permission and cross-tenant/resource access where applicable.
- Review error handling, session lifecycle, authorization boundaries and edge cases.
- Verify compatibility with the actual runtime and project architecture.
- Report exactly which checks were executed; never claim an unrun test succeeded.

## Core rule
Understand the existing backend architecture and operational constraints before changing code. Optimize for correctness, security, maintainability, least privilege and minimal change scope.
## Performance and scalability
- Measure before optimizing. Use profiling, query plans, application metrics or reproducible benchmarks to identify the actual bottleneck.
- Avoid N+1 queries, unbounded result sets and repeated expensive work. Use pagination, batching and selective field retrieval where appropriate.
- Design indexes from real query patterns and verify their effect with the database engine's query plan; do not add indexes speculatively.
- Use caching only with an explicit invalidation/expiry strategy and a clear understanding of consistency requirements.
- For background or long-running work, consider queues, chunking and bounded resource usage when supported by the existing architecture.
- Set practical limits for request size, processing time and concurrency. Preserve correctness and data consistency when optimizing.
