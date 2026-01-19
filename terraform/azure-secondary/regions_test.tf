module "regions" {
  source  = "Azure/avm-utl-regions/azurerm"
  version = "~> 0.1"
}

output "regions" {
  value = module.regions.regions
}
