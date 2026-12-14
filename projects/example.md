# example — project notes

<!-- Copy to projects/<repo-name>.md. Durable facts only: what the next session needs to act correctly. -->

## What it is

- Client, product, who decides; the repo's upstream and our fork.

## Run and test

- Start the stack: `docker compose up -d` (takes ~3 min; ready when `curl -s localhost:8080/health` says UP).
- Tests: `./gradlew test --tests '*Loan*'`; the full suite takes 40 min, so run it only before a PR.

## Conventions

- Branch `feature/<TICKET>-<slug>`; commit subject `<TICKET>: <what>`.

## Traps

- `Connection refused` on port 5432 right after start: the DB takes ~20 s longer than the app; wait, don't debug.
