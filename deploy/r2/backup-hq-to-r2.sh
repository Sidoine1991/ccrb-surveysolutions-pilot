#!/usr/bin/env bash
set -Eeuo pipefail

APP_DIR="${APP_DIR:-/opt/ccrb/compose}"
R2_ENV_FILE="${R2_ENV_FILE:-/etc/ccrb-r2-backup.env}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"

fail() {
  printf 'Erreur : %s\n' "$*" >&2
  exit 1
}

for command_name in age date docker mktemp rclone stat tar; do
  command -v "$command_name" >/dev/null 2>&1 ||
    fail "commande requise introuvable : $command_name"
done

[[ -f "$APP_DIR/docker-compose.yml" ]] ||
  fail "fichier docker-compose.yml introuvable dans $APP_DIR"
[[ -f "$R2_ENV_FILE" && ! -L "$R2_ENV_FILE" ]] ||
  fail "fichier de configuration R2 absent ou lien symbolique : $R2_ENV_FILE"
[[ "$(stat -c '%a' "$R2_ENV_FILE")" == "600" ]] ||
  fail "$R2_ENV_FILE doit avoir les permissions 600"

set -a
# Ce fichier est du code shell : il doit rester sous contrôle administratif.
source "$R2_ENV_FILE"
set +a
export -n R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY

: "${R2_ACCOUNT_ID:?R2_ACCOUNT_ID is required}"
: "${R2_BUCKET:?R2_BUCKET is required}"
: "${R2_ACCESS_KEY_ID:?R2_ACCESS_KEY_ID is required}"
: "${R2_SECRET_ACCESS_KEY:?R2_SECRET_ACCESS_KEY is required}"
: "${AGE_RECIPIENT:?AGE_RECIPIENT is required}"

[[ "$R2_ACCOUNT_ID" =~ ^[a-fA-F0-9]+$ ]] ||
  fail "R2_ACCOUNT_ID must contain only hexadecimal characters"
[[ "$R2_BUCKET" =~ ^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$ ]] ||
  fail "R2_BUCKET must be a lowercase DNS-compatible bucket name"
[[ "$AGE_RECIPIENT" == age1* ]] ||
  fail "AGE_RECIPIENT must be an age public recipient beginning with age1"

umask 077
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/ccrb-r2-backup.XXXXXXXX")"
trap 'rm -rf -- "$WORK_DIR"' EXIT

RCLONE_CONFIG_FILE="$WORK_DIR/rclone.conf"
: > "$RCLONE_CONFIG_FILE"

cd "$APP_DIR"

docker compose exec -T postgres sh -ec \
  'exec pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' |
  age -r "$AGE_RECIPIENT" > "$WORK_DIR/database.dump.age"

docker compose exec -T hq \
  tar -czf - -C /app/AppData . |
  age -r "$AGE_RECIPIENT" > "$WORK_DIR/appdata.tar.gz.age"

REMOTE_PREFIX="r2:${R2_BUCKET}/ccrb-backups/surveysolutions"

upload_to_r2() {
  local source_file="$1"
  local destination="$2"

  RCLONE_CONFIG_R2_TYPE=s3 \
    RCLONE_CONFIG_R2_PROVIDER=Cloudflare \
    RCLONE_CONFIG_R2_ACCESS_KEY_ID="$R2_ACCESS_KEY_ID" \
    RCLONE_CONFIG_R2_SECRET_ACCESS_KEY="$R2_SECRET_ACCESS_KEY" \
    RCLONE_CONFIG_R2_ENDPOINT="https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com" \
    RCLONE_CONFIG_R2_REGION=auto \
    RCLONE_CONFIG_R2_NO_CHECK_BUCKET=true \
    rclone --config "$RCLONE_CONFIG_FILE" copyto "$source_file" "$destination" \
      --s3-no-check-bucket --retries 3
}

upload_to_r2 "$WORK_DIR/database.dump.age" \
  "${REMOTE_PREFIX}/ccrb-database-${TIMESTAMP}.dump.age"
upload_to_r2 "$WORK_DIR/appdata.tar.gz.age" \
  "${REMOTE_PREFIX}/ccrb-appdata-${TIMESTAMP}.tar.gz.age"

printf 'Sauvegarde chiffrée envoyée vers %s (%s).\n' "$R2_BUCKET" "$TIMESTAMP"
