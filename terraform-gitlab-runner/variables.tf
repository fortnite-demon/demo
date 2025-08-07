####################################################
#
# General settings
#
####################################################

variable "folder_id" {
  type    = string
  default = null
}

variable "zone" {
  type    = string
  default = null
}


####################################################
#
# Feature flags
#
####################################################

# !! In dev
#variable "runner_in_docker_compose" {
#  type    = bool
#  default = false
#}


####################################################
#
# Naming
#
####################################################

variable "runners_name_preffix" {
  type    = string
  default = "gitlab-runner"
}


####################################################
#
# Common GitLab Runners settings
#
####################################################

variable "admin_name" {
  type    = string
  default = "runner-admin"
}

variable "admin_ssh_public_key" {
  type = string
}

variable "runner_registration_args" {
  type    = map(string)
  default = null
}

variable "platform_id" {
  type    = string
  default = "standard-v3"
}

variable "resources" {
  type = object({
    cores  = number
    memory = number

    core_fraction = optional(number, 100)
  })
  default = {
    cores  = 2
    memory = 2
  }
}

variable "net_ifaces" {
  type = list(object({
    subnet_id = string

    nat = optional(bool, false)
  }))
  default = null
}

variable "boot_disk" {
  type = object({
    mode        = optional(string)
    disk_id     = optional(string)
    device_name = optional(string)
    auto_delete = optional(bool)
  })
  default = {}
}

variable "boot_disk_initialize_params" {
  type = object({
    block_size  = optional(number)
    image_id    = optional(string)
    kms_key_id  = optional(string)
    name        = optional(string)
    size        = optional(number)
    snapshot_id = optional(string)
    type        = optional(string)
  })
  default = {}
}

variable "preemptible" {
  type    = bool
  default = null
}


####################################################
#
# Cloud-config settings
#
####################################################

variable "cloud_config_packages" {
  type    = list(string)
  default = ["curl", "git", "ca-certificates"]
}

variable "cloud_config_users" {
  type    = list(any)
  default = null
}

variable "cloud_config_runcmd" {
  type = list(string)
  default = [
    "curl -L https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh | bash",
    "apt-get install gitlab-runner -yq"
  ]
}

variable "cloud_config_additional_config" {
  type    = any
  default = null
}


####################################################
#
# GitLab Runners
#
####################################################

variable "runners" {
  type = list(object({
    runner_registration_token = string

    ## Optional specific settings
    ##

    runner_registration_args  = optional(map(string))

    # @section Cloud-config
    cloud_config_packages          = optional(list(string))
    cloud_config_users             = optional(list(any))
    cloud_config_runcmd            = optional(any)
    cloud_config_additional_config = optional(any)
    # @endsection

    # @section Standard (zone, resources, etc.)
    zone      = optional(string)
    folder_id = optional(string)

    platform_id = optional(string)

    resources = optional(object({
      cores         = optional(number)
      memory        = optional(number)
      core_fraction = optional(number)
    }), {})

    net_ifaces = optional(list(object({
      subnet_id = string

      nat = optional(bool, false)
    })))

    boot_disk = optional(object({
      mode        = optional(string)
      disk_id     = optional(string)
      device_name = optional(string)
      auto_delete = optional(bool)
    }), {})

    boot_disk_initialize_params = optional(object({
      block_size  = optional(number)
      image_id    = optional(string)
      kms_key_id  = optional(string)
      name        = optional(string)
      size        = optional(number)
      snapshot_id = optional(string)
      type        = optional(string)
    }), {})

    preemptible = optional(bool)
    # @endsection
  }))
  default = null
}
