# Existing website state: temporary migration source

This temporary root contains `removed` blocks with `destroy = false` for the existing website resources. Its remote state still owns those resources until the migration workflow applies the reviewed source plan. The blocks remove Terraform tracking, not the AWS objects.

The destination configuration is in `environments/nonprod`. Do not apply either root out of the documented order. See [the migration runbook](../../../../docs/nonprod-unified-state-migration.md). After successful migration, this temporary root can be removed in a separate reviewed change.
