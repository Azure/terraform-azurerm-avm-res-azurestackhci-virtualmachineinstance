# Default example

This deploys the module in its simplest form.

An existing Azure Local cluster is required. Set `ARM_SUBSCRIPTION_ID` and supply
`custom_location_id`, `image_id`, `logical_network_id`, `location`, `name`, and
`vm_admin_password` through Terraform inputs. In AVM CI, the managed workflow
projects those fixture resource IDs into the example after acquiring its shared
environment lease.

By default, the example creates a uniquely named resource group and destroys only
that group after the test. Set `use_existing_resource_group` to `true` and provide
`resource_group_name` to use an existing deployment group instead. The Azure
Local cluster, image, logical network, and custom location are read-only
prerequisites and are never created or destroyed by this example.
