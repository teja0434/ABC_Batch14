#!/usr/bin/env bash
set -euo pipefail

RG="${RG:-rg-jenkins-demo}"
VM="${VM:-vm-jenkins-demo}"

az vm deallocate \
  --resource-group "$RG" \
  --name "$VM" \
  --output none

az vm get-instance-view \
  --resource-group "$RG" \
  --name "$VM" \
  --query "instanceView.statuses[?starts_with(code, 'PowerState/')].displayStatus" \
  --output tsv
