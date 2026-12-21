#!/usr/bin/env bash
# Run from any directory. No AWS credentials or backend access required.
set -euo pipefail
cd "$(dirname "$0")/.."

# Reuse the provider download across roots on clean machines.
if [[ -z "${TF_PLUGIN_CACHE_DIR:-}" ]]; then
  export TF_PLUGIN_CACHE_DIR="$PWD/.terraform/plugin-cache"
fi
mkdir -p "$TF_PLUGIN_CACHE_DIR"

terraform fmt -check -recursive modules
terraform fmt -check -recursive prod-examples

for stack in prod-examples/*/; do
  [[ -f "$stack/versions.tf" ]] || continue
  echo "Checking $stack"
  # Terraform skips .example files during recursive formatting.
  terraform fmt - < "$stack/terraform.tfvars.example" | diff -u "$stack/terraform.tfvars.example" -
  terraform -chdir="$stack" init -backend=false -input=false -lockfile=readonly -no-color
  terraform -chdir="$stack" validate -no-color
  terraform -chdir="$stack" test -no-color
done
