---
name: cgc-database
description: Proactively review database-related work and investigate data integrity, query correctness and performance, transaction, migration, and persistence concerns. Use when tasks involve data models, database access, schemas, indexes, query plans, consistency, or concurrency across the project's actual data platform.
metadata:
  owner: CGC
  package: claude-global-config
---

# Database Engineering Standards

## 1. Inspect before changing
- Identify the database engine and exact version, schema, storage engine, character set, collation, timezone assumptions and connection mechanism before writing engine-specific SQL.
- Inspect existing tables, columns, indexes, constraints, views, triggers, stored procedures and migration conventions relevant to the task.
- Follow the project's existing data-access layer, naming conventions and query patterns. Do not introduce an ORM or database abstraction without a concrete need.
- Distinguish DEV, TEST and PROD explicitly. Verify the active connection and target database before any query whose result or effect depends on the environment.
- Treat the live schema as authoritative; do not rely solely on outdated documentation or ORM models.

## 2. SQL correctness and portability
- Write SQL compatible with the actual database engine and supported version. Do not assume MariaDB/MySQL and SQL Server have identical syntax or behavior.
- Qualify ambiguous column names and use explicit column lists instead of `SELECT *` in application queries.
- Use parameterized queries/prepared statements for values. Never concatenate untrusted input into SQL.
- Validate dynamic identifiers such as table names, column names and sort directions against strict allowlists; identifiers generally cannot be bound as query parameters.
- Handle NULL semantics, numeric precision, date/time boundaries, collation and character encoding deliberately.
- Preserve existing data types and semantics unless a justified change is required.

## 3. Query performance and indexing
- Inspect actual query patterns and execution plans (for example, EXPLAIN / EXPLAIN ANALYZE or SQL Server execution plans) before proposing significant optimizations.
- Check for full scans, poor selectivity, implicit conversions, non-sargable predicates, unnecessary sorting, excessive joins and N+1 access patterns.
- Design indexes around measured filters, joins, ordering and workload. Consider selectivity, composite index column order, write overhead, storage and redundant indexes.
- Avoid fetching unused columns or unbounded result sets. Use pagination or keyset pagination where appropriate and preserve deterministic ordering.
- Avoid wrapping indexed columns in functions or conversions in predicates when an equivalent sargable expression is possible.
- Measure representative workloads before and after a performance change where practical. Do not claim an optimization without evidence.

## 4. Transactions, concurrency and integrity
- Use transactions for logically atomic multi-step changes and choose transaction boundaries deliberately.
- Understand the engine's isolation level, locking behavior, deadlock handling and retry implications.
- Prevent lost updates, duplicate processing and race conditions using appropriate constraints, locking, optimistic concurrency or idempotency mechanisms.
- Prefer database-enforced integrity (primary keys, foreign keys, unique and check constraints) when compatible with the existing design and operational requirements.
- Do not disable constraints or triggers as a shortcut. If temporarily required for a controlled operation, explain the exact scope, risks and restoration checks.
- Ensure batch operations are bounded and recoverable; define behavior for partial failure.

## 5. Schema changes and migrations
- Do not change schema merely to simplify application code. First determine whether the requirement can be met using the existing schema.
- Follow the project's migration mechanism and naming/versioning conventions. Do not introduce a second migration system.
- Before proposing a migration, inspect dependencies including application code, reports, integrations, jobs, views, triggers and external consumers.
- Describe the exact DDL, affected objects, expected lock/downtime behavior, data conversion, compatibility window and deployment order.
- Consider table size, rebuild behavior, index creation strategy, replication and transaction-log impact for large production objects.
- Prefer backward-compatible expand/migrate/contract changes when old and new application versions may run concurrently.
- Provide preconditions, post-migration validation and a realistic rollback or forward-fix plan. A schema rollback may lose or invalidate data.
- Never run migrations or DDL that changes state without the explicit approval required by the global instructions.

## 6. Production data and operational access
- Production data may be inspected for legitimate diagnostics and development tasks when the target and purpose are clear.
- Before executing a production query, verify the host, database and whether the operation is read-only. Prefer bounded, selective queries and avoid unnecessary load.
- Do not expose credentials, authentication secrets or unnecessary personal data in output, logs, screenshots or generated files. Return only the fields needed for the task.
- Treat every write, delete, truncate, import, bulk update, permission change, schema change and stored-procedure execution with side effects as a state-changing operation requiring the explicit approval defined in CLAUDE.md.
- Before an approved write, show the exact SQL or operation, target, affected-row estimate, transaction/backup considerations and recovery plan. Do not broaden the approved scope.
- Do not assume a transaction or rollback can reverse DDL, external side effects or every engine-specific operation.

## 7. Data access from application code
- Reuse the project's established connection lifecycle, repository/DAO pattern and transaction handling.
- For PHP, use PDO with bound parameters for MariaDB/MySQL when that is the project's existing stack; follow the existing SQL Server driver and access layer for SQL Server.
- Handle connection failures, timeouts, deadlocks and constraint violations explicitly and consistently.
- Avoid leaking SQL text, connection details or sensitive values in client-facing errors.
- Keep database credentials in the project's approved secret/configuration mechanism, never in source control.

## 8. Verification and delivery
- Validate SQL syntax against the target engine/version where possible.
- Review execution plans and affected-row counts before high-impact queries.
- Test migrations and data transformations against representative non-production data before production execution where feasible.
- Verify row counts, constraints, key relationships and application behavior after approved changes.
- Report the exact database/engine, checks performed, query or migration outcome and any checks not performed.

## Core rule
Treat the database as a critical shared system: understand its real schema and workload, preserve data integrity, measure query performance, and make every state-changing operation deliberate, reviewed and authorized.
