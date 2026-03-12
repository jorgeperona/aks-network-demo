#Subscription and Location
variable "RG_NAME" {
  type        = string
  description = "Name of the Resource Group"
}

variable "TENANTID" {
  type = string
  description = "Tenant donde se desplegará la infraestructura"
}

variable "SUBSCRIPTION" {
  type = string
  description = "Subscription donde se desplegará la infraestructura"
}

variable "DEPLOYMENTLOCATION" {
  type = string
  description = "Los valores permitidos están en la variabe regioncodedefinition"
}

variable "ENVIRONMENTNAME" {
  type = string
  description = "Valores permitidos 'pre' y 'pro'"
} 

variable "VMPASSWORD" {
  type = string
  default = "P@$$w0rd1234!-test30"
}

variable "USERNAME" {
  type = string
  default = "jorgeperona"
}

###### AKS #####
variable "ADMIN_GROUP_OBJECT_IDS_AKS" {
  type = list(string)
}


#Etiquetas
variable "defaulttags" {
  type = map(string)
  default = {
    Environment = "pro"
    Project     = "Demo AKS"
  }
}


variable "regioncodedefinition" {
  type = map(string)
  default = {
    westeurope     = "weu"
    northeurope    = "neu"
    eastus         = "eus"
    centralus      = "cus"
    westus         = "wus"
    southcentralus = "scus"
    uksouth        = "suk"
    spaincentral   = "spc"

  }
}

variable "enviromentletterdefinition" {
  type = map(string)
  default = {
    des = "des"
    pre = "pre" #Letter for PRE Environment resources names
    pro = "pro" #Letter for PRO Environment resources names in WestEurope
  }
}

variable "dnsdomainname" {
  type = string
}

#IP Configuration Variables#
##VNETs VARIABLES

###VNET HUB

variable "dnsserver" {
  type = map(any)
  default = {
    pre = ["10.80.10.164"]
    pro = ["10.90.10.164"]
  }
}

variable "vnethub" {
  type = map(any)
  default = {
    pre = ["10.80.10.0/23"]
    pro = ["10.90.10.0/23"]
  }
}

variable "firewallsnet" {
  type = map(any)
  default = {
    pre = ["10.80.10.0/26"]
    pro = ["10.90.10.0/26"]
  }
}

variable "AzureFirewallManagementSubnet" {
  type = map(any)
  default = {
    pre = ["10.80.11.128/26"]
    pro = ["10.90.11.128/26"]
  }
}


variable "firewallmngmtdomainname" {
  type = map(any)
  default = {
    pre = "mgmtjppdemofwpre"
    pro = "mgmtjppdemofwpro"
  }
}

variable "firewalldomainname" {
  type = map(any)
  default = {
    pre = "fwprejppdemo"
    pro = "fwprojppdemo"
  }
}

variable "publicwafdomainname" {
  type = map(any)
  default = {
    pre = "bootcampjppdemopre"
    pro = "bootcampjppdemopro"
  }
}

variable "gatewaysnet" {
  type = map(any)
  default = {
    pre = ["10.80.10.64/26"]
    pro = ["10.90.10.64/26"]
  }
}

variable "infrastructure-snet" {
  type = map(any)
  default = {
    pre = ["10.80.10.128/27"]
    pro = ["10.90.10.128/27"]
  }
}

variable "bastionsnet" {
  type = map(any)
  default = {
    pre = ["10.80.10.192/26"]
    pro = ["10.90.10.192/26"]
  }
}

variable "ApplicationGatewaySnet" {
  type = map(any)
  default = {
    pre = ["10.80.11.0/26"]
    pro = ["10.90.11.0/26"]
  }
}

/* variable "PublicWAFSnet"{
  type=map     
  default = {    
      pre=["10.80.11.0/26"]
      pro=["10.90.11.0/26"]
  }
}

variable "PrivateWAFSnet"{
  type=map     
  default = {    
      pre=["10.80.11.64/26"]
      pro=["10.90.11.64/26"]
  }
} */

variable "InternalWAFIP" {
  type = map(any)
  default = {
    pre = "10.80.11.10"
    pro = "10.90.11.10"
  }
}

variable "dns-inbound" {
  type = map(any)
  default = {
    pre = ["10.80.10.160/28"]
    pro = ["10.90.10.160/28"]
  }
}

variable "dns-outbound" {
  type = map(any)
  default = {
    pre = ["10.80.10.176/28"]
    pro = ["10.90.10.176/28"]
  }
}

###VNET SPOKE1
variable "vnet-spoke1" {
  type = map(any)
  default = {
    pre = ["10.80.1.0/24"]
    pro = ["10.90.1.0/24"]
  }
}

variable "vnet-spoke1-gatewaysnet" {
  type = map(any)
  default = {
    pre = ["10.80.1.0/26"]
    pro = ["10.90.1.0/26"]
  }
}

variable "vnet-spoke1-snet1" {
  type = map(any)
  default = {
    pre = ["10.80.1.64/27"]
    pro = ["10.90.1.64/27"]
  }
}

variable "spoke1-vpn-p2s" {
  type = map(any)
  default = {
    pre = "10.80.15.0/24"
    pro = "10.90.15.0/24"
  }
}

###VNET SPOKE2
variable "vnet-spoke2" {
  type = map(any)
  default = {
    pre = ["10.80.2.0/24"]
    pro = ["10.90.2.0/24"]
  }
}

variable "vnet-spoke2-gatewaysnet" {
  type = map(any)
  default = {
    pre = ["10.80.2.0/26"]
    pro = ["10.90.2.0/26"]
  }
}
variable "vnet-spoke2-snet1" {
  type = map(any)
  default = {
    pre = ["10.80.2.64/27"]
    pro = ["10.90.2.64/27"]
  }
}
variable "vnet-spoke2-snet2" {
  type = map(any)
  default = {
    pre = ["10.80.2.128/27"]
    pro = ["10.90.2.128/27"]
  }
}

variable "vnet-spoke2-snet3" {
  type = map(any)
  default = {
    pre = ["10.80.2.192/27"]
    pro = ["10.90.2.192/27"]
  }
}


###VNET SHARED
variable "vnet-shared" {
  type = map(any)
  default = {
    pre = ["10.80.3.0/24"]
    pro = ["10.90.3.0/24"]
  }
}

variable "vnet-shared-snet1" {
  type = map(any)
  default = {
    pre = ["10.80.3.0/27"]
    pro = ["10.90.3.0/27"]
  }
}

variable "vnet-shared-snet2" {
  type = map(any)
  default = {
    pre = ["10.80.3.32/27"]
    pro = ["10.90.3.32/27"]
  }
}

variable "vnet-shared-infra-snet" {
  type = map(any)
  default = {
    pre = ["10.80.3.64/27"]
    pro = ["10.90.3.64/27"]
  }
}

###VNET AKS Overlay
variable "vnet-aks-overlay" {
  type = map(any)
  default = {
    pre = ["10.81.0.0/16"]
    pro = ["10.91.0.0/16"]
  }
}

variable "vnet-aks-snetaks-overlay" {
  type = map(any)
  default = {
    pre = ["10.81.0.0/23"]
    pro = ["10.91.0.0/23"]
  }
}

variable "vnet-aks-snetaksilb-overlay" {
  type = map(any)
  default = {
    pre = ["10.81.2.0/24"]
    pro = ["10.91.2.0/24"]
  }
}

variable "vnet-aks-snetagfc-overlay" {
  type = map(any)
  default = {
    pre = ["10.81.3.0/24"]
    pro = ["10.91.3.0/24"]
  }
}

variable "vnet-aks-infra-overlay" {
  type = map(any)
  default = {
    pre = ["10.81.4.0/24"]
    pro = ["10.91.4.0/24"]
  }
}

###VNET AKS PodSubnet
variable "vnet-aks-podsubnet" {
  type = map(any)
  default = {
    pre = ["10.83.0.0/16"]
    pro = ["10.93.0.0/16"]
  }
}

variable "vnet-aks-snetaks-podsubnet" {
  type = map(any)
  default = {
    pre = ["10.83.0.0/23"]
    pro = ["10.93.0.0/23"]
  }
}

variable "vnet-aks-snetaksilb-podsubnet" {
  type = map(any)
  default = {
    pre = ["10.83.2.0/24"]
    pro = ["10.93.2.0/24"]
  }
}

variable "vnet-aks-snetagfc-podsubnet" {
  type = map(any)
  default = {
    pre = ["10.83.3.0/24"]
    pro = ["10.93.3.0/24"]
  }
}

variable "vnet-aks-infra-podsubnet" {
  type = map(any)
  default = {
    pre = ["10.83.4.0/24"]
    pro = ["10.93.4.0/24"]
  }
}

###VNET AI
variable "vnet-ai" {
  type = map(any)
  default = {
    pre = ["10.82.0.0/16"]
    pro = ["10.92.0.0/16"]
  }
}

variable "vnet-ai-apim-snet" {
  type = map(any)
  default = {
    pre = ["10.82.0.0/27"]
    pro = ["10.92.0.0/27"]
  }
}

variable "vnet-ai-agent-snet" {
  type = map(any)
  default = {
    pre = ["10.82.0.32/27"]
    pro = ["10.92.0.32/27"]
  }
}

variable "vnet-ai-infrastructure-snet" {
  type = map(any)
  default = {
    pre = ["10.82.0.64/27"]
    pro = ["10.92.0.64/27"]
  }
}

variable "vnet-ai-pe" {
  type = map(any)
  default = {
    pre = ["10.82.1.0/24"]
    pro = ["10.92.1.0/24"]
  }
}

variable "vnet-ai-aca-env-snet" {
  type = map(any)
  default = {
    pre = ["10.82.2.0/23"]
    pro = ["10.92.2.0/23"]
  }
}

##Firewall Variables
variable "centralFirewall-sku" {
  default = "Basic" //Set Standard or Premium -- Basic not allowed
}

##VMs Variables
variable "ip-vm-spoke1" {
  type = map(any)
  default = {
    pre = "10.80.1.68"
    pro = "10.90.1.68"
  }
}

variable "ip-vm-spoke2" {
  type = map(any)
  default = {
    pre = "10.80.2.68"
    pro = "10.90.2.68"
  }
}

variable "ip-vm-shared" {
  type = map(any)
  default = {
    pre = "10.80.3.10"
    pro = "10.90.3.10"
  }
}

variable "ip-vm-vmhubinfrawin" {
  type = map(any)
  default = {
    pre = "10.80.10.132"
    pro = "10.90.10.132"
  }
}

variable "ip-vm-vmhubinfralnx" {
  type = map(any)
  default = {
    pre = "10.80.10.133"
    pro = "10.90.3.133"
  }
}

variable "ip-vm-sharedlinux" {
  type = map(any)
  default = {
    pre = "10.80.3.70"
    pro = "10.90.3.70"
  }
}

variable "ip-vm-vmgateway" {
  type = map(any)
  default = {
    pre = "10.80.1.70"
    pro = "10.90.1.70"
  }
}

variable "ip-vm-ia-win" {
  type = map(any)
  default = {
    pre = "10.82.0.70"
    pro = "10.92.0.70"
  }
}

variable "ip-privatewaf" {
  type = map(any)
  default = {
    pre = "10.80.11.70"
    pro = "10.90.11.70"
  }
}


