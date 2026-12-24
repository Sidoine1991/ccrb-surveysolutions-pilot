<p align="center">
  <a href="reproduce.md"><img src="https://img.shields.io/badge/FR-Français-002654?style=for-the-badge" alt="Français" /></a>
  &nbsp;
  <a href="en/reproduce.md"><img src="https://img.shields.io/badge/EN-English-C8102E?style=for-the-badge" alt="English" /></a>
</p>

# Fiche technique — reproductibilité

Guide pour **tout développeur** qui veut installer **son** Headquarters Survey Solutions, déployer ses enquêtes et les piloter **sans dépendre du cloud Survey Solutions / maison mère**.

Ce dépôt ne revendique pas Survey Solutions (© World Bank Group). Il livre l’**ingénierie autour** : image Docker mince, compose, backups chiffrés, tunnel Designer, ops terrain.

---

## 1. Ce que vous obtenez

| Capacité | Détail |
|----------|--------|
| HQ auto-hébergé | Conteneur HQ custom + PostgreSQL 16 |
| Conception locale | Designer sur votre PC → import vers **votre** HQ |
| Terrain | APK Interviewer → sync CAPI vers votre serveur |
| Sauvegardes | `pg_dump` + AppData → chiffrement **age** → object storage (ex. R2) |
| Coût maîtrisé | VM low-cost + fenêtres d’allumage (pas 24/7 obligatoire) |

---

## 2. Prérequis

- Machine de build : .NET SDK (aligné upstream Survey Solutions), Node (frontend HQ), Docker
- VM / serveur Linux : Docker + Compose, ≥ 1 Go RAM (2 Go+ recommandé), disque ≥ 20 Go
- Object storage optionnel (R2 / S3) + clé **age** (privée hors serveur)
- Android pour tests Interviewer

S’appuyer sur le code source Survey Solutions upstream + les scripts de ce dépôt (`deploy/`, `docker/`).

---

## 3. Chaîne de build (image mince)

Objectif : **ne pas** builder NuGet/frontend *dans* Docker sur une machine contrainte.

1. Restaurer / builder le frontend HQ (npm) selon le repo Survey Solutions.
2. `dotnet publish` des binaires Headquarters **sur l’hôte** (ou CI).
3. `Dockerfile.hq-from-publish` : copier le publish dans une image `aspnet` Alpine → tag ex. `org-hq:pilot`.
4. `docker save` / charger l’image sur la VM cible.

Résultat : runtime léger, builds reproductibles, disque Docker épargné.

---

## 4. Déploiement Headquarters

1. Copier `deploy/gcp-pilot/` (ou équivalent) sur la VM.
2. Renseigner `.env` depuis `.env.example` (DB, secrets HQ, URL publique).
3. `docker compose up -d` → Postgres (réseau interne) + HQ exposé (ex. `:5200`).
4. Terminer l’installation HQ dans le navigateur (admin).
5. Pare-feu : ouvrir uniquement le port HQ (et 80/443 si Caddy).

**Designer local → HQ :** tunnel SSH reverse (`-R …:5101:127.0.0.1:5101`) pour que le conteneur HQ atteigne votre Designer sans exposer le PC.

---

## 5. Déployer une enquête (logique métier)

```text
Designer (conception + verify)
        → Import Template sur HQ
        → Comptes Superviseurs / Enquêteurs
        → Assignments (quantity, responsable)
        → Sync Interviewer (télécharger)
        → Collecte offline
        → Sync (soumettre)
        → Export / suivi statuts HQ
```

Points d’attention métier :

- Cascades géo / listes : categories + `ParentValue` ; **pas d’enablement** sur enfants de cascade (règle Designer).
- Rosters liés à un entier (nombre de lignes).
- Validations `IsAnswered` pour les champs obligatoires.
- Médias (photo / signature) : anticiper le volume sync sur petites VM.

---

## 6. Backups & reprise

1. Script `deploy/r2/` (ou adaptateur S3) : dump Postgres + AppData → **age** → upload.
2. Clé privée **uniquement** hors VM (coffre opérateur).
3. Smoke test decrypt avant de faire confiance.
4. Cron hebdo recommandé ; tester une restauration complète au moins une fois.

---

## 7. Sécurité minimale avant données réelles

- [ ] HTTPS (Caddy / reverse proxy) + nom DNS
- [ ] Secrets hors Git ; `.env` mode 600
- [ ] Postgres non exposé publiquement
- [ ] Comptes terrain avec mots de passe forts ; pas dans le README public
- [ ] Backups chiffrés testés
- [ ] Capacité VM suffisante (éviter OOM sur micro-instances en production)

---

## 8. Personnalisation pour *votre* organisation

Remplacer les questionnaires d’exemple par **vos** formulaires :

1. Concevoir / importer depuis Designer.
2. Créer superviseurs + enquêteurs sous **votre** hiérarchie.
3. Assignments nominatifs.
4. Guider le terrain (APK, URL sync, créneaux si VM planifiée).

Le pilote live de ce dépôt est une **démonstration** : toute organisation peut reproduire la même architecture chez elle.

---

## 9. Licence

- Survey Solutions : licence upstream World Bank Group.
- Scripts / docs de ce dépôt : MIT (voir `LICENSE`), sauf mention contraire.

← [README FR](../README.md) · [English](en/reproduce.md)
