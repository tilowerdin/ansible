#!/usr/bin/env bash
set -euo pipefail

ssh_target="${COOKBOOK_SSH_TARGET:-pi@raspberrypi.local}"
container="${COOKBOOK_POSTGRES_CONTAINER:-cookbook-postgres}"
database="${COOKBOOK_DATABASE_NAME:-cookbook}"
database_user="${COOKBOOK_DATABASE_USER:-postgres}"
backup_dir="${COOKBOOK_BACKUP_DIR:-${HOME}/cookbook-backups}"

if [[ ! "$ssh_target" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.@:-]*$ ]]; then
  echo "COOKBOOK_SSH_TARGET contains unsupported characters." >&2
  exit 2
fi

if [[ ! "$container" =~ ^[a-zA-Z0-9][a-zA-Z0-9_.-]*$ ]]; then
  echo "COOKBOOK_POSTGRES_CONTAINER contains unsupported characters." >&2
  exit 2
fi

if [[ ! "$database" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ || ! "$database_user" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
  echo "Database name and user must contain only letters, digits, and underscores." >&2
  exit 2
fi

mkdir -p "$backup_dir"
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
backup_file="${backup_dir}/cookbook-${timestamp}.dump"
temporary_file="$(mktemp "${backup_dir}/.cookbook-${timestamp}.XXXXXX")"
trap 'rm -f -- "$temporary_file"' EXIT

echo "Creating database dump from ${ssh_target}..."
# These values are restricted above before expansion into the remote command.
# shellcheck disable=SC2029
ssh "$ssh_target" \
  "docker exec '$container' pg_dump --username='$database_user' --dbname='$database' --format=custom" \
  > "$temporary_file"

if [[ -e "$backup_file" ]]; then
  echo "Backup already exists: $backup_file" >&2
  exit 1
fi

mv -- "$temporary_file" "$backup_file"
echo "Backup saved to $backup_file"
