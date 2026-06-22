terraform {
  required_providers {
    azurerm={
        source = "hashicorp/azurerm"
        version = "~>4.78.0"
    }
  }

  required_version = "1.14.8"
}

provider "azurerm" {
  features {
    
  }

  subscription_id = var.subscription_id
}