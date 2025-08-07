resource "yandex_compute_instance" "runner" {
  for_each = var.runners != null ? {
    for v in var.runners : substr(v.runner_registration_token, -6, -1) => v
  } : {}

  zone      = coalesce(each.value.zone, local.zone)
  folder_id = coalesce(each.value.folder_id, local.folder_id)

  name     = lower(format("%s-%s", var.runners_name_preffix, each.key))
  hostname = lower(format("%s-%s", var.runners_name_preffix, each.key))

  platform_id = coalesce(each.value.platform_id, var.platform_id)

  resources {
    cores         = coalesce(each.value.resources.cores, var.resources.cores)
    memory        = coalesce(each.value.resources.memory, var.resources.memory)
    core_fraction = coalesce(each.value.resources.core_fraction, var.resources.core_fraction)
  }

  dynamic "network_interface" {
    for_each = each.value.net_ifaces != null ? each.value.net_ifaces : var.net_ifaces
    iterator = net_iface

    content {
      nat       = net_iface.value.nat
      subnet_id = net_iface.value.subnet_id
    }
  }

  boot_disk {
    mode        = try(coalesce(each.value.boot_disk.mode, var.boot_disk.mode), null)
    auto_delete = try(coalesce(each.value.boot_disk.auto_delete, var.boot_disk.auto_delete), null)
    disk_id     = try(coalesce(each.value.boot_disk.disk_id, var.boot_disk.disk_id), null)
    device_name = try(coalesce(each.value.boot_disk.device_name, var.boot_disk.device_name), null)
    initialize_params {
      block_size  = try(coalesce(each.value.boot_disk_initialize_params.block_size, var.boot_disk_initialize_params.block_size), null)
      image_id    = try(coalesce(each.value.boot_disk_initialize_params.image_id, var.boot_disk_initialize_params.image_id), null)
      name        = try(coalesce(each.value.boot_disk_initialize_params.name, var.boot_disk_initialize_params.name), null)
      size        = try(coalesce(each.value.boot_disk_initialize_params.size, var.boot_disk_initialize_params.size), null)
      kms_key_id  = try(coalesce(each.value.boot_disk_initialize_params.kms_key_id, var.boot_disk_initialize_params.kms_key_id), null)
      type        = try(coalesce(each.value.boot_disk_initialize_params.type, var.boot_disk_initialize_params.type), null)
      snapshot_id = try(coalesce(each.value.boot_disk_initialize_params.snapshot_id, var.boot_disk_initialize_params.snapshot_id), null)
    }
  }

  scheduling_policy {
    preemptible = coalesce(each.value.preemptible, var.preemptible, false)
  }

  metadata = {
    user-data = templatefile(
      "${path.module}/templates/cloud-config.tftpl",
      {
        admin_name           = var.admin_name
        admin_ssh_public_key = var.admin_ssh_public_key

        runner_register_token = each.value.runner_registration_token
        runner_register_args  = merge(var.runner_registration_args, each.value.runner_registration_args)

        packages = try(yamlencode(coalesce(each.value.cloud_config_packages, var.cloud_config_packages)), "")
        users    = try(yamlencode(coalesce(each.value.cloud_config_uses, var.cloud_config_users)), "")
        runcmd   = try(yamlencode(coalesce(each.value.cloud_config_runcmd, var.cloud_config_runcmd)), "")

        additional_config = try(yamlencode(coalesce(each.value.cloud_config_additional_config, var.cloud_config_additional_config)), "")
      }
    )
  }
}
