#!/bin/bash

echo "Starting Terraform drift detection..."

terraform plan -detailed-exitcode

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
  echo "No drift detected. Infrastructure matches Terraform code."
  exit 0
elif [ $EXIT_CODE -eq 2 ]; then
  echo "Drift detected! Infrastructure differs from Terraform code."
  exit 2
else
  echo "Error occurred while checking drift."
  exit 1
fi
