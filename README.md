# Self-hosted Survey Solutions

<p align="center">
  <a href="README.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="README.en.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

### L’arsenal pour que **toute organisation** déploie son Headquarters, ses enquêtes et son terrain — sans dépendre de la maison mère.

[![Live demo](https://img.shields.io/badge/Live-Demo_HQ-0B6E4F?style=for-the-badge&logo=googlecloud&logoColor=white)](http://35.229.73.172:5200/)
[![APK](https://img.shields.io/badge/Download-Interviewer_APK-1B4F72?style=for-the-badge&logo=android&logoColor=white)](http://35.229.73.172:5200/primary/Download)
[![Reproduce](https://img.shields.io/badge/Docs-Fiche_reproductibilité-111827?style=for-the-badge)](docs/reproduce.md)
[![License](https://img.shields.io/badge/License-MIT-2563EB?style=for-the-badge)](LICENSE)

[Survey Solutions](https://docs.mysurvey.solutions/) (Banque mondiale) est open source — mais **le faire tourner chez soi**, de bout en bout, demande de l’ingénierie : image Docker viable, Postgres, import Designer, comptes terrain, sync Android, backups chiffrés, ops sur petite VM.

Ce dépôt montre exactement ça : une **chaîne industrialisée** autour du code source Survey Solutions, pour que vous installiez **votre** serveur et pilotiez **vos** enquêtes en autonomie.

> Ce n’est pas un fork produit « à la place » de la Banque mondiale.  
> C’est le **kit de mise en production** : architecture, logique métier de déploiement, et fiche de reproductibilité pour un autre développeur.

<p align="center">
  <a href="docs/reproduce.md"><strong>Fiche technique reproductibilité →</strong></a>
  &nbsp;·&nbsp;
  <a href="docs/architecture.md">Architecture</a>
  &nbsp;·&nbsp;
  <a href="docs/problematique-et-choix.md">Pourquoi cette stack</a>
  &nbsp;·&nbsp;
  <a href="http://35.229.73.172:5200/Account/LogOn">Démo live</a>
</p>

---

## La thèse

Beaucoup d’organisations (ONG, projets agricoles, instituts, collectivités) ont besoin de collecte CAPI **offline**, de questionnaires riches et d’un pilotage d’équipe — sans être enfermées dans un SaaS tiers, et sans réécrire une app from scratch.

| Besoin | Réponse de ce kit |
|--------|-------------------|
| Souveraineté des données actives | HQ + Postgres sur **votre** infrastructure |
| Conception indépendante | Designer local → import vers **votre** HQ (tunnel SSH) |
| Terrain réel | Interviewer Android, assignments, sync par fenêtres |
| Budget serré | VM low-cost, image Docker mince, backups *age* → object storage |
| Reproductibilité | Scripts + docs pour qu’un autre dev refasse la même chose |

Les questionnaires d’exemple (contrats FIPA, essais biofertilisants, etc.) ne sont que des **cas de validation**. Le produit, c’est l’**arsenal de déploiement**.

---

## Ce que ce repo démontre (ingénierie)

```text
✓  Publish hors Docker → image Alpine mince (pas de multi-stage NuGet lourd)
✓  Compose HQ + PostgreSQL 16 (réseau interne, Postgres non exposé)
✓  Tunnel Designer local → HQ cloud (import sans publier le PC)
✓  Comptes / assignments / sync Interviewer (parcours métier complet)
✓  Backups chiffrés age → Cloudflare R2 (clé privée hors VM)
✓  HTTPS prêt (overlay Caddy) dès qu’un DNS existe
✓  Ops sur VM contrainte (RAM, swap, disque, schedule start/stop)
```

---

## Architecture

```text
                    Votre PC
              Designer / WebTester
                      │
              SSH reverse :5101
                      ▼
┌─────────────────────────────────────────────┐
│  Votre VM / serveur                         │
│                                             │
│   Docker Compose                            │
│   ├─ PostgreSQL 16     (réseau interne)     │
│   └─ Headquarters      → :5200 (ou TLS)     │
│   Caddy (optionnel)    → :80 / :443         │
└──────────────────▲──────────────────────────┘
                   │ sync CAPI
          Android Interviewer

  Backups  ·  pg_dump + AppData  →  age  →  object storage
```

Détail des choix : [docs/architecture.md](docs/architecture.md)

---

## Démo live (instance de validation)

Instance publique de **démonstration** (données de test). Comptes : **sur demande** — aucun secret dans ce dépôt.

| Accès | Lien |
|-------|------|
| **Headquarters** | [http://35.229.73.172:5200/](http://35.229.73.172:5200/) |
| **APK Interviewer** | [Télécharger](http://35.229.73.172:5200/primary/Download) |
| **URL sync** | `http://35.229.73.172:5200` |

La VM peut être arrêtée hors fenêtres de sync (coût). IP GCP **éphémère**. HTTP aujourd’hui ; HTTPS dès DNS.

---

## Aperçu

<p align="center">
  <img src="docs/screenshots/01-hq-overview.png" alt="Headquarters overview" width="48%" />
  <img src="docs/screenshots/03-surveys-statuses.png" alt="Surveys and statuses" width="48%" />
</p>
<p align="center">
  <em>Pilotage HQ · Statuts de campagne</em>
</p>

<p align="center">
  <img src="docs/screenshots/04-questionnaires.png" alt="Questionnaires" width="48%" />
  <img src="docs/screenshots/07-assignments.png" alt="Assignments" width="48%" />
</p>
<p align="center">
  <em>Questionnaires importés · Assignments enquêteurs</em>
</p>

---

## Reproduire chez vous

Suivre la **[fiche technique de reproductibilité](docs/reproduce.md)** :

1. Build image mince (`docker/Dockerfile.hq-from-publish`)
2. Déployer Compose sur votre VM (`deploy/gcp-pilot/`)
3. Brancher Designer (local ou cloud) → importer vos questionnaires
4. Créer superviseurs / enquêteurs → assignments → sync Android
5. Configurer backups chiffrés (`deploy/r2/`)
6. Activer TLS quand vous avez un domaine

---

## Contenu du dépôt

```text
deploy/gcp-pilot/     Compose HQ + Postgres, overlay HTTPS, .env.example
deploy/r2/            Script backup chiffré + exemple d’env
docker/               Dockerfile.hq-from-publish (runtime mince)
docs/                 Docs FR (défaut) + bascule EN
docs/en/              English docs
docs/screenshots/     Captures UI (sans identifiants)
```

**Volontairement exclus :** mots de passe, clés R2, clés privées *age*, `.env` de production.

---

## Stack

| Couche | Technologie |
|--------|-------------|
| Application | Survey Solutions Headquarters (ASP.NET) |
| Données | PostgreSQL 16 |
| Conteneurs | Docker Compose · image HQ custom |
| Cloud (démo) | Google Compute Engine |
| Edge TLS | Caddy 2 |
| Backup | `age` + `rclone` → object storage |
| Terrain | Survey Solutions Interviewer (Android) |

---

## Crédits & licence

- [Survey Solutions](https://github.com/surveysolutions) — World Bank Group (licence upstream).
- Scripts & docs de ce dépôt : **MIT** — [LICENSE](LICENSE).
- Captures / démo : instance pilote, comptes fictifs / test.

---

## Auteur

**YEBADOKPO Sidoine Kolaole**  
Full-stack / platform engineering — industrialisation d’OSS pour organisations autonomes

[GitHub](https://github.com/Sidoine1991) · [LinkedIn](https://www.linkedin.com/in/sidoineko)

---

<p align="center">
  <sub>Self-hosted Survey Solutions toolkit · architecture · métier · reproductibilité</sub>
</p>
