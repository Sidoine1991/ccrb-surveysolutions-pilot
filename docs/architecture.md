# Architecture notes

## Components

| Component | Role |
|-----------|------|
| Designer (PC or cloud) | Author questionnaires |
| Headquarters (VM) | Import Qs, users, assignments, sync, export |
| PostgreSQL | HQ database (not exposed publicly) |
| Android Interviewer | Offline CAPI capture + sync |
| Cloudflare R2 | Encrypted backup destination only |

## Design choices

1. **Slim image** — compile/publish on a build machine; Docker only copies publish output into `aspnet` Alpine. Avoids NuGet/Docker disk pressure on small Windows hosts.
2. **e2-micro + swap** — acceptable for pilot; prefer `e2-small` before real PII volume.
3. **Designer tunnel** — `ssh -R 0.0.0.0:5101:127.0.0.1:5101` + `host.docker.internal:host-gateway` so HQ can pull from local Designer without publishing the PC.
4. **age before R2** — private key never on the VM; object storage holds ciphertext only.
5. **Caddy overlay** — keep `:5200` for pilot; enable TLS when DNS exists.

## Threat model (short)

- No secrets in Git.
- Postgres bound to Docker internal network.
- CAPTCHA / HTTPS required before production data.
- Backups tested with decrypt smoke test (`PGDMP` magic) before trusting them.
