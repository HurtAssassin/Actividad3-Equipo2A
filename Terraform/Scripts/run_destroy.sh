#!/usr/bin/env bash
set -euo pipefail

mkdir -p Archivos

export TF_LOG=INFO
export TF_LOG_PATH="Archivos/tf-debug-destroy.log"

terraform destroy -auto-approve 2>&1 | tee "Archivos/terraform-destroy.log"
