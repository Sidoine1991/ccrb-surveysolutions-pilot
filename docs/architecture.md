<p align="center">
  <a href="architecture.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="en/architecture.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

# Architecture

## Composants

| Composant | Rôle |
|-----------|------|
| Designer (PC ou cloud) | Conception des questionnaires |
| Headquarters (votre VM) | Import, utilisateurs, assignments, sync, export |
| PostgreSQL | Base HQ (non exposée publiquement) |
| Android Interviewer | Capture CAPI offline + sync |
| Object storage (ex. R2) | Destination des backups **chiffrés** uniquement |

## Choix techniques

1. **Image mince** — `dotnet publish` sur machine de build ; Docker ne copie que le publish dans `aspnet` Alpine. Évite NuGet/disk pressure dans Docker.
2. **VM low-cost + swap** — acceptable en pilote ; monter en gamme avant volume PII réel.
3. **Tunnel Designer** — `ssh -R 0.0.0.0:5101:127.0.0.1:5101` + `host.docker.internal` pour que HQ tire depuis un Designer local sans publier le PC.
4. **age avant object storage** — clé privée jamais sur la VM ; le bucket ne détient que du chiffré.
5. **Caddy en overlay** — garder le port HQ pour le pilote ; activer TLS dès qu’un DNS existe.

## Logique métier (déploiement d’enquête)

```text
Concevoir (Designer + verify)
  → Importer sur HQ
  → Hiérarchie Admin → Superviseur → Enquêteur
  → Assignments (quota, responsable)
  → Sync download → collecte offline → sync upload
  → Suivi statuts / export
```

Règles Designer fréquentes : cascades via `ParentValue` ; pas d’enablement sur enfants de cascade ; rosters dimensionnés par un entier ; `IsAnswered` pour l’obligatoire.

## Menaces (court)

- Aucun secret dans Git.
- Postgres sur réseau Docker interne.
- HTTPS + capacité VM avant données réelles.
- Backups validés par smoke decrypt avant confiance.

Voir aussi : [reproduce.md](reproduce.md) · [problematique-et-choix.md](problematique-et-choix.md)

← [README FR](../README.md) · [English](en/architecture.md)
