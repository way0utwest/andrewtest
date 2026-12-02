# Flyway sandbox setup — chat log

A saved transcript of the Flyway sandbox setup session, recorded on request.

---

**User:** start

**Assistant:** I'll check where things stand before we begin. Everything here is fresh — no environments set up, no schema model, no migrations yet. Let's begin properly.

Welcome! Here's what we'll do:
- Set up Flyway on a copy of your own database's structure (no data), on a server you control. Nothing touches your real databases.
- By the end, you'll have a Flyway project and a migration Flyway wrote for you, ready for you to try deploying, checking, drift and undo yourself. A pipeline is an optional extra.
- Progress is saved, so you can stop any time, and questions are welcome at any point.

*(User chose: No, let's set one up)*

Flyway's installed, but it's showing Community Edition and isn't signed in — Backup as Baseline needs Enterprise.

Please run this in your own terminal (it opens a browser to sign in with the Redgate account that holds your Enterprise licence):
```powershell
flyway auth -IAgreeToTheEula
```

---

**User:** done

**Assistant:** Flyway's installed and ready (Enterprise, signed in). Flyway Desktop is also already installed, so that's available whenever you want it — just say *desktop*.

Now, about your database:

*(User chose: SQL Server)*

Good, SQL Server — this sandbox fully supports it.

Flyway and later the pipeline's runner run on this computer, so the sandbox databases need to go on a server this computer can reach. Let me check for SQL Server here first.

No SQL Server found on this computer (`US-LT-STEVEJ`).

*(User: server_name=localhost, SQL login)*

Something is listening on port 1433 (likely SQL Server in a container or a differently-named instance), so `localhost` with a SQL login should work. Let's confirm your access directly.

Please connect to `localhost` with your SQL login in SSMS or Azure Data Studio and run this, then tell me the results:
```sql
SELECT @@SERVERNAME AS server_name, IS_SRVROLEMEMBER('sysadmin') AS is_admin;
```

---

**User:** I get these results: mssql-db	1

**Assistant:** Connected and you're an admin (`is_admin = 1`) on `mssql-db`. Now let's pick the database to copy.

*(User chose: I'd rather use a sample database)*

Let's use Microsoft's AdventureWorks sample — I'll start the download in your browser. It works on every SQL Server this script supports (2016 SP2 and later).

I've started the download of `AdventureWorks2016.bak` in your browser.

Once it's finished downloading, please:
1. Move the file into SQL Server's default backup folder on `mssql-db`.
2. Tell me *done*, or paste the exact file name if it's not exactly `AdventureWorks2016.bak`.

---

**User:** done

**Assistant:** Good. A couple more quick questions.

*(User chose: not large/complex)*

Good — AdventureWorks is a modest sample, so this should be a nice easy first run.

Now for names: I'll call the sandbox databases AdventureWorks_Dev, _Test, _Prod, _Shadow, _Check and _Build.

*(User confirmed the names)*

Great. Now let's fill in and run the database-creation script.

I've filled in `Scripts/CreateSandboxDatabases.sql` with:
- `@SourceBackupFile` = `AdventureWorks2016.bak`
- `@Prefix` = `AdventureWorks`
- `@BaselineBackupFile` = `AdventureWorks_FlywayBaseline.bak`

Now please open it in SSMS or Azure Data Studio, connect to `mssql-db`, and run the whole script. Success ends with "Done." in the Messages tab.

---

**User:** this script doesn't work. What databases do I need?

**Assistant:** *(switched to the troubleshoot skill)* Let's find the exact cause. What error text did the script give you — the message in the Messages tab in SSMS?

---

**User:**
```
Database cloning for 'AdventureWorks_FlywayTempSource' has started with target as 'AdventureWorks_FlywayStructureCopy'.
Msg 1823, Level 16, State 2, Line 1
A database snapshot cannot be created because it failed to start.
Msg 1823, Level 16, State 8, Line 1
A database snapshot cannot be created because it failed to start.
Msg 5149, Level 16, State 3, Line 1
MODIFY FILE encountered operating system error 31(A device attached to the system is not functioning.) while attempting to expand the physical file '/var/opt/mssql/data/AdventureWorks_FlywayTempSource_1.mdf_MSSQL_DBCC26'.
```

**Assistant:** I found it. Your SQL Server container's data folder is bind-mounted from a Windows path (`/mnt/c/Data/SQL2022/data`), and that filesystem doesn't support the sparse files SQL Server needs to create a database snapshot — which is exactly what `DBCC CLONEDATABASE` (the dataless-backup step) relies on internally. That's error 31.

*(User chose: Switch to a baseline script instead)*

Good — here's the plan: since `DBCC CLONEDATABASE` can't run on this filesystem, we'll skip the dataless-backup step entirely. Instead, I'll have you restore the AdventureWorks backup directly into Dev, Test and Prod (sample data only, nothing sensitive), and Flyway will later write the baseline as a SQL script instead of restoring a stripped-down backup.

*(Provided a SQL script to restore the backup directly as Dev/Test/Prod plus empty Shadow/Check/Build.)*

---

**User:** I can manually restore this a few times. I've restored as a db Sample_Dev. What other dbs do I need?

**Assistant:** No problem — sounds like you're using `Sample` as the prefix instead of `AdventureWorks`. Just to confirm: should all six be named `Sample_Dev`, `Sample_Test`, `Sample_Prod`, `Sample_Shadow`, `Sample_Check`, `Sample_Build`?

If so, you still need to create Sample_Test and Sample_Prod (restore the backup again), and the three empty scratch databases (Sample_Shadow, Sample_Check, Sample_Build).

---

**User:** 1

**Assistant:** Got it — using `Sample` as the prefix. Please go ahead and restore Test and Prod, and create the three empty scratch databases. Say *done* once all five are in place.

---

**User:** done

**Assistant:** All six sandbox databases are ready. I added all six environments to `flyway.toml`, pointing at `localhost` with the `Sample_*` databases. Since you use a SQL login, I opened Flyway Desktop and copied the project path to your clipboard, and walked through setting credentials there (stored safely in git-ignored `flyway.user.toml`, never in project files).

---

**User:** done

**Assistant:** Flyway Desktop already saved credentials for all six environments. Connected to `Sample_Dev`, no migrations yet — exactly as expected.

Captured your database's structure into `schema-model/`: 71 tables, 20 views, 11 functions, 10 procedures, 6 user-defined types, 6 XML schema collections, 5 schemas, a DDL trigger, an extended property, and a full-text catalog. No unexpected permissions turned up.

*(User confirmed the schema looked right.)*

Wrote the baseline as `migrations/B001__Baseline.sql` (a baseline script, since Backup as Baseline wasn't possible here). Baselined Test and Prod at version 001.

Now for your first migration — make one small, harmless change in Dev. Want me to write a sample SQL script?

---

**User:** write sample script

**Assistant:** I'll add a simple nullable column:
```sql
ALTER TABLE Person.Person ADD MiddleInitial nvarchar(1) NULL;
```

---

**User:** done

**Assistant:** Captured the change (just `Person.Person`, as expected). Generating the migration hit two issues along the way, worked through in turn:

1. **Missing Full-Text Search.** The SQL Server container is missing the Full-Text Search component, so the baseline script failed trying to create AdventureWorks' full-text catalog, and separately a demo stored procedure (`uspSearchCandidateResumes`) that queries `CONTAINSTABLE`/`FREETEXTTABLE` directly. Fixed by excluding both via `Filter.scpf` and setting `ignoreFullTextIndexing = true` in `flyway.toml` (with your OK).
2. **MiddleInitial baked into the baseline.** Regenerating the baseline after the full-text fix accidentally folded the `MiddleInitial` column into the starting point instead of keeping it as a separate migration, leaving Test/Prod out of step. Fixed by asking you to temporarily drop the column, regenerating a clean baseline matching Test/Prod's actual structure, then re-adding the column so it became a proper migration.
3. Also needed `-diff.rebuild=true` to force Flyway to reprovision the shadow database, since it otherwise skipped rebuilding when the recorded version already matched.

Flyway wrote `migrations/V002__AddMiddleInitial.sql` (adds the column, refreshes dependent views) and `migrations/U002__AddMiddleInitial.sql` (the undo script). Self-check passed: "No differences found" — the baseline plus V002 rebuilds the schema model exactly.

Now you're ready to try the everyday workflows yourself: deploy, check, drift and undo, via https://documentation.red-gate.com/fd/flyway-poc-worfkflow-325421946.html (target = Test, version = 002).

*(User declined opening Flyway Desktop for now.)*

---

**User:** done

**Assistant:** Great! *(asked which workflows were tried; user cancelled the question)* No worries — let's move on. Nice work getting a full Flyway sandbox running end-to-end on AdventureWorks, despite a couple of environment quirks along the way.

*(User declined setting up a pipeline for now.)*

No problem. Here's where things stand:

**Your sandbox:**
- A Flyway Enterprise project on `AdventureWorks2016` sample data, running against a SQL Server container (`mssql-db`), with `Sample_Dev`, `Sample_Test`, `Sample_Prod`, `Sample_Shadow`, `Sample_Check` and `Sample_Build`.
- A baseline script (`migrations/B001__Baseline.sql`) instead of Backup as Baseline — your container's filesystem couldn't create the database snapshot that needs.
- Full-text search objects filtered out (`Filter.scpf`) — this container is missing the Full-Text Search component.
- Your first real migration: `V002__AddMiddleInitial.sql` and its undo script, written entirely by Flyway, self-check passed.
- You tried the deploy/check/drift/undo workflow page yourself.

All progress and decisions are saved in `Documentation/project-profile.md`.

Worth remembering: this was a sandbox on sample data. For your real databases, you'd build the project with your DBAs and your Redgate SE, taking the baseline from your actual production structure.

---

**User:** can we save this chat log?

**Assistant:** *(this file)*
