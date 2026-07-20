resource "azurerm_resource_group" "main" {
  name = "rg-container-pipeline-${var.yourname}"
  location = var.location
}

resource "azurerm_container_registry" "staging" {
    name = "acrstaging${var.yourname}"
    resource_group_name = azurerm_resource_group.main.name
    location = azurerm_resource_group.main.location
    sku = "Basic"
    admin_enabled = false
}

resource "azurerm_container_registry" "prod" {
    name = "acrprod${var.yourname}"
    resource_group_name = azurerm_resource_group.main.name
    location = azurerm_resource_group.main.location
    sku = "Basic"
    admin_enabled = false
}

resource "azurerm_azuread_application" "staging" {
    display_name = "acr-staging-${var.yourname}"
    owners = [data.azuread_client_config.current.object_id]
}

resource "azurerm_service_principal" "staging" {
    application_id = azuread_application.staging.application_id
    app_role_assignment_required = false
    owners = [data.azurerad_client_config.current.object_id]
}

resource "azuread_service_principal_password" "staging" {
    service_principal_id = azuread_service_principal.staging.id
    rotate_when_changed = { rotation_id = "v1" }
}

resource "azurerm_role_assignment" "staging" {
    scope = azurerm_contaiter_registry.staging.id
    role_definition_name = "AcrPush"
    principal_id = azuread_service_principal.staging.id
}

resource "azurerm_azuerrm_role_assignment" "staging_pull" {
    scope = azurerm_container_registry.staging.id
    role_definition_name = "AcrPull"
    principal_id = azuread_service_principal.staging.id
}

resource "azuread_application" "prod" {
    display_name = "acr-prod-${var.yourname}"
    owners = [data.azuread_client_config.current.object_id]
}

resource "azuread_service_principal" "prod" {
    application_id = azuread_application.prod.application_id
    app_role_assignment_required = false
    owners = [data.azuread_client_config.current.object_id]
}

resource "azuread_service_principal_password" "prod" {
    service_principal_id = azuread_service_principal.prod.id
    rotate_when_changed = { rotation_id = "v1" }
}

resource "azurerm_role_assignment" "prod" {
    scope = azurerm_container_registry.prod.id
    role_definition_name = "AcrPush"
    principal_id = azuread_service_principal.prod.id
}

resource "azurerm_role_assignment" "prod_pull" {
    scope = azurerm_container_registry.prod.id
    role_definition_name = "AcrPull"
    principal_id = azuread_service_principal.prod.id
}
