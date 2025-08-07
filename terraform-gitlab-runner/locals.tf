locals {
  ## General settings
  folder_id = coalesce(var.folder_id, data.yandex_client_config.client.folder_id)
  zone      = coalesce(var.zone, data.yandex_client_config.client.zone)
}
