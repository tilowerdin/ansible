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
