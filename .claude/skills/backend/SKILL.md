---
name: backend
description: PHP backend engineering standards for PHP 8+, HTTP endpoints, APIs, business logic, validation, authentication, authorization, error handling and secure server-side application development.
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
- Use PHP 8+ or the version declared by the project.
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

## 4. Application security
Assess and mitigate, as applicable:
- SQL injection (coordinate query construction with the database skill);
- XSS and context-appropriate output encoding;
- CSRF;
- IDOR and broken access control;
- session fixation and session hijacking;
- path traversal and command injection;
- unsafe file uploads;
- sensitive-data exposure.

Store secrets outside source control. Exclude credentials, tokens and sensitive personal data from logs and exception messages. Apply least privilege to service accounts and filesystem permissions.

A test environment containing production-derived data must not send email/SMS or invoke production customer integrations. Use isolated endpoints, sandbox credentials and explicit test-mode configuration.

## 5. Integrations and side effects
- Inspect existing integration clients and retry/idempotency behavior before modifying external calls.
- Set explicit timeouts and handle network failures.
- Do not silently change payloads delivered to external consumers.
- Prevent duplicate processing where requests may be retried.
- Keep credentials and environment-specific configuration outside source code.

## 6. Git and change management
- Do not commit or push without explicit user instruction.
- Do not run destructive Git operations without explicit authorization.
- Do not add AI attribution or Co-Authored-By metadata to commits.
- Follow repository-level workflow and deployment requirements in CLAUDE.md.

## 7. Verification and delivery
- Run PHP syntax checks on modified PHP files.
- Run relevant automated tests that are available and safe.
- Review error handling, authorization boundaries and edge cases.
- Verify compatibility with the actual runtime and project architecture.
- Report exactly which checks were executed; never claim an unrun test succeeded.

## Core rule
Understand the existing backend architecture and operational constraints before changing code. Optimize for correctness, security, maintainability and minimal change scope.
