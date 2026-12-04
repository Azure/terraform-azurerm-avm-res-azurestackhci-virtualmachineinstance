terraform {
  required_version = ">= 1.9, < 2.0"

  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.12"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

data "azapi_client_config" "current" {}

resource "random_uuid" "resource_group" {
  count = var.use_existing_resource_group ? 0 : 1
}

locals {
  resource_group_name = var.use_existing_resource_group ? var.resource_group_name : "avm-hci-vm-${random_uuid.resource_group[0].result}"
}

check "existing_resource_group_name" {
  assert {
    condition     = !var.use_existing_resource_group || (var.resource_group_name != null && trimspace(var.resource_group_name) != "")
    error_message = "resource_group_name must be set when use_existing_resource_group is true."
  }
}

resource "azapi_resource" "resource_group" {
  count = var.use_existing_resource_group ? 0 : 1

  location               = var.location
  name                   = local.resource_group_name
  parent_id              = "/subscriptions/${data.azapi_client_config.current.subscription_id}"
  type                   = "Microsoft.Resources/resourceGroups@2024-03-01"
  body                   = {}
  response_export_values = []
}

# This is the module call
module "test" {
  source   = "../../"
  for_each = var.virtual_machines

  admin_password        = var.vm_admin_password
  admin_username        = var.vm_admin_username
  custom_location_id    = var.custom_location_id
  image_id              = coalesce(each.value.image_id, var.image_id)
  location              = var.location
  logical_network_id    = coalesce(each.value.logical_network_id, var.logical_network_id)
  name                  = each.key
  resource_group_name   = local.resource_group_name
  data_disk_params      = var.data_disk_params
  domain_join_password  = var.domain_join_password
  domain_join_user_name = var.domain_join_user_name
  domain_target_ou      = var.domain_target_ou
  domain_to_join        = var.domain_to_join
  dynamic_memory        = var.dynamic_memory
  dynamic_memory_buffer = var.dynamic_memory_buffer
  dynamic_memory_max    = var.dynamic_memory_max
  dynamic_memory_min    = var.dynamic_memory_min
  enable_telemetry      = var.enable_telemetry
  memory_mb             = var.memory_mb
  private_ip_address    = var.private_ip_address
  v_cpu_count           = var.v_cpu_count

  depends_on = [azapi_resource.resource_group]
}
