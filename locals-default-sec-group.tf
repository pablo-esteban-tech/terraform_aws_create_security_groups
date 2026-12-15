locals {
  ##################################################
  # DEFAULT SECURITY GROUP
  ##################################################

  # creamos un list con el unico grupo de seguridad que deberia poder tener el atributo is_default = true
  default_security_group_config = [
    for key, value  in local.security_groups_config : 
    merge(
      value,
      {
        tags = merge(
          value.tags,
          {
            created_on = time_static.security_group_creation[key].rfc3339
            modified_on = time_static.security_group_modification[key].rfc3339
          }
        )
      }
    )
    # se incluye solo al grupo que sea el de por defecto
    if value.is_default == true
  ]

  ##################################################
  # DEFAULT SECURITY GROUP - OUTPUT
  ##################################################

  # el objeto del grupo de seguridad por defecto pero se añaden las propiedades ingres y egress con los objetos de las reglas
  output_default_security_group = merge(
    (
      length(aws_default_security_group.default_security_group) > 0 ?
        aws_default_security_group.default_security_group[0]
      :
        null 
    ),
    (
      length(aws_default_security_group.default_security_group) > 0 ?
        {
          # obtenemos las reglas de ingress que pertenecen a este grupo, y las disponemos en un map, donde las claves son los nombres de las reglas
          ingress_rules = {
            for key, value in aws_vpc_security_group_ingress_rule.ingress :
            value.tags.Name => value 
            if value.tags.security_group_name == aws_default_security_group.default_security_group[0].tags.Name
          }

          egress_rules = {
            for key, value in aws_vpc_security_group_egress_rule.egress :
            value.tags.Name => value 
            if value.tags.security_group_name == aws_default_security_group.default_security_group[0].tags.Name
          }
        }
      :
        null
    )
  )
}

