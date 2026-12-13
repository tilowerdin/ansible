# ansible

## Run Playbook

```bash
ansible-playbook -i inventory.yaml ping.yaml
```

## Deploy vm train automation

```bash
devbox run deploy-vm
```

## Deploy grafana

```bash
devbox run deploy-grafana
```

## Deploy Cookbook

Create an encrypted Vault file for the database password:

```bash
mkdir -p group_vars/raspberrypi
devbox run -- ansible-vault create group_vars/raspberrypi/vault.yaml
```

Add the following YAML variable in the editor, replacing the example with a
strong password:

```yaml
cookbook_database_password: "replace-with-a-strong-password"
```

Save and close the editor. The existing encrypted GitHub Container Registry
credentials in `roles/github-docker-login/defaults/main.yaml` are used for image
authentication. Deploy with:

```bash
devbox run deploy-cookbook
```

The role defaults to image tag `latest`, host port `8080`, and the existing
OpenTelemetry collector at `http://otel-collector:4317`. Override
`cookbook_image_tag`, `cookbook_host_port`, or
`cookbook_otel_exporter_otlp_endpoint` in `/home/runner/work/ansible/ansible/host_vars/rp1.yaml`
as needed. Set the OTLP endpoint to an empty string to disable metric export.
PostgreSQL data is stored in a named Docker volume and its port is not
published to the host.

### Back up the Cookbook database

Run the backup from a machine with SSH access to the Pi:

```bash
devbox run backup-cookbook
```

The script streams a custom-format `pg_dump` from the `cookbook-postgres`
container over SSH and saves it under `~/cookbook-backups/`. It does not need
the database password. Set `COOKBOOK_SSH_TARGET`, `COOKBOOK_BACKUP_DIR`,
`COOKBOOK_POSTGRES_CONTAINER`, `COOKBOOK_DATABASE_NAME`, or
`COOKBOOK_DATABASE_USER` to override the defaults. For example:

```bash
COOKBOOK_SSH_TARGET=pi@raspberrypi.local COOKBOOK_BACKUP_DIR="$HOME/backups" \
  devbox run backup-cookbook
```

Keep a copy of the dump off the Pi. To inspect or restore it, use PostgreSQL
client tools. Create an empty target database first, then restore a custom-format
dump with `pg_restore --clean --if-exists --dbname=cookbook /path/to/backup.dump`.

The deployment currently defaults to PostgreSQL 17 (`postgres:17-alpine`).
There is no application-specific requirement for version 17; it was chosen as
a conservative default, and the original deployment did not document that
choice. PostgreSQL 19 was released on November 19, 2026; it is not selected
automatically because a new major version requires compatibility testing and a
data migration. To select a different image, set `cookbook_postgres_image` in
`/home/runner/work/ansible/ansible/host_vars/rp1.yaml`. Changing the image tag
alone does **not** upgrade an existing PostgreSQL data volume and may prevent
PostgreSQL from starting. Before a major-version upgrade, make and verify a
dump, then restore it into a fresh data volume using the new PostgreSQL
version. Keep the old volume and dump until the upgraded application has been
verified.
