# Fichero de variables para Terraform. Aquí se definen las variables que se utilizarán en los archivos .tf.
# DEPLOYMENT LOCATION y ENVIRONMENTNAME Son matrices de valores. Revisa las opciones en el fichero variables.tf.
#   Puedes añadir mas opciones si lo necesitas.



## Tenant 
#Subscription and Location
RG_NAME = ""
TENANTID = ""
SUBSCRIPTION = ""
DEPLOYMENTLOCATION = "spaincentral" ## Opciones en var.regioncodedefinition
ENVIRONMENTNAME = "pro" 

####### DNS #######
dnsdomainname = "demolab.es"

####### AKS #######
# ActiveDirectory Admins Group Object IDs
ADMIN_GROUP_OBJECT_IDS_AKS = ["728f5a13-2aec-465922"]  