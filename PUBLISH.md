# Publier sur GitHub (Sidoine1991)

Le dépôt local est prêt : `D:\Dev\Depot Github\RIZ DATA\ccrb-surveysolutions-pilot` (commit `main`).

## 1. Connexion GitHub CLI

```powershell
gh auth login
# GitHub.com → HTTPS → Login with browser
```

## 2. Créer le repo et pousser

```powershell
cd "D:\Dev\Depot Github\RIZ DATA\ccrb-surveysolutions-pilot"
gh repo create ccrb-surveysolutions-pilot --public --source=. --remote=origin --push --description "CCR-B Survey Solutions pilot: Docker HQ on GCP, encrypted R2 backups, HTTPS-ready"
```

Ou manuellement :

1. Créer un repo vide **public** sur https://github.com/new nommé `ccrb-surveysolutions-pilot`
2. Puis :

```powershell
cd "D:\Dev\Depot Github\RIZ DATA\ccrb-surveysolutions-pilot"
git remote add origin https://github.com/Sidoine1991/ccrb-surveysolutions-pilot.git
git push -u origin main
```

## 3. Pin sur le profil

GitHub → profil → Customize pins → cocher `ccrb-surveysolutions-pilot`.
