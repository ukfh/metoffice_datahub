# Liquibase database setup

The Liquibase changelogs in `processed` and `staging` apply the DDL from
`sql/processed` and `sql/staging` to the corresponding databases on `pidata02`.
Each directory contains `createTable.sql` and `createViews.sql` formatted SQL
changelogs, plus a small XML root changelog to include them in dependency order.
The original SQL files remain in `sql/`; the `db_setup` changelogs are the
Liquibase-managed copies, with one changeset per DDL statement.

The target databases (`STAGING` and `PROCESSED`) must already exist. Liquibase
also needs MySQL Connector/J on its classpath and an account permitted to create
tables, views, and Liquibase's tracking tables in each database.

On Linux, copy `liquibase-credentials.example.sh` to
`liquibase-credentials.sh` in this directory, edit the copy with your
credentials, and source it before running Liquibase:

```sh
cp db_setup/liquibase-credentials.example.sh db_setup/liquibase-credentials.sh
${EDITOR:-vi} db_setup/liquibase-credentials.sh
. db_setup/liquibase-credentials.sh
```

The credentials file is excluded by `.gitignore`. Keep it local and never
commit or share it. The example contains placeholders only. Alternatively,
set `LIQUIBASE_COMMAND_USERNAME` and `LIQUIBASE_COMMAND_PASSWORD` in the
environment yourself. Restrict access to your local credentials file with
`chmod 600 db_setup/liquibase-credentials.sh`.

Then validate, preview, and apply each database independently:

```sh
liquibase --defaults-file=db_setup/liquibase-staging.properties validate
liquibase --defaults-file=db_setup/liquibase-staging.properties update-sql
liquibase --defaults-file=db_setup/liquibase-staging.properties update

liquibase --defaults-file=db_setup/liquibase-processed.properties validate
liquibase --defaults-file=db_setup/liquibase-processed.properties update-sql
liquibase --defaults-file=db_setup/liquibase-processed.properties update

liquibase --defaults-file=db_setup/liquibase-reference.properties validate
liquibase --defaults-file=db_setup/liquibase-reference.properties update-sql
liquibase --defaults-file=db_setup/liquibase-reference.properties update
```

The staging and processed changelogs are tracked separately in their respective
databases. Table creation is idempotent and does not drop existing tables. The
staging weather table uses the typed definition consumed by `ingestOldData.sh`;
its duplicate definition in the original SQL files is represented once in the
Liquibase changelog. View changesets rerun when their SQL changes.

The staging views use MySQL's `JSON_TABLE` and common table expressions, so
MySQL 8.0 or later is required. Review the `update-sql` output before applying
changes to a populated database; Liquibase records pre-existing tables as
applied but does not reconcile their definitions.

## Reference database

Create the `REFERENCE` database manually on `pidata02` before using its
Liquibase configuration. `db_setup/reference/createTable.sql` creates the
`geohash` table, and the reference changelog loads
`geohash/geohash_with_names.csv`. The load changeset clears and reloads the
table whenever Liquibase detects that the CSV contents have changed; run
`liquibase --defaults-file=db_setup/liquibase-reference.properties update` to
apply the reload. The CSV is read from the repository-relative path shown in
the changelog, so keep that file present when running Liquibase.
