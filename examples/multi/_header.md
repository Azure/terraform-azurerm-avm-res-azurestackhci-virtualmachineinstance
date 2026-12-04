# Multiple VM provisioning example

This deploys multiple VMs.

An existing Azure Local cluster is required. Set `ARM_SUBSCRIPTION_ID` and supply
`custom_location_id`, `image_id`, `logical_network_id`, `location`, and
`vm_admin_password` through Terraform inputs. In AVM CI, the managed workflow
projects those fixture resource IDs into the example after acquiring its shared
environment lease. `virtual_machines` can override the shared image and logical
network for each VM.

By default, the example creates a uniquely named resource group and destroys only
that group after the test. Set `use_existing_resource_group` to `true` and provide
`resource_group_name` to use an existing deployment group instead. The Azure
Local cluster, images, logical networks, and custom location are read-only
prerequisites and are never created or destroyed by this example.
