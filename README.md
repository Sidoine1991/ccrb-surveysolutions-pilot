# CCR-B Collecte · Survey Solutions Pilot

### Collecte terrain offline, Headquarters cloud, backups chiffrés — industrialisé pour un budget serré.

[![Live HQ](https://img.shields.io/badge/Live-Headquarters-0B6E4F?style=for-the-badge&logo=googlecloud&logoColor=white)](http://35.229.73.172:5200/)
[![APK](https://img.shields.io/badge/Download-Interviewer_APK-1B4F72?style=for-the-badge&logo=android&logoColor=white)](http://35.229.73.172:5200/primary/Download)
[![License](https://img.shields.io/badge/License-MIT-111827?style=for-the-badge)](LICENSE)
[![Stack](https://img.shields.io/badge/Docker_%7C_GCP_%7C_Postgres_16-2563EB?style=for-the-badge&logo=docker&logoColor=white)](#stack)

Plateforme de collecte **CAPI** pour le **CCR-B** (Conseil de Concertation des Riziculteurs du Bénin) : questionnaires riches, enquêteurs Android hors ligne, pilotage HQ, sauvegardes *age* → Cloudflare R2.

Construit autour de [Survey Solutions](https://docs.mysurvey.solutions/) (Banque mondiale) — ce dépôt livre l’**ingénierie de déploiement et d’exploitation**, pas le produit upstream.

<p align="center">
  <a href="http://35.229.73.172:5200/Account/LogOn"><strong>Ouvrir le Headquarters →</strong></a>
  &nbsp;·&nbsp;
  <a href="docs/problematique-et-choix.md">Pourquoi ce choix</a>
  &nbsp;·&nbsp;
  <a href="#architecture">Architecture</a>
</p>

---

## Le pitch

Les équipes S&E n’ont pas besoin d’une app maison. Elles ont besoin d’une **chaîne qui marche sur le terrain** :

| Besoin terrain | Ce que livre ce pilote |
|----------------|------------------------|
| Formulaire hors ligne | Interviewer Android + sync quand le serveur est allumé |
| Campagnes structurées | Assignments, rôles Admin → Superviseurs → Enquêteurs |
| Questionnaires complexes | Designer / WebTester + cascade FIPA, validations, rosters |
| Budget ~ordre 2 USD/mois | VM `e2-micro`, fenêtres de sync (pas 24/7) |
| Données maîtrisées | HQ + Postgres sur **votre** VM ; backups chiffrés offsite |

> **On n’écrit pas une collecte from scratch.** On industrialise une plateforme mature : Docker mince, cloud low-cost, ops sécurisées, parcours enquêteur documenté.

---

## Essayer le pilote (live)

> Données de **test** uniquement. Comptes démo : **sur demande** (aucun secret dans ce dépôt).

| Accès | Lien |
|-------|------|
| **Headquarters** | [http://35.229.73.172:5200/](http://35.229.73.172:5200/) |
| **Connexion** | [LogOn](http://35.229.73.172:5200/Account/LogOn) |
| **APK Interviewer** | [Télécharger](http://35.229.73.172:5200/primary/Download) |
| **URL sync Android** | `http://35.229.73.172:5200` |

**Fenêtres de sync (horaire Bénin)** — dimanche · mardi · vendredi · **08:45 → 23:45**  
Hors créneau, la VM peut être arrêtée (coût). L’IP GCP est **éphémère** ; HTTP aujourd’hui, HTTPS dès qu’un DNS est branché.

---

## Aperçu produit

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

<p align="center">
  <img src="docs/screenshots/05-create-assignment.png" alt="Create assignment" width="48%" />
  <img src="docs/screenshots/02-hq-login.png" alt="HQ login" width="48%" />
</p>
<p align="center">
  <em>Création d’assignment FIPA · Écran de connexion</em>
</p>

---

## Ce que ce repo démontre

```text
✓  Image Docker mince          publish hors Docker → runtime Alpine
✓  VM GCP low-cost             e2-micro + swap, schedule start/stop
✓  Backups chiffrés            pg_dump + AppData → age → Cloudflare R2
✓  HTTPS prêt                  overlay Caddy dès qu’un domaine existe
✓  Designer → HQ               tunnel SSH reverse :5101
✓  Terrain CAPI                comptes, assignments, sync Interviewer
```

---

## Architecture

```text
                    PC métier
              Designer / WebTester
                      │
              SSH reverse :5101
                      ▼
┌─────────────────────────────────────────────┐
│  GCP  ·  ccrb-surveysolutions-pilot         │
│  e2-micro  ·  us-east1-b                    │
│                                             │
│   Docker Compose                            │
│   ├─ PostgreSQL 16     (réseau interne)     │
│   └─ Headquarters      → :5200              │
│   Caddy (optionnel)    → :80 / :443         │
└──────────────────▲──────────────────────────┘
                   │ sync CAPI
          Android Interviewer

  Backups  ·  pg_dump + AppData  →  age  →  Cloudflare R2
```

---

## Stack

| Couche | Technologie |
|--------|-------------|
| Application | Survey Solutions Headquarters (ASP.NET) |
| Données | PostgreSQL 16 |
| Conteneurs | Docker Compose · image HQ custom |
| Cloud | Google Compute Engine (`e2-micro`) |
| Edge TLS | Caddy 2 — `deploy/gcp-pilot/docker-compose.https.yml` |
| Backup | `age` + `rclone` → R2 — `deploy/r2/` |
| Terrain | Survey Solutions Interviewer (Android) |

---

## Contenu du dépôt

```text
deploy/gcp-pilot/     Compose HQ + Postgres, overlay HTTPS, .env.example
deploy/r2/            Script backup chiffré + exemple d’env
docker/               Dockerfile.hq-from-publish (image runtime mince)
docs/screenshots/     Captures UI (sans identifiants)
docs/                 Problématique, choix d’outil, ops
```

**Volontairement exclus :** mots de passe, clés R2, clés privées *age*, `.env` de production.

---

## Démarrage (vue d’ensemble)

1. Construire / charger l’image `ccrb-hq:pilot` (publish hôte → Dockerfile mince).
2. Copier `deploy/gcp-pilot/` sur la VM, renseigner `.env` depuis `.env.example`.
3. `docker compose up -d`
4. Finir l’installation HQ dans le navigateur ; importer les questionnaires depuis Designer.
5. Créer superviseur + enquêteurs ; créer les assignments ; synchroniser Interviewer.
6. Configurer `/etc/ccrb-r2-backup.env` et lancer `backup-hq-to-r2.sh`.
7. Avec un DNS : activer l’overlay Caddy et `HQ_BASE_URL=https://…`.

Détails backups : [deploy/r2/README.md](deploy/r2/README.md) · Choix d’outil : [docs/problematique-et-choix.md](docs/problematique-et-choix.md)

---

## Compétences mises en avant

- Livraison full-stack autour d’un OSS institutionnel (pas un CRUD jouet)
- Linux / Docker / Compose sur VM contrainte (RAM, swap, disque)
- Ops sécurisées : secrets hors Git, backups offsite chiffrés
- Réseau : tunnel SSH reverse Designer local → HQ cloud
- Ops terrain : APK, assignments, parcours de sync CAPI

---

## Crédits & licence

- [Survey Solutions](https://github.com/surveysolutions) — World Bank Group (licence upstream).
- Scripts & docs de ce dépôt : **MIT** — voir [LICENSE](LICENSE).
- Captures prises sur une instance **pilote** (comptes fictifs / test).

---

## Auteur

**YEBADOKPO Sidoine Kolaole**  
Full-stack / platform engineering

[GitHub](https://github.com/Sidoine1991) · [LinkedIn](https://www.linkedin.com/in/sidoineko)

---

<p align="center">
  <sub>CCR-B × Rikolto — pilote collecte Survey Solutions · 2026</sub>
</p>
