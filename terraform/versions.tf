# We strongly recommend using the required_providers block to set the
# Azure Provider source and version being used
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.1"
    }
  }

backend "azurerm" {
    subscription_id = "1111-1111-1111-1111-111111111111" ## ID de la suscripción de Azure donde se encuentra el fichero de estado.
    resource_group_name = "rg-terraformstate" ## RG donde se encuentra el fichero de estado
    storage_account_name = "saterraformstate" ## Storage Account donde se encuentra el fichero de estado
    container_name = "terraformstate" ## Contenedor donde se encuentra el fichero de estado
    snapshot             = false
    key = "aksdemopro.tfstate" ## Nombre del fichero de estado  
  }
}

provider "azurerm" {
  subscription_id = "222-222-222-222-222222222222" ## ID de la suscripción de Azure donde se desplegará la infraestructura.
  resource_provider_registrations = "none"
  features {}
}
