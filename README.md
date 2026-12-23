# CCR-B Survey Solutions Pilot

**Production-oriented deployment of [World Bank Survey Solutions](https://docs.mysurvey.solutions/) Headquarters on Google Cloud** — Docker, encrypted backups to Cloudflare R2, HTTPS-ready reverse proxy, and field interviewer workflow.

Built for **CCR-B** (field data collection) by [Sidoine1991](https://github.com/Sidoine1991) · *Full-stack / platform engineering*

> This repository showcases **deployment, DevOps, and operations work** around the open-source Survey Solutions stack. It does **not** claim ownership of Survey Solutions itself (© World Bank Group).

---

## Tester le pilote / Try the live pilot

Instance **GCP** (pilote CCR-B, données de test uniquement) :

| | |
|--|--|
| **Headquarters (login)** | http://35.229.73.172:5200/ |
| **Page de connexion directe** | http://35.229.73.172:5200/Account/LogOn |
| **Télécharger Interviewer (APK)** | http://35.229.73.172:5200/primary/Download |

**Notes :**

- HTTP seulement pour l’instant (HTTPS dès qu’un DNS public est branché).
- La VM peut être **arrêtée** hors fenêtres de sync (coût) → si le lien ne répond pas, l’instance est probablement offline.
- L’IP publique GCP est **éphémère** : elle peut changer après redémarrage ; ce README sera mis à jour.
- Comptes de démo (admin / enquêteur) : **sur demande** — pas de mots de passe dans ce dépôt public.

Pour Android Interviewer : serveur = `http://35.229.73.172:5200` (même host).

---

## Problématique / The problem

Le **CCR-B** doit collecter des données de terrain (suivi FIPA, plantations, enquêtes S&E) avec :

- enquêteurs **Android hors ligne**, sync par fenêtres ;
- questionnaires **complexes** + **multilingue** / médias ;
- organisation **superviseurs → enquêteurs → HQ** ;
- budget très contraint ; données éventuellement sensibles.

➡️ On n’écrit **pas** une app from scratch : on **industrialise** une plateforme open source mature.

**Détail (FR + tableau de comparaison) :** [docs/problematique-et-choix.md](docs/problematique-et-choix.md)

### Pourquoi Survey Solutions (Banque mondiale) ?

Chaîne **Designer → Headquarters → Interviewer**, assignments et rôles terrain natifs, offline CAPI, auto-hébergement (souveraineté des données actives), documentation institutionnelle.

### Pourquoi pas KoBoToolbox seul ?

[KoBoToolbox](https://www.kobotoolbox.org/) / ODK est excellent pour des formulaires XLSForm rapides (souvent cloud). Pour le S&E CCR-B, Survey Solutions couvre mieux le **pilotage de campagne** (assignments, équipes superviseur/enquêteur, HQ). KoBo reste pertinent pour des collectes ponctuelles légères — voir le tableau dans le doc ci-dessus.

### Ce que ce repo démontre (ingénierie)

| | |
|--|--|
| Image Docker mince (publish hors Docker) | VM GCP low-cost + swap |
| Backups chiffrés *age* → Cloudflare R2 | HTTPS prêt (Caddy) dès qu’un DNS existe |
| Tunnel Designer local → HQ | Comptes terrain + assignments CAPI |

---

## Architecture

```text
PC (Designer / WebTester)
        │ SSH reverse tunnel :5101 (optional local questionnaires)
        ▼
GCP VM  e2-micro (+ 2 GiB swap)
  ├─ Docker Compose
  │    ├─ PostgreSQL 16 (internal network only)
  │    └─ Headquarters  ccrb-hq:pilot  → :5200
  └─ Caddy (optional overlay) → :80 / :443
        ▲
        │ sync
Android Interviewer (CAPI)

Backups: pg_dump + AppData → age encrypt → Cloudflare R2
```

---

## Screenshots

| | |
|---|---|
| ![HQ overview](docs/screenshots/01-hq-overview.png) | ![Login](docs/screenshots/02-hq-login.png) |
| *Headquarters overview* | *HQ login* |
| ![Surveys](docs/screenshots/03-surveys-statuses.png) | ![Questionnaires](docs/screenshots/04-questionnaires.png) |
| *Surveys & statuses* | *Imported questionnaires* |
| ![Create assignment](docs/screenshots/05-create-assignment.png) | ![Assignments](docs/screenshots/07-assignments.png) |
| *Create assignment (FIPA pilot)* | *Assignment #1 → interviewer Bruno* |

---

## Stack

- **App:** Survey Solutions Headquarters (ASP.NET) + PostgreSQL 16  
- **Containers:** Docker Compose, Alpine-based custom HQ image  
- **Cloud:** Google Compute Engine (`e2-micro`), firewall tags  
- **Edge:** Caddy 2 (TLS) — see `deploy/gcp-pilot/docker-compose.https.yml`  
- **Backup:** `age` + `rclone` → Cloudflare R2 — see `deploy/r2/`  
- **Field:** Survey Solutions Interviewer (Android)

---

## What’s in this repo

```text
deploy/gcp-pilot/     Compose HQ+Postgres, Caddy HTTPS overlay, .env.example
deploy/r2/            Encrypted backup script + env example
docker/               Dockerfile.hq-from-publish (slim runtime image)
docs/screenshots/     UI captures (no credentials)
```

**Not included (on purpose):** passwords, R2 keys, age private keys, production `.env`.

---

## Quick start (conceptual)

1. Build / load image `ccrb-hq:pilot` (publish host binaries → slim Dockerfile).  
2. Copy `deploy/gcp-pilot/` to the VM, fill `.env` from `.env.example`.  
3. `docker compose up -d`  
4. Finish HQ installation in the browser; import questionnaires from Designer.  
5. Create supervisor + interviewer; create assignments; sync Android Interviewer.  
6. Configure `/etc/ccrb-r2-backup.env` and run `backup-hq-to-r2.sh`.  
7. When you have a DNS name: enable the Caddy overlay and set `HQ_BASE_URL=https://…`.

Details: [deploy/r2/README.md](deploy/r2/README.md).

---

## Skills demonstrated

- Full-stack delivery around a complex OSS product (not a toy CRUD)  
- Linux / Docker / Compose on constrained VMs (RAM, swap, disk)  
- Secure ops: secrets out of Git, encrypted offsite backups  
- Networking: reverse SSH tunnel for local Designer → cloud HQ  
- Field ops: Interviewer APK, assignments, CAPI sync path  

---

## Credits & licence

- [Survey Solutions](https://github.com/surveysolutions) — World Bank Group (follow upstream licence).  
- Deployment scripts & docs in this repo: MIT (see [LICENSE](LICENSE)), unless noted otherwise.  
- Screenshots captured on a **pilot** instance with fictional / test accounts only.

---

## Author

**YEBADOKPO Sidoine Kolaole** — [github.com/Sidoine1991](https://github.com/Sidoine1991) · [LinkedIn](https://www.linkedin.com/in/sidoineko)
