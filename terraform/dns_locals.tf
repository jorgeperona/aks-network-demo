locals {
  name = "pc-we-dnsrsv-c-"    # TODO: Define the name of the resources
  private_dns_zones = toset([ # https://docs.microsoft.com/en-us/azure/private-link/private-endpoint-dns
    # "privatelink.azure-automation.net",              # Azure Automation / (Microsoft.Automation/automationAccounts) / Webhook, DSCAndHybridWorker
    # "privatelink.database.windows.net", # Azure SQL Database (Microsoft.Sql/servers) / sqlServer
    # "privatelink.sql.azuresynapse.net",              # Azure Synapse Analytics (Microsoft.Synapse/workspaces) / Sql - (Microsoft.Synapse/workspaces) / SqlOnDemand
    # "privatelink.dev.azuresynapse.net",              # Azure Synapse Analytics (Microsoft.Synapse/workspaces) / Dev
    # "privatelink.azuresynapse.net",                  # Azure Synapse Studio (Microsoft.Synapse/privateLinkHubs) / Web
    "privatelink.blob.core.windows.net", # Storage account (Microsoft.Storage/storageAccounts) / Blob (blob, blob_secondary) - Azure Monitor (Microsoft.Insights/privateLinkScopes) / azuremonitor
    # "privatelink.table.core.windows.net",            # Storage account (Microsoft.Storage/storageAccounts) / Table (table, table_secondary)
    # "privatelink.queue.core.windows.net",            # Storage account (Microsoft.Storage/storageAccounts) / Queue (queue, queue_secondary)
    # "privatelink.file.core.windows.net", # Storage account (Microsoft.Storage/storageAccounts) / File (file, file_secondary)
    # "privatelink.web.core.windows.net",              # Storage account (Microsoft.Storage/storageAccounts) / Web (web, web_secondary)
    # "privatelink.dfs.core.windows.net",              # Azure Data Lake File System Gen2 (Microsoft.Storage/storageAccounts) / Data Lake File System Gen2 (dfs, dfs_secondary)
    # "privatelink.documents.azure.com",               # Azure Cosmos DB (Microsoft.AzureCosmosDB/databaseAccounts) / SQL
    # "privatelink.mongo.cosmos.azure.com",            # Azure Cosmos DB (Microsoft.AzureCosmosDB/databaseAccounts) / MongoDB
    # "privatelink.cassandra.cosmos.azure.com",        # Azure Cosmos DB (Microsoft.AzureCosmosDB/databaseAccounts) / Cassandra
    # "privatelink.gremlin.cosmos.azure.com",          # Azure Cosmos DB (Microsoft.AzureCosmosDB/databaseAccounts) / Gremlin
    # "privatelink.table.cosmos.azure.com",            # Azure Cosmos DB (Microsoft.AzureCosmosDB/databaseAccounts) / Table
    # "privatelink.batch.azure.com",                   # Azure Batch (Microsoft.Batch/batchAccounts) / batchAccount - (Microsoft.Batch/batchAccounts) / nodeManagement
    # "privatelink.postgres.database.azure.com", # Azure Database for PostgreSQL - Single server (Microsoft.DBforPostgreSQL/servers) / postgresqlServer
    # "privatelink.mysql.database.azure.com",    # Azure Database for MySQL (Microsoft.DBforMySQL/servers) / mysqlServer
    # "privatelink.mariadb.database.azure.com",  # Azure Database for MariaDB (Microsoft.DBforMariaDB/servers) / mariadbServer
    "privatelink.vaultcore.azure.net", # Azure Key Vault (Microsoft.KeyVault/vaults) / vault
    # "privatelink.managedhsm.azure.net",              # Azure Key Vault (Microsoft.KeyVault/managedHSMs) / Managed HSMs
    # "privatelink.search.windows.net",                # Azure Search (Microsoft.Search/searchServices) / searchService
    # "privatelink.azurecr.io", # Azure Container Registry (Microsoft.ContainerRegistry/registries) / registry
    # "privatelink.azconfig.io",                       # Azure App Configuration (Microsoft.AppConfiguration/configurationStores) / configurationStores
    # "privatelink.siterecovery.windowsazure.com", # Azure Site Recovery (Microsoft.RecoveryServices/vaults) / AzureSiteRecovery
    # "privatelink.servicebus.windows.net",            # Azure Event Hubs (Microsoft.EventHub/namespaces) / namespace - Azure Service Bus (Microsoft.ServiceBus/namespaces) / namespace - Azure IoT Hub (Microsoft.Devices/IotHubs) / iotHub - Azure Relay (Microsoft.Relay/namespaces) / namespace
    # "privatelink.azure-devices.net",                 # Azure IoT Hub (Microsoft.Devices/IotHubs) / iotHub
    # "privatelink.azure-devices-provisioning.net",    # Azure IoT Hub Device Provisioning Service (Microsoft.Devices/ProvisioningServices) / iotDps
    # "privatelink.eventgrid.azure.net",               # Azure Event Grid (Microsoft.EventGrid/topics) / topic - (Microsoft.EventGrid/domains) / domain
    # "privatelink.azurewebsites.net", # Azure Web Apps (Microsoft.Web/sites) / sites
    # "privatelink.api.azureml.ms",                    # Azure Machine Learning (Microsoft.MachineLearningServices/workspaces) / amlworkspace
    # "privatelink.notebooks.azure.net",               # Azure Machine Learning (Microsoft.MachineLearningServices/workspaces) / amlworkspace
    # "privatelink.service.signalr.net",               # SignalR (Microsoft.SignalRService/SignalR) / signalR
    # "privatelink.monitor.azure.com",             # Azure Monitor (Microsoft.Insights/privateLinkScopes) / azuremonitor
    # "privatelink.oms.opinsights.azure.com",      # Azure Monitor (Microsoft.Insights/privateLinkScopes) / azuremonitor
    # "privatelink.ods.opinsights.azure.com",      # Azure Monitor (Microsoft.Insights/privateLinkScopes) / azuremonitor
    # "privatelink.agentsvc.azure-automation.net", # Azure Monitor (Microsoft.Insights/privateLinkScopes) / azuremonitor
    # "privatelink.applicationinsights.azure.com", # Azure Monitor (Microsoft.Insights/privateLinkScopes) / azuremonitor
    # "privatelink.cognitiveservices.azure.com",       # Cognitive Services (Microsoft.CognitiveServices/accounts) / account
    # "privatelink.openai.azure.com",                  # Cognitive Services (Microsoft.CognitiveServices/accounts) / account
    # "privatelink.datafactory.azure.net",             # Azure Data Factory (Microsoft.DataFactory/factories) / dataFactory
    # "privatelink.adf.azure.com",                     # Azure Data Factory (Microsoft.DataFactory/factories) / portal
    # "privatelink.redis.cache.windows.net",           # Azure Cache for Redis (Microsoft.Cache/Redis) / redisCache
    # "privatelink.redisenterprise.cache.azure.net",   # Azure Cache for Redis Enterprise (Microsoft.Cache/RedisEnterprise) / redisCache
    # "privatelink.purview.azure.com",                 # Azure Purview (Microsoft.Purview) / account
    # "privatelink.purviewstudio.azure.com",           # Azure Purview (Microsoft.Purview) / portal
    # "privatelink.digitaltwins.azure.net",            # Azure Digital Twins (Microsoft.DigitalTwins) / digitalTwinsInstances
    # "privatelink.azurehdinsight.net",                # Azure HDInsight (Microsoft.HDInsight)
    # "privatelink.his.arc.azure.com",                 # Azure Arc (Microsoft.HybridCompute) / hybridcompute
    # "privatelink.guestconfiguration.azure.com",      # Azure Arc (Microsoft.HybridCompute) / hybridcompute
    # "privatelink.kubernetesconfiguration.azure.com", # Azure Arc (Microsoft.HybridCompute) / hybridcompute
    # "privatelink.media.azure.net",                   # Azure Media Services (Microsoft.Media) / keydelivery, liveevent, streamingendpoint
    # "privatelink.azurestaticapps.net",               # Azure Static Web Apps (Microsoft.Web/staticSites) / staticSites
    # "privatelink.prod.migration.windowsazure.com",   # Azure Migrate (Microsoft.Migrate) / migrate projects, assessment project and discovery site
    # "privatelink.azure-api.net",                     # Azure API Management (Microsoft.ApiManagement/service) / gateway
    # "privatelink.analysis.windows.net",              # Microsoft PowerBI (Microsoft.PowerBI/privateLinkServicesForPowerBI)
    # "privatelink.pbidedicated.windows.net",          # Microsoft PowerBI (Microsoft.PowerBI/privateLinkServicesForPowerBI)
    # "privatelink.tip1.powerquery.microsoft.com",     # Microsoft PowerBI (Microsoft.PowerBI/privateLinkServicesForPowerBI)
    # "privatelink.directline.botframework.com",       # Azure Bot Service (Microsoft.BotService/botServices) / Bot
    # "privatelink.token.botframework.com",            # Azure Bot Service (Microsoft.BotService/botServices) / Token
    # "privatelink.workspace.azurehealthcareapis.com", # Azure Health Data Services (Microsoft.HealthcareApis/workspaces) / healthcareworkspace
    # "privatelink.fhir.azurehealthcareapis.com",      # Azure Health Data Services (Microsoft.HealthcareApis/workspaces) / healthcareworkspace
    # "privatelink.dicom.azurehealthcareapis.com",     # Azure Health Data Services (Microsoft.HealthcareApis/workspaces) / healthcareworkspace
    # "privatelink.azuredatabricks.net",               # Azure Databricks (Microsoft.Databricks/workspaces) / databricks_ui_api, browser_authentication
    # "privatelink-global.wvd.microsoft.com"           # Azure Virtual Desktop (Microsoft.DesktopVirtualization/workspaces) / global
    # "privatelink.wvd.microsoft.com"                  # Azure Virtual Desktop (Microsoft.DesktopVirtualization/workspaces and Microsoft.DesktopVirtualization/hostpools) / feed, connection
    # "privatelink.{dnsPrefix}.database.windows.net",     # Azure SQL Managed Instance (Microsoft.Sql/managedInstances)
    # "privatelink.{region}.azmk8s.io",                   # Azure Kubernetes Service - Kubernetes API (Microsoft.ContainerService/managedClusters) / management
    # "privatelink.{regionCode}.backup.windowsazure.com", # Azure Backup (Microsoft.RecoveryServices/vaults) / AzureBackup
    # "{region}.privatelink.afs.azure.net",               # Azure File Sync (Microsoft.StorageSync/storageSyncServices) / afs
    # "privatelink.{region}.kusto.windows.net",           # Azure Data Explorer (Microsoft.Kusto)
    # "privatelink.{partitionId}.azurestaticapps.net",    # Azure Static Web Apps (Microsoft.Web/staticSites) / staticSites
    # "privatelink.azure-api.net"                           # Azure APIM
  ])
}
