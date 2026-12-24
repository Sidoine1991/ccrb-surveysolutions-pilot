# Self-hosted Survey Solutions

<p align="center">
  <a href="README.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="README.en.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

### The toolkit for **any organization** to run its own Headquarters, surveys, and field ops — without depending on the mothership.

[![Live demo](https://img.shields.io/badge/Live-Demo_HQ-0B6E4F?style=for-the-badge&logo=googlecloud&logoColor=white)](http://35.229.73.172:5200/)
[![APK](https://img.shields.io/badge/Download-Interviewer_APK-1B4F72?style=for-the-badge&logo=android&logoColor=white)](http://35.229.73.172:5200/primary/Download)
[![Reproduce](https://img.shields.io/badge/Docs-Reproducibility_guide-111827?style=for-the-badge)](docs/en/reproduce.md)
[![License](https://img.shields.io/badge/License-MIT-2563EB?style=for-the-badge)](LICENSE)

[Survey Solutions](https://docs.mysurvey.solutions/) (World Bank) is open source — but **running it yourself** end-to-end needs real engineering: a viable Docker image, Postgres, Designer import, field accounts, Android sync, encrypted backups, ops on a small VM.

This repository shows exactly that: an **industrialized chain** around the Survey Solutions source, so you can install **your** server and run **your** surveys autonomously.

> This is not a product fork “instead of” the World Bank.  
> It is the **production-readiness kit**: architecture, deployment business logic, and a reproducibility guide for other developers.

<p align="center">
  <a href="docs/en/reproduce.md"><strong>Reproducibility guide →</strong></a>
  &nbsp;·&nbsp;
  <a href="docs/en/architecture.md">Architecture</a>
  &nbsp;·&nbsp;
  <a href="docs/en/why-this-stack.md">Why this stack</a>
  &nbsp;·&nbsp;
  <a href="http://35.229.73.172:5200/Account/LogOn">Live demo</a>
</p>

---

## The thesis

Many organizations (NGOs, agricultural projects, institutes, local governments) need **offline** CAPI collection, rich questionnaires, and team orchestration — without SaaS lock-in, and without rewriting an app from scratch.

| Need | What this kit delivers |
|------|------------------------|
| Sovereignty of active data | HQ + Postgres on **your** infrastructure |
| Independent authoring | Local Designer → import into **your** HQ (SSH tunnel) |
| Real field work | Android Interviewer, assignments, windowed sync |
| Tight budget | Low-cost VM, slim Docker image, *age* backups → object storage |
| Reproducibility | Scripts + docs so another developer can rebuild the same stack |

Sample questionnaires (contract monitoring, agronomic trials, etc.) are only **validation cases**. The product is the **deployment arsenal**.

---

## What this repo demonstrates (engineering)

```text
✓  Host-side publish → slim Alpine image (no heavy NuGet multi-stage in Docker)
✓  Compose HQ + PostgreSQL 16 (internal network, Postgres not public)
✓  Local Designer → cloud HQ tunnel (import without exposing the PC)
✓  Accounts / assignments / Interviewer sync (full field workflow)
✓  Encrypted age backups → Cloudflare R2 (private key off the VM)
✓  HTTPS-ready (Caddy overlay) as soon as DNS exists
✓  Ops on constrained VMs (RAM, swap, disk, start/stop schedule)
```

---

## Architecture

```text
                    Your PC
              Designer / WebTester
                      │
              SSH reverse :5101
                      ▼
┌─────────────────────────────────────────────┐
│  Your VM / server                           │
│                                             │
│   Docker Compose                            │
│   ├─ PostgreSQL 16     (internal network)   │
│   └─ Headquarters      → :5200 (or TLS)     │
│   Caddy (optional)     → :80 / :443         │
└──────────────────▲──────────────────────────┘
                   │ CAPI sync
          Android Interviewer

  Backups  ·  pg_dump + AppData  →  age  →  object storage
```

Design choices: [docs/en/architecture.md](docs/en/architecture.md)

---

## Live demo (validation instance)

Public **demo** instance (test data only). Accounts: **on request** — no secrets in this repo.

| Access | Link |
|--------|------|
| **Headquarters** | [http://35.229.73.172:5200/](http://35.229.73.172:5200/) |
| **Interviewer APK** | [Download](http://35.229.73.172:5200/primary/Download) |
| **Sync URL** | `http://35.229.73.172:5200` |

The VM may be stopped outside sync windows (cost). GCP IP is **ephemeral**. HTTP for now; HTTPS once DNS is ready.

---

## Screenshots

<p align="center">
  <img src="docs/screenshots/01-hq-overview.png" alt="Headquarters overview" width="48%" />
  <img src="docs/screenshots/03-surveys-statuses.png" alt="Surveys and statuses" width="48%" />
</p>
<p align="center">
  <em>HQ overview · Campaign statuses</em>
</p>

<p align="center">
  <img src="docs/screenshots/04-questionnaires.png" alt="Questionnaires" width="48%" />
  <img src="docs/screenshots/07-assignments.png" alt="Assignments" width="48%" />
</p>
<p align="center">
  <em>Imported questionnaires · Interviewer assignments</em>
</p>

---

## Reproduce it yourself

Follow the **[reproducibility guide](docs/en/reproduce.md)**:

1. Build the slim image (`docker/Dockerfile.hq-from-publish`)
2. Deploy Compose on your VM (`deploy/gcp-pilot/`)
3. Connect Designer (local or cloud) → import your questionnaires
4. Create supervisors / interviewers → assignments → Android sync
5. Configure encrypted backups (`deploy/r2/`)
6. Enable TLS when you have a domain

---

## Repository layout

```text
deploy/gcp-pilot/     HQ + Postgres Compose, HTTPS overlay, .env.example
deploy/r2/            Encrypted backup script + env example
docker/               Dockerfile.hq-from-publish (slim runtime)
docs/                 French docs (default)
docs/en/              English docs
docs/screenshots/     UI captures (no credentials)
```

**Intentionally excluded:** passwords, R2 keys, *age* private keys, production `.env`.

---

## Stack

| Layer | Technology |
|-------|------------|
| Application | Survey Solutions Headquarters (ASP.NET) |
| Data | PostgreSQL 16 |
| Containers | Docker Compose · custom HQ image |
| Cloud (demo) | Google Compute Engine |
| Edge TLS | Caddy 2 |
| Backup | `age` + `rclone` → object storage |
| Field | Survey Solutions Interviewer (Android) |

---

## Credits & license

- [Survey Solutions](https://github.com/surveysolutions) — World Bank Group (upstream licence).
- Scripts & docs in this repo: **MIT** — [LICENSE](LICENSE).
- Screenshots / demo: pilot instance, fictional / test accounts.

---

## Author

**YEBADOKPO Sidoine Kolaole**  
Full-stack / platform engineering — OSS industrialization for autonomous organizations

[GitHub](https://github.com/Sidoine1991) · [LinkedIn](https://www.linkedin.com/in/sidoineko)

---

<p align="center">
  <sub>Self-hosted Survey Solutions toolkit · architecture · field workflow · reproducibility</sub>
</p>
