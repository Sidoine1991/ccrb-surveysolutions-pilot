<p align="center">
  <a href="../architecture.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="architecture.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

# Architecture

## Components

| Component | Role |
|-----------|------|
| Designer (PC or cloud) | Questionnaire authoring |
| Headquarters (your VM) | Import, users, assignments, sync, export |
| PostgreSQL | HQ database (not publicly exposed) |
| Android Interviewer | Offline CAPI capture + sync |
| Object storage (e.g. R2) | Destination for **encrypted** backups only |

## Design choices

1. **Slim image** — `dotnet publish` on the build machine; Docker only copies publish output into `aspnet` Alpine. Avoids NuGet/disk pressure inside Docker.
2. **Low-cost VM + swap** — fine for a pilot; scale up before real PII volume.
3. **Designer tunnel** — `ssh -R 0.0.0.0:5101:127.0.0.1:5101` + `host.docker.internal` so HQ can pull from a local Designer without exposing the PC.
4. **age before object storage** — private key never on the VM; the bucket holds ciphertext only.
5. **Caddy as overlay** — keep the HQ port for the pilot; enable TLS once DNS exists.

## Business workflow (survey deployment)

```text
Author (Designer + verify)
  → Import on HQ
  → Hierarchy Admin → Supervisor → Interviewer
  → Assignments (quota, responsible)
  → Sync download → offline collection → sync upload
  → Status monitoring / export
```

Common Designer rules: cascades via `ParentValue`; no enablement on cascade children; rosters sized by an integer; `IsAnswered` for required answers.

## Threat model (short)

- No secrets in Git.
- Postgres on the internal Docker network.
- HTTPS + enough VM capacity before real data.
- Backups validated with a decrypt smoke test before trust.

Also see: [reproduce.md](reproduce.md) · [why-this-stack.md](why-this-stack.md)

← [English README](../../README.en.md) · [Français](../architecture.md)
