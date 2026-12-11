---
name: database
description: Database engineering standards for MariaDB, MySQL and Microsoft SQL Server, including PDO access, SQL design, query safety, schema changes, migrations, indexing, transactions, data integrity and performance.
---

# Database Development Standards

## 1. Engineering principles
- Inspect the existing schema, connection layer, database engine/version and application data-access patterns before changing anything.
- Preserve existing naming, schema and table-prefix conventions.
- Target the database versions actually used by the project.
- Prefer narrowly scoped, backward-compatible changes.
- Do not introduce a new ORM, migration framework or connection abstraction without a demonstrated requirement.

## 2. Database connectivity
### MariaDB / MySQL
- Use PDO unless the project already standardizes on another supported abstraction.
- Configure exception-based error handling and appropriate character encoding.
- Use `utf8mb4` for character data unless the existing schema imposes a justified alternative.
- Use the existing connection/configuration mechanism; do not hardcode credentials.

### Microsoft SQL Server
- Use the existing connection layer, such as PDO_SQLSRV or the `sqlsrv` extension.
- Preserve SQL Server-specific data types, syntax and semantics.
- Do not introduce a second connection abstraction without a demonstrated requirement.

## 3. SQL safety
- Use prepared statements for all parameterized values.
- Never concatenate untrusted input into SQL statements.
- SQL identifiers (table/column names and sort directions) cannot generally be bound as values; map them through strict allowlists.
- Validate and normalize inputs before persistence.
- Apply least-privilege database accounts.
- Avoid exposing SQL text, credentials or internal database errors to end users.

## 4. Data integrity and transactions
- Use transactions for multi-step writes when required to preserve consistency and supported by the storage engine.
- Consider foreign keys, unique constraints, nullability and referential integrity explicitly.
- Preserve compatibility with existing records, consumers and application workflows.
- Avoid implicit type conversions and ambiguous date, time or numeric representations.
- Before modifying a schema, inspect dependent tables, foreign keys, indexes, views, triggers, stored procedures and application queries.

## 5. Query design and performance
- Consider indexes based on actual filtering, joining and ordering patterns.
- Review query execution plans for performance-sensitive queries.
- Avoid N+1 access patterns and unnecessary full-table scans.
- Select only required columns and use pagination for large result sets.
- Evaluate index write overhead and storage cost; do not add indexes speculatively.
- Check locking, isolation level and concurrency implications for critical operations.

## 6. Migrations and data-changing operations
A database change may be delivered through a versioned SQL migration, SSH execution, an application console or an administrative tool. Select the mechanism already used by the project; do not impose a new migration workflow without justification.

Before executing a schema or data modification, present:
1. Target environment, host and database.
2. Exact SQL statements or commands.
3. Expected row and object scope.
4. Expected application impact and potential downtime.
5. Data-integrity and compatibility risks.
6. Backup, recovery and rollback considerations.

Execution requires explicit user authorization. Authorization is limited to the exact operation, parameters and environment presented. Any change in target, command, scope or parameters requires renewed authorization.

- Do not execute migrations automatically in CI/CD.
- Do not perform an automatic rollback or additional corrective operation without separate authorization.
- After execution, inspect the resulting database state and report the verified outcome.
- Never claim success based solely on a successful command exit code.

## 7. Encoding and localization
- Use UTF-8 consistently across application connections, source files and data exchange.
- Preserve Polish-language content and locale-specific formatting where required.
- Keep date/time storage formats consistent with the data model; distinguish storage representation from presentation format.
- Do not change existing column encodings or collations without a verified need and an approved migration plan.

## 8. Verification and delivery
- Validate SQL syntax against the target database engine/version.
- Run migrations and tests only in an explicitly authorized, appropriate environment.
- Inspect schema and data after approved changes.
- Review query plans and constraints where relevant.
- Report the exact checks performed and their results.

## Core rule
Understand the existing schema, data dependencies and operational constraints before changing the database. Prioritize data integrity, query safety, performance and recoverability.
