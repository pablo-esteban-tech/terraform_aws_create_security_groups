locals {
  ##################################################
  # SECURITY GROUPS - TIME
  ##################################################

  # map con todos los SGs, donde sus propiedades se convierten en strings para ser procesados con los recursos time_static
  security_groups_for_time_trigger_map = {
    for key, value in local.security_groups_config :
    key => {
      description = value.description
      is_default = value.is_default
      vpc_id = value.vpc_id

      tags_names = join(
        ",",
        keys(value.tags)
      )

      tags_values = join(
        ",",
        compact([
          for key_tag, value_tag in value.tags :
          value_tag
        ])
      )
    }
  }
}