locals {
  ##################################################
  # SECURITY GROUPS
  ##################################################

  # convertir var.security_groups_config, que es un list(object) en un map(object), donde las claves son el nombre de los grupos de seguridad
  security_groups_config_map = {
    for 
      i 
    in 
      var.security_groups_config 
    : 
      # las claves son el nombre de los grupos de seguridad
      i.name => i
      # se incluye a todos los grupos salvo al de por defecto
      if i.is_default != true
  }

  ##################################################
  # SECURITY GROUP RULES
  ##################################################

  # generamos un map donde cada clave es el nombre que se aplicará a cada regla de salida y seguirá la siguiente sintaxis:
  # <nombre_security_group>_<descripcion_egress_rule>
  # además algunos de los valores son autogenerados
  security_group_rules_egress_map = merge([
    for key, value in local.security_groups_config_map : 
    {
      for i in value.egress : 
      # key es el nombre del grupo de seguridad
      # las claves de este map serán los nombres de las reglas
      "${key}_${i.description}" => {
        description = i.description
        
        security_group_name = key
        ip_protocol = i.ip_protocol

        from_port = (
          # si ip_protocol vale -1 , entonces en from_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          i.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            i.ports.port != null
            ?
              i.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de from_port
              i.ports.from_port 
        )

        to_port = (
          # si ip_protocol vale -1 , entonces en to_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          i.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            i.ports.port != null
            ?
              i.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de to_port
              i.ports.to_port 
        )

        # como tras los pre checks sabemos que solo uno de los siguientes valores vale algo distinto de null, podemos asignarlos directamente sin realizar ningñun procesamiento adicional
        cidr_ipv4 = i.destination.cidr_ipv4
        referenced_security_group_id = i.destination.referenced_security_group_id
        prefix_list_id = i.destination.prefix_list_id
        self = i.destination.self
      }
    }
  ]...)


  # generamos un map donde cada clave es el nombre que se aplicará a cada regla de entrada y seguirá la siguiente sintaxis:
  # <nombre_security_group>_<descripcion_ingress_rule>
  # además algunos de los valores son autogenerados
  security_group_rules_ingress_map = merge([
    for key, value in local.security_groups_config_map : 
    {
      for i in value.ingress : 
      # key es el nombre del grupo de seguridad
      # las claves de este map serán los nombres de las reglas
      "${key}_${i.description}" => {
        description = i.description

        security_group_name = key
        ip_protocol = i.ip_protocol

        from_port = (
          # si ip_protocol vale -1 , entonces en from_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          i.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            i.ports.port != null
            ?
              i.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de from_port
              i.ports.from_port 
        )

        to_port = (
          # si ip_protocol vale -1 , entonces en to_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          i.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            i.ports.port != null
            ?
              i.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de to_port
              i.ports.to_port 
        )

        # como tras los pre checks sabemos que solo uno de los siguientes valores vale algo distinto de null, podemos asignarlos directamente sin realizar ningun procesamiento adicional
        cidr_ipv4 = i.origin.cidr_ipv4
        referenced_security_group_id = i.origin.referenced_security_group_id
        prefix_list_id = i.origin.prefix_list_id
        self = i.origin.self
      }
    }
  ]...)

  ##################################################
  # SECURITY GROUP - OUTPUT
  ##################################################

  # TODO añadir aqui propiedades ingres y egress con los objetos de las reglas
  output_security_groups = aws_security_group.security_groups

  # TODO cuando integre las reglas del sec group por defecto aqui, esto tendra que cambiar
  output_ingress_rules = aws_vpc_security_group_ingress_rule.security_group_rules_ingress

  # TODO cuando integre las reglas del sec group por defecto aqui, esto tendra que cambiar
  output_ingress_rules_per_security_group = {
    for 
      i 
    in
      keys(aws_security_group.security_groups)
    : 
      i => {
        for 
          j 
        in 
          aws_vpc_security_group_ingress_rule.security_group_rules_ingress 
        :
          j.tags.Name => j 
          if (
            j.tags.security_group_id
            == 
            aws_security_group.security_groups[i].id 
          )
      }
  }

  # TODO cuando integre las reglas del sec group por defecto aqui, esto tendra que cambiar
  output_egress_rules = aws_vpc_security_group_egress_rule.security_group_rules_egress

  # TODO cuando integre las reglas del sec group por defecto aqui, esto tendra que cambiar
  output_egress_rules_per_security_group = {
    for 
      i 
    in
      keys(aws_security_group.security_groups)
    : 
      i => {
        for 
          j 
        in 
          aws_vpc_security_group_egress_rule.security_group_rules_egress 
        :
          j.tags.Name => j 
          if (
            j.tags.security_group_id 
            == 
            aws_security_group.security_groups[i].id
          )
      }
  }
}

