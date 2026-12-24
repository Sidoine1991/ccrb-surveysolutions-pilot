<p align="center">
  <a href="../reproduce.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="reproduce.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

# Technical guide — reproducibility

For **any developer** who wants to install **their own** Survey Solutions Headquarters, deploy surveys, and operate them **without depending on Survey Solutions cloud / the mothership**.

This repo does not claim ownership of Survey Solutions (© World Bank Group). It ships the **surrounding engineering**: slim Docker image, Compose, encrypted backups, Designer tunnel, field ops.

---

## 1. What you get

| Capability | Detail |
|------------|--------|
| Self-hosted HQ | Custom HQ container + PostgreSQL 16 |
| Local authoring | Designer on your PC → import into **your** HQ |
| Field | Interviewer APK → CAPI sync to your server |
| Backups | `pg_dump` + AppData → **age** encrypt → object storage (e.g. R2) |
| Controlled cost | Low-cost VM + power-on windows (24/7 not required) |

---

## 2. Prerequisites

- Build machine: .NET SDK (aligned with upstream Survey Solutions), Node (HQ frontend), Docker
- Linux VM/server: Docker + Compose, ≥ 1 GB RAM (2 GB+ recommended), ≥ 20 GB disk
- Optional object storage (R2 / S3) + **age** key (private key off the server)
- Android device for Interviewer tests

Use upstream Survey Solutions source plus this repo’s scripts (`deploy/`, `docker/`).

---

## 3. Build chain (slim image)

Goal: **do not** build NuGet/frontend *inside* Docker on a constrained machine.

1. Restore / build the HQ frontend (npm) per the Survey Solutions repo.
2. `dotnet publish` Headquarters binaries **on the host** (or CI).
3. `Dockerfile.hq-from-publish`: copy publish output into an `aspnet` Alpine image → tag e.g. `org-hq:pilot`.
4. `docker save` / load the image onto the target VM.

Result: light runtime, reproducible builds, less Docker disk pressure.

---

## 4. Deploy Headquarters

1. Copy `deploy/gcp-pilot/` (or equivalent) to the VM.
2. Fill `.env` from `.env.example` (DB, HQ secrets, public URL).
3. `docker compose up -d` → Postgres (internal network) + HQ exposed (e.g. `:5200`).
4. Finish HQ installation in the browser (admin).
5. Firewall: open only the HQ port (and 80/443 if using Caddy).

**Local Designer → HQ:** SSH reverse tunnel (`-R …:5101:127.0.0.1:5101`) so the HQ container can reach your Designer without exposing the PC.

---

## 5. Deploy a survey (business workflow)

```text
Designer (design + verify)
        → Template import on HQ
        → Supervisor / Interviewer accounts
        → Assignments (quantity, responsible)
        → Interviewer sync (download)
        → Offline collection
        → Sync (submit)
        → Export / status monitoring on HQ
```

Field / Designer caveats:

- Geo / list cascades: categories + `ParentValue`; **no enablement** on cascade children (Designer rule).
- Rosters sized by an integer (row count).
- `IsAnswered` validations for required fields.
- Media (photo / signature): plan sync volume on small VMs.

---

## 6. Backups & recovery

1. `deploy/r2/` script (or S3 adapter): Postgres dump + AppData → **age** → upload.
2. Private key **only** off the VM (operator vault).
3. Decrypt smoke test before trusting backups.
4. Weekly cron recommended; test a full restore at least once.

---

## 7. Minimum security before real data

- [ ] HTTPS (Caddy / reverse proxy) + DNS name
- [ ] Secrets out of Git; `.env` mode 600
- [ ] Postgres not publicly exposed
- [ ] Strong field passwords; never in the public README
- [ ] Encrypted backups tested
- [ ] Enough VM capacity (avoid OOM on micro instances in production)

---

## 8. Customize for *your* organization

Replace sample questionnaires with **your** forms:

1. Design / import from Designer.
2. Create supervisors + interviewers under **your** hierarchy.
3. Named assignments.
4. Brief the field (APK, sync URL, windows if the VM is scheduled).

The live pilot in this repo is a **demonstration**: any organization can reproduce the same architecture.

---

## 9. Licence

- Survey Solutions: upstream World Bank Group licence.
- Scripts / docs in this repo: MIT (see `LICENSE`), unless noted otherwise.

← [English README](../../README.en.md) · [Français](../reproduce.md)
