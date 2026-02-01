#!/usr/bin/env bash
set -euo pipefail

mkdir -p Archivos

# Terraform debug log (provider/internal)
export TF_LOG=INFO
export TF_LOG_PATH="Archivos/tf-debug-apply.log"

terraform init 2>&1 | tee "Archivos/terraform-init.log"
terraform plan -out=tfplan 2>&1 | tee "Archivos/terraform-plan.log"
terraform apply -auto-approve tfplan 2>&1 | tee "Archivos/terraform-apply.log"
