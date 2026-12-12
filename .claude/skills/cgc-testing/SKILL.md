---
name: cgc-testing
description: Software testing strategy and quality engineering for test planning, unit tests, integration tests, API tests, end-to-end tests, regression testing, test automation, fixtures, mocks and CI quality gates.
metadata:
  owner: CGC
  package: claude-global-config
---

# Testing and Quality Engineering Standards

## 1. Understand the system and choose the right tests
- Inspect the application's architecture, runtime, existing test framework, test commands, fixtures and CI configuration before adding or changing tests.
- Reuse the project's current testing tools and conventions. Do not add a framework or dependency when existing tools can cover the requirement.
- Identify the behavior and risk being tested, including relevant users, roles, permissions, integrations, data states and failure paths.
- Prefer the smallest test scope that gives meaningful confidence, then add broader integration or end-to-end coverage where risk warrants it.
- Do not rewrite application code solely to satisfy a brittle test; determine whether the test or implementation violates the intended contract.

## 2. Proportional testing - avoid overengineering
- Keep the number and scope of tests proportional to the risk, complexity and impact of the change. The goal is sufficient confidence, not maximum test count or coverage percentage.
- Before creating a test, inspect the existing suite and reuse or extend an existing relevant test. Do not create a new test file, test class, fixture, helper, mock layer or test framework when a small addition to existing tests is sufficient.
- Do not create a separate test for every method, trivial getter/setter, line of code, UI element or implementation detail. Group closely related assertions into a small number of clear scenario-based tests where that remains readable.
- Avoid duplicate tests that verify the same behavior through slightly different paths without adding meaningful coverage.
- Do not add unit, integration, API and end-to-end tests for the same behavior by default. Choose the narrowest test level that provides reliable evidence; add multiple levels only when each catches a distinct risk.
- For a small, low-risk change, prefer a focused existing test or an appropriate syntax/lint/build check. Do not build an elaborate test suite for a trivial change, documentation-only update or simple presentation adjustment.
- Do not add test-only abstractions, elaborate fixtures, excessive mocks, test data generators or setup infrastructure unless repeated use and real complexity justify them.
- Before adding many tests, explain the uncovered risks and why the proposed quantity and test levels are necessary. Prefer a concise test plan and implement only what materially improves confidence.
- Do not chase arbitrary 100% coverage or coverage thresholds at the expense of maintainability. Prioritize critical business rules, failure modes, security boundaries and regression-prone behavior.

## 3. Test design
- Test observable behavior and public contracts rather than private implementation details.
- Cover normal cases, boundary conditions, invalid input, missing data, authorization failures, dependency failures and relevant concurrency scenarios.
- Use clear Arrange / Act / Assert structure or the established project equivalent.
- Keep tests deterministic, isolated, readable and independent of execution order.
- Use descriptive names that explain the scenario and expected outcome.
- Avoid tests that merely repeat implementation logic or assert incidental formatting unless formatting is the requirement.

## 4. Unit tests
- Test focused business rules and pure logic in isolation where practical.
- Keep mocks and stubs limited to external boundaries; do not mock every internal method.
- Verify meaningful outcomes and side effects, including that prohibited side effects do not occur.
- Include boundary values, null/empty values, invalid states and error handling where relevant.
- Avoid excessive coupling to private methods, call order or internal class structure.

## 5. Integration and API tests
- Verify interactions between application layers and real infrastructure components when practical, using isolated test resources.
- Test API request validation, response schema, status codes, authentication, authorization and backward compatibility.
- Include database constraints, transaction behavior, serialization and error handling in relevant integration tests.
- Stub external services or use their official sandbox environments; never let ordinary tests trigger real customer communications, payments or production integrations.
- Ensure test data is isolated, repeatable and cleaned up only within the test-owned scope.

## 6. End-to-end and UI tests
- Cover critical user journeys and high-value workflows rather than attempting to automate every visual detail.
- Verify loading, empty, success, validation, forbidden, expired-session and error states where applicable.
- Check keyboard accessibility, responsive behavior and role/permission-specific UI behavior when relevant.
- Prefer stable selectors and user-visible behavior over brittle selectors tied to DOM implementation.
- Capture useful diagnostics on failure without exposing credentials, tokens or sensitive data.

## 7. Regression and change-impact testing
- Before modifying existing behavior, identify the current behavior and the regression risks from the global change-impact rules.
- Add or update tests for the bug or requirement so the test would fail before the fix and pass after it, when feasible.
- For shared components, APIs, schemas and common services, identify and test representative consumers.
- Preserve existing behavior unless a change is explicitly required. Test both the new behavior and important unaffected behavior.
- For fixes, include a regression test that reproduces the original failure whenever practical.

## 8. Test data, fixtures and environments
- Use synthetic or purpose-built test data by default. Keep fixtures minimal and representative.
- Never assume a production-derived dataset is safe for outbound integrations. Test environments must use isolated endpoints, sandbox credentials and explicit test mode.
- Do not modify production data to create test cases. Production read-only diagnostics are not a substitute for isolated tests.
- Make setup and teardown explicit, scoped and safe. Never use broad cleanup commands or truncate shared databases as routine test cleanup.
- Do not place secrets or unnecessary personal data in fixtures, snapshots, logs or test reports.

## 9. Performance, reliability and security testing
- Add performance tests when latency, throughput, concurrency or resource usage is a material requirement.
- Use representative workload sizes and record the environment and measurement conditions; avoid treating noisy one-off timings as proof.
- Test retry behavior, idempotency, timeout handling and partial failures for asynchronous or distributed workflows where relevant.
- Include security-focused cases for authentication, authorization, input validation, injection, session handling and resource ownership as applicable.
- Keep load and stress tests away from production unless a separately approved, controlled plan explicitly authorizes them.

## 10. Running tests and reporting
- Discover and use the project's documented test commands. Run targeted tests first, then broader relevant suites when practical.
- Run syntax checks, static analysis, linting and build checks when configured and relevant.
- Do not silently skip failing tests, weaken assertions or change expected results just to obtain a green run.
- If a test cannot run because of missing dependencies, unavailable services, environment limits or unsafe side effects, state the reason.
- Report exact commands or test suites run, pass/fail/skip counts when available, failures and remaining coverage gaps.
- Never claim that tests passed if they were not executed. Distinguish test results from manual inspection.

## Core rule
Tests should provide reliable evidence that required behavior works and existing behavior remains intact. Favor deterministic, meaningful coverage over test volume or superficial green checks.
