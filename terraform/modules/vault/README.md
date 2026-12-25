# Vault module

Manages Vault structure — mounts, policies, AppRole + userpass auth. Vault owns secret values; Terraform never stores them.

Env entry: `terraform/envs/vault/` (GCS backend, AppRole login via `terraform-vault-admin` role).

## What it manages

- `vault_mounts.tf` — `secret/` KVv2 mount
- `vault_policy.tf` — `admin, proxmox-read, cloudflare-read, uptime-read, rotation-reader/writer, kestra-reader`
- `auth_approle.tf` — `approle/` backend + roles:
  - `terraform-dev` → `proxmox-read`
  - `terraform-prod` → `proxmox-read, cloudflare-read, uptime-read`
  - `terraform-vault-admin` → `admin` (manages Vault itself)
  - `kestra` → `kestra-reader` (Kestra flows log in per task; SecretID in Kestra KV `ops`, bound to marcus 100.94.20.21 + worker indra 100.83.211.40)
- `auth_userpass.tf` — `userpass/` backend + user `thein3rovert` → `admin` (daily UI/CLI)

## Add one more policy

1. Add `resource "vault_policy" "<name>"` to `vault_policy.tf` with `path "secret/data/<secret>" { capabilities = ["read"] }`.
2. Attach to role(s) in `auth_approle.tf` via `token_policies`.
3. `terraform -chdir=terraform/envs/vault plan` → `apply`. New policies need no import.

## Import existing

```bash
cd terraform/envs/vault
terraform import module.vault.vault_mount.secret secret
terraform import module.vault.vault_policy.<tf_name> <vault-policy-name>
# e.g. terraform import module.vault.vault_policy.rotation_reader rotation-reader
terraform import module.vault.vault_auth_backend.userpass userpass
```

List first: `vault secrets list`, `vault policy list`, `vault auth list`.

## Auth

- AppRole (Terraform): RoleID stable, SecretID per-run:
  ```bash
  export TF_VAR_approle_secret_id=$(vault write -f auth/approle/role/terraform-vault-admin/secret-id -format=json | jq -r .data.secret_id)
  terraform plan
  ```
- Userpass (UI/CLI daily): `vault login -method=userpass username=thein3rovert`. Password via `TF_VAR_userpass_password` per-run, never committed.
- `terraform.tfvars` holds only `vault_address` + `approle_role_id`. No tokens, no secret values.
- Break-glass root token lives in password manager only.
