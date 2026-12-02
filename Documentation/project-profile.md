# Setup progress and decisions

Your AI assistant fills this in as you go, so you can stop and pick up later. Never put passwords, tokens or data here: this file is committed to Git.

## Progress

| Phase | Status | Notes |
|---|---|---|
| Welcome and Flyway check | done | Flyway Enterprise 13.8.0, signed in; Flyway Desktop already installed |
| About your database | done | SQL Server, AdventureWorks2016 sample |
| Sandbox databases created | done | Via manual restores (dataless backup not possible, see below) |
| Flyway connected (`flyway.toml`) | done | SQL login, same for all 6 envs, set via Flyway Desktop |
| Schema model captured | done | 71 tables, 20 views, 11 functions, 10 procedures, 6 UDTs, 6 XML schema collections, 5 schemas |
| Baseline set (Test and Prod marked) | done | Baseline script B001__Baseline.sql; Test and Prod baselined at 001 |
| First migration generated | done | V002__AddMiddleInitial.sql + U002 undo; self-check passed (no differences) |
| Workflows tried (deploy, check, undo, drift) | done | User tried the workflow page at their own pace |
| Pipeline (optional) | not started | |
| Wrap-up | not started | |

## Choices

| Question | Answer |
|---|---|
| Starting point (new sandbox / existing project: its folder, target and report environments) | New sandbox |
| Database platform (SQL Server / Oracle / PostgreSQL / MySQL / other: name it) | SQL Server |
| Server kind (machine or VM / Azure SQL MI / Azure SQL Database / other) | SQL Server 2022 in a local Docker container (`mssql-db`), reached as `localhost` |
| Sign-in (Windows / SQL or database login) | SQL login, same login for all 6 environments |
| Source (database on the server / backup or dump file / sample) | AdventureWorks2016 sample backup |
| Large or complex? | No |
| Baseline method (Backup as Baseline / Data Pump / baseline script) | Baseline script (Backup as Baseline failed: see decision log) |
| Baseline backup or dump file (path as the server sees it) | n/a - using a baseline script instead |
| Database names | Sample_Dev, Sample_Test, Sample_Prod, Sample_Shadow, Sample_Check, Sample_Build |
| Things Flyway ignores (filters) | |
| Pipeline (tool; on this machine or the team's; where the code and the pipeline file live) | |

## Decision log

Format: `YYYY-MM-DD - decision - why`
2026-12-01 - Switched from Backup as Baseline to a baseline script - the SQL Server container's data folder is bind-mounted from a Windows path, which doesn't support the sparse files DBCC CLONEDATABASE needs for a database snapshot (error 1823 / OS error 31). shadow, Check and Build use provisioner = "clean" instead of "backup".
2026-12-01 - Excluded full-text objects (AW2016FullTextCatalog, and the demo procedure uspSearchCandidateResumes which queries CONTAINSTABLE/FREETEXTTABLE directly) via Filter.scpf, and set ignoreFullTextIndexing = true - this SQL Server container is missing the Full-Text Search component.
2026-12-01 - Learned diff generate needs "-diff.rebuild=true" to force shadow to reprovision when only a baseline (not a versioned migration) changes; otherwise Flyway skips rebuilding shadow if its recorded version already matches.
