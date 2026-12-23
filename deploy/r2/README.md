# Chiffrement des sauvegardes Survey Solutions vers Cloudflare R2

Ce script envoie vers un bucket R2 deux fichiers chiffrés côté client :

- un dump PostgreSQL au format personnalisé ;
- une archive du répertoire `HQ_FileStorage__AppData`.

Le script ne modifie pas le stockage actif de Headquarters. Les données en cours
d'utilisation restent dans le volume Docker `hq_appdata`; R2 sert ici de
destination de sauvegarde. Le script ne supprime aucun ancien objet dans R2.

## Pré-requis

Sur la VM Linux qui héberge le fichier `docker-compose.yml` :

- Docker Compose et les conteneurs `postgres` et `hq` en fonctionnement ;
- `age`, `rclone` et GNU `stat` ;
- un bucket Cloudflare R2 privé ;
- un jeton API R2 limité à la lecture/écriture d'objets dans ce seul bucket ;
- une clé publique `age` dont la clé privée reste hors de la VM.

Générer la clé sur un ordinateur de confiance, pas sur la VM :

```sh
age-keygen -o ccrb-backup-key.txt
```

Conserver `ccrb-backup-key.txt` en lieu sûr et relever la ligne `# public key:`
comme valeur de `AGE_RECIPIENT`. Ne jamais copier la clé privée sur la VM ou
dans R2. Sans cette clé, les sauvegardes ne pourront pas être déchiffrées.

## Configuration sur la VM

Copier `r2-backup.env.example` vers `/etc/ccrb-r2-backup.env`, remplacer les
valeurs d'exemple, puis protéger le fichier :

```sh
sudo install -o root -g root -m 600 r2-backup.env.example /etc/ccrb-r2-backup.env
sudoedit /etc/ccrb-r2-backup.env
```

Le fichier `deploy/r2/.env` du dépôt est un modèle local ignoré par Git. Il ne
contient pas de secrets réels et n'est pas lu automatiquement par le script;
la configuration de production reste `/etc/ccrb-r2-backup.env`.

Installer les dépendances nécessaires sur Ubuntu :

```sh
sudo apt-get update
sudo apt-get install -y age rclone
```

Copier `backup-hq-to-r2.sh` sur la VM et l'exécuter en tant que root :

```sh
sudo chmod 755 backup-hq-to-r2.sh
sudo ./backup-hq-to-r2.sh
```

Par défaut, le script cherche le déploiement dans
`/opt/ccrb/compose` (chemin VM pilote GCP). Pour un autre emplacement, définir `APP_DIR`.

## Vérification locale du chiffrement

Avant de configurer R2, vérifier le couple de clés sur un petit fichier fictif :

```sh
printf 'donnée de test\n' > test.txt
AGE_RECIPIENT='age1replace-with-your-public-recipient'
age -r "$AGE_RECIPIENT" -o test.txt.age test.txt
age -d -i ccrb-backup-key.txt -o test-restored.txt test.txt.age
cmp test.txt test-restored.txt
```

Remplacer la valeur d'exemple par la clé publique générée. `cmp` ne doit afficher
aucune différence. Cette vérification ne teste pas l'accès au bucket R2.

Après avoir téléchargé des sauvegardes chiffrées, vérifier aussi leur contenu :

```sh
age -d -i ccrb-backup-key.txt -o database.dump ccrb-database.dump.age
pg_restore --list database.dump
age -d -i ccrb-backup-key.txt -o appdata.tar.gz ccrb-appdata.tar.gz.age
tar -tzf appdata.tar.gz
```

La liste PostgreSQL et celle de l'archive doivent s'afficher sans erreur. Cela
ne remplace pas un test complet de restauration dans un environnement isolé.

## Limites à connaître

- L'envoi vers R2 nécessite des identifiants API R2 configurés sur la VM ; ne
  pas les ajouter au dépôt, à l'image Docker ou au fichier `.env` de Headquarters.
- L'estimation gratuite R2 est limitée à 10 Go-mois de stockage standard et aux
  quotas d'opérations publiés par Cloudflare. Ce script ne gère pas la rétention :
  définir une politique de conservation avant de l'exécuter régulièrement.
- Le dump PostgreSQL est transactionnel. L'archive `AppData` est lue pendant que
  Headquarters peut fonctionner ; pour des données réelles, tester une
  restauration et vérifier la cohérence des fichiers.
- La clé privée `age` est indispensable à la restauration. En garder une copie
  hors ligne et tester régulièrement la procédure de déchiffrement.
- Une restauration réelle doit être testée avant d'utiliser ce mécanisme pour
  protéger des données personnelles.
