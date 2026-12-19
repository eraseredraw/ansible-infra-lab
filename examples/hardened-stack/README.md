# Hardened container stack — reference example

A small reusable reference for a three-service web stack (app + database + cache):
Docker Compose, a GitLab CI deploy pipeline, and two shell helpers. The point is
not the app — it is the operational decisions that are usually omitted from
tutorial compose files.

## Design notes

### Persistence

- `db_data` and `cache_data` are named volumes. Data lives outside the
  container, so recreating a container does not destroy it.
- Image tags are pinned (`mariadb:10.11.13`, `redis:7.4.1-alpine`) rather than
  `latest`. A silent major upgrade on the next pull is a data-loss event, and an
  unpinned image cannot be rolled back.

### Deploy behaviour

- The deploy recreates only `app` with `up -d --no-deps`. It never runs
  `compose down`, so the database and cache stay up.
- Every service has a healthcheck and `depends_on: condition: service_healthy`.
  `up -d` means "started", not "ready"; `wait-healthy.sh` polls the real Docker
  status before migrations run.
- `scripts/backup.sh` takes a `--single-transaction` dump before migration and
  keeps 14 days of compressed backups.
- The production job is `when: manual`, deploys by `$CI_COMMIT_SHORT_SHA`, and
  has a separate manual `rollback:production` job pinned to an explicit tag.

### Exposure and secrets

- Database and cache ports are not published; they sit on an `internal: true`
  network with no route out.
- Redis runs with `--requirepass` and AOF persistence on.
- No password is stored in git. All values come from `.env`, which is
  gitignored; `.env.example` contains placeholders only.
- Registry login uses `--password-stdin`, so the password never appears in
  `ps` or CI logs. In a real setup, prefer a secret manager and a dedicated
  least-privilege DB user instead of root.

## Local check

```sh
cp .env.example .env      # replace placeholders
docker compose config -q
docker compose config     # confirm secrets come from .env, not from tracked files
```

The repository CI runs the same `docker compose config -q` check plus
`shellcheck` on the scripts.

## Day-to-day commands

```sh
make check                              # validate config, no services needed
make deploy SERVICE=app                 # recreate one service, wait for healthy
make backup                             # dump before a migration
make restore FILE=backups/db-20261219.sql.gz
make status
make logs SERVICE=database
```

`restore.sh` asks for an explicit `YES` before replacing the database: a backup
that has never been restored is only a hypothesis.

## See also

- [ansible-infra-lab](https://github.com/eraseredraw/ansible-infra-lab) — host
  and network automation playbooks.
- [terraform-lab](https://github.com/eraseredraw/terraform-lab) — VPC and EKS
  modules validated with OpenTofu.
- [k8s-lab](https://github.com/eraseredraw/k8s-lab) — Kubernetes probes, PDB,
  HPA and default-deny NetworkPolicy.
