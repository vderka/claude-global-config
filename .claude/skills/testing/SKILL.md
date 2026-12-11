---
name: testing
description: Software testing strategy and quality engineering for test planning, unit tests, integration tests, API tests, end-to-end tests, regression testing, test automation, fixtures, mocks and CI quality gates.
---

# Testing and Quality Engineering Standards

## 1. Understand the system and choose the right tests
- Inspect the application's architecture, runtime, existing test framework, test commands, fixtures and CI configuration before adding or changing tests.
- Reuse the project's current testing tools and conventions. Do not add a framework or dependency when existing tools can cover the requirement.
- Identify the behavior and risk being tested, including relevant users, roles, permissions, integrations, data states and failure paths.
- Prefer the smallest test scope that gives meaningful confidence, then add broader integration or end-to-end coverage where risk warrants it.
- Do not rewrite application code solely to satisfy a brittle test; determine whether the test or implementation violates the intended contract.

## 2. Test design
- Test observable behavior and public contracts rather than private implementation details.
- Cover normal cases, boundary conditions, invalid input, missing data, authorization failures, dependency failures and relevant concurrency scenarios.
- Use clear Arrange / Act / Assert structure or the established project equivalent.
- Keep tests deterministic, isolated, readable and independent of execution order.
- Use descriptive names that explain the scenario and expected outcome.
- Avoid tests that merely repeat implementation logic or assert incidental formatting unless formatting is the requirement.

## 3. Unit tests
- Test focused business rules and pure logic in isolation where practical.
- Keep mocks and stubs limited to external boundaries; do not mock every internal method.
- Verify meaningful outcomes and side effects, including that prohibited side effects do not occur.
- Include boundary values, null/empty values, invalid states and error handling where relevant.
- Avoid excessive coupling to private methods, call order or internal class structure.

## 4. Integration and API tests
- Verify interactions between application layers and real infrastructure components when practical, using isolated test resources.
- Test API request validation, response schema, status codes, authentication, authorization and backward compatibility.
- Include database constraints, transaction behavior, serialization and error handling in relevant integration tests.
- Stub external services or use their official sandbox environments; never let ordinary tests trigger real customer communications, payments or production integrations.
- Ensure test data is isolated, repeatable and cleaned up only within the test-owned scope.

## 5. End-to-end and UI tests
- Cover critical user journeys and high-value workflows rather than attempting to automate every visual detail.
- Verify loading, empty, success, validation, forbidden, expired-session and error states where applicable.
- Check keyboard accessibility, responsive behavior and role/permission-specific UI behavior when relevant.
- Prefer stable selectors and user-visible behavior over brittle selectors tied to DOM implementation.
- Capture useful diagnostics on failure without exposing credentials, tokens or sensitive data.

## 6. Regression and change-impact testing
- Before modifying existing behavior, identify the current behavior and the regression risks from the global change-impact rules.
- Add or update tests for the bug or requirement so the test would fail before the fix and pass after it, when feasible.
- For shared components, APIs, schemas and common services, identify and test representative consumers.
- Preserve existing behavior unless a change is explicitly required. Test both the new behavior and important unaffected behavior.
- For fixes, include a regression test that reproduces the original failure whenever practical.

## 7. Test data, fixtures and environments
- Use synthetic or purpose-built test data by default. Keep fixtures minimal and representative.
- Never assume a production-derived dataset is safe for outbound integrations. Test environments must use isolated endpoints, sandbox credentials and explicit test mode.
- Do not modify production data to create test cases. Production read-only diagnostics are not a substitute for isolated tests.
- Make setup and teardown explicit, scoped and safe. Never use broad cleanup commands or truncate shared databases as routine test cleanup.
- Do not place secrets or unnecessary personal data in fixtures, snapshots, logs or test reports.

## 8. Performance, reliability and security testing
- Add performance tests when latency, throughput, concurrency or resource usage is a material requirement.
- Use representative workload sizes and record the environment and measurement conditions; avoid treating noisy one-off timings as proof.
- Test retry behavior, idempotency, timeout handling and partial failures for asynchronous or distributed workflows where relevant.
- Include security-focused cases for authentication, authorization, input validation, injection, session handling and resource ownership as applicable.
- Keep load and stress tests away from production unless a separately approved, controlled plan explicitly authorizes them.

## 9. Running tests and reporting
- Discover and use the project's documented test commands. Run targeted tests first, then broader relevant suites when practical.
- Run syntax checks, static analysis, linting and build checks when configured and relevant.
- Do not silently skip failing tests, weaken assertions or change expected results just to obtain a green run.
- If a test cannot run because of missing dependencies, unavailable services, environment limits or unsafe side effects, state the reason.
- Report exact commands or test suites run, pass/fail/skip counts when available, failures and remaining coverage gaps.
- Never claim that tests passed if they were not executed. Distinguish test results from manual inspection.

## Core rule
Tests should provide reliable evidence that required behavior works and existing behavior remains intact. Favor deterministic, meaningful coverage over test volume or superficial green checks.
