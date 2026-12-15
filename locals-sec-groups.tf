locals {
  ##################################################
  # SECURITY GROUPS
  ##################################################

  # añadimos algunas caracteristicas y etiquetas adicionales a los grupos, y los preparamos para ser consumidos por los recursos que los crean
  security_groups_config = {
    # si solo se quiere validar la entrada al modulo, con esta condicion es suficiente para que no se cree ningun recurso
    for key, value in (
      ! var.validate_only ?
        var.security_groups_config
      :
        {}
    ) : 
    key => merge(
      value,
      {
        vpc_id = var.vpc_config.id
        name = key 

        tags = merge(
          value.tags,
          {
            ##################################################
            # GENERAL
            ##################################################

            Name = key 
            is_default = value.is_default
            vpc_id = var.vpc_config.id
            vpc_name = var.vpc_config.tags.Name

            ##################################################
            # INGRESS
            ##################################################

            ingress_rules_descriptions = join(
              ",",
              [
                for i in value.ingress :
                i.description 
              ]
            )

            ingress_rules_protocols = join(
              ",",
              [
                for i in value.ingress :
                i.ip_protocol 
              ]
            )

            ingress_rules_origins = join(
              ",",
              compact([
                for i in value.ingress :
                (
                  i.origin.cidr_ipv4 != null ?
                    i.origin.cidr_ipv4
                  :
                    i.origin.prefix_list_id != null ?
                      i.origin.prefix_list_id 
                    :
                      i.origin.referenced_security_group_id != null ?
                        i.origin.referenced_security_group_id 
                      :
                        i.origin.self != null ?
                          i.origin.self 
                        :
                          null
                )
              ])
            )

            ingress_rules_ports = join(
              ",",
              compact([
                for i in value.ingress :
                join(
                  ":",
                  [
                    i.description,
                    join(
                      " ",
                      compact([
                        i.ports.from_port,
                        i.ports.to_port,
                        i.ports.port,
                      ])
                    )
                  ]
                )
              ])
            )

            ##################################################
            # EGRESS
            ##################################################

            egress_rules_descriptions = join(
              ",",
              [
                for i in value.egress :
                i.description 
              ]
            )

            egress_rules_protocols = join(
              ",",
              [
                for i in value.egress :
                i.ip_protocol 
              ]
            )

            egress_rules_destinations = join(
              ",",
              compact([
                for i in value.egress :
                (
                  i.destination.cidr_ipv4 != null ?
                    i.destination.cidr_ipv4
                  :
                    i.destination.prefix_list_id != null ?
                      i.destination.prefix_list_id 
                    :
                      i.destination.referenced_security_group_id != null ?
                        i.destination.referenced_security_group_id 
                      :
                        i.destination.self != null ?
                          i.destination.self 
                        :
                          null
                )
              ])
            )

            egress_rules_ports = join(
              ",",
              compact([
                for i in value.egress :
                join(
                  ":",
                  [
                    i.description,
                    join(
                      " ",
                      compact([
                        i.ports.from_port,
                        i.ports.to_port,
                        i.ports.port,
                      ])
                    )
                  ]
                )
              ])
            )
          }
        )
      }
    )
  }

  # aqui se incluyen solo los grupos que no son el de por defecto
  security_groups_config_non_default = {
    for key, value  in local.security_groups_config : 
    key => merge(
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
    # se incluye a los grupos que no sean el de por defecto
    if value.is_default != true
  }

  ##################################################
  # SECURITY GROUP RULES
  ##################################################

  # generamos un map donde cada clave es el nombre que se aplicará a cada regla de salida y seguirá la siguiente sintaxis:
  # <nombre_security_group>_<descripcion_egress_rule>
  # además algunos de los valores son autogenerados
  # este map es creado tras haberse creado el recurso aws_security_group, para poder obtener sus IDs
  __security_group_rules_egress_map = merge([
    for key, value in local.security_groups_config : 
    {
      for i in value.egress : 
      # key es el nombre del grupo de seguridad
      # las claves de este map serán los nombres de las reglas
      "${key}_${i.description}" => {
        description = i.description
        
        security_group_name = key
        
        # el ID del sec group se obtiene de un recurso u otro dependiendo de si se trata del de por defecto o no
        security_group_id = (
          # si el nombre del grupo está entre los que no son por defecto, se obtiene de aws_security_group
          contains(
            keys(local.security_groups_config_non_default),
            key
          ) ?
            aws_security_group.security_groups[key].id
          :
            # en caso contrario, el id se obtiene de aws_default_security_group
            length(aws_default_security_group.default_security_group) > 0 ?
              aws_default_security_group.default_security_group[0].id 
            :
              null
        )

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

        # se calcula si el ID del grupo es el de otro grupo de seguridad, o de este mismo a traves de self = true
        referenced_security_group_id = (
          i.destination.referenced_security_group_id != null ?
            i.destination.referenced_security_group_id
          :
            # si referenced_security_group_id es null, comprobamos si self = true
            i.destination.self == true ? 
              # si se quiere usar el ID de este mismo sec group, se computa
              (
                # si el nombre del grupo está entre los que no son por defecto, se obtiene de aws_security_group
                contains(
                  keys(local.security_groups_config_non_default),
                  key
                ) ?
                  aws_security_group.security_groups[key].id
                :
                  # en caso contrario, el id se obtiene de aws_default_security_group
                  length(aws_default_security_group.default_security_group) > 0 ?
                    aws_default_security_group.default_security_group[0].id 
                  :
                    null
              )
            : 
              # si no eran validas ninguna de las 2 opciones, entonces se ha debido algun otro metodo para indicar el destino
              null
        )

        prefix_list_id = i.destination.prefix_list_id
        self = i.destination.self

        tags = {
          Name = i.description
          egress = true
          ingress = false

          security_group_name = key

          ip_protocol = i.ip_protocol

          destination_cidr_ipv4 = i.destination.cidr_ipv4

          destination_prefix_list_id = i.destination.prefix_list_id

          references_self = i.destination.self
        }
      }
    }
  ]...)
  
  # un map muy similar al anterior, que es el usado para la creacion de las reglas, simplemente añade algunas etiquetas en base a los valores computados en el map anterior
  security_group_rules_egress_map = {
    for key, value in local.__security_group_rules_egress_map : 
    key => merge( 
      value, 
      {
        tags = merge(
          value.tags,
          {
            security_group_id = value.security_group_id 

            referenced_security_group_id = value.referenced_security_group_id 

            from_port = value.from_port 

            to_port = value.to_port 
          }
        )
      }
    )
  }

  # generamos un map donde cada clave es el nombre que se aplicará a cada regla de entrada y seguirá la siguiente sintaxis:
  # <nombre_security_group>_<descripcion_ingress_rule>
  # además algunos de los valores son autogenerados
  # este map es creado tras haberse creado el recurso aws_security_group, para poder obtener sus IDs
  __security_group_rules_ingress_map = merge([
    for key, value in local.security_groups_config : 
    {
      for i in value.ingress : 
      # key es el nombre del grupo de seguridad
      # las claves de este map serán los nombres de las reglas
      "${key}_${i.description}" => {
        description = i.description

        security_group_name = key

        # el ID del sec group se obtiene de un recurso u otro dependiendo de si se trata del de por defecto o no
        security_group_id = (
          # si el nombre del grupo está entre los que no son por defecto, se obtiene de aws_security_group
          contains(
            keys(local.security_groups_config_non_default),
            key
          ) ?
            aws_security_group.security_groups[key].id
          :
            # en caso contrario, el id se obtiene de aws_default_security_group
            length(aws_default_security_group.default_security_group) > 0 ?
              aws_default_security_group.default_security_group[0].id 
            :
              null
        )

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

        # se calcula si el ID del grupo es el de otro grupo de seguridad, o de este mismo a traves de self = true
        referenced_security_group_id = (
          i.origin.referenced_security_group_id != null ?
            i.origin.referenced_security_group_id
          :
            # si referenced_security_group_id es null, comprobamos si self = true
            i.origin.self == true ? 
              # si se quiere usar el ID de este mismo sec group, se computa
              (
                # si el nombre del grupo está entre los que no son por defecto, se obtiene de aws_security_group
                contains(
                  keys(local.security_groups_config_non_default),
                  key
                ) ?
                  aws_security_group.security_groups[key].id
                :
                  # en caso contrario, el id se obtiene de aws_default_security_group
                  length(aws_default_security_group.default_security_group) > 0 ?
                    aws_default_security_group.default_security_group[0].id 
                  :
                    null
              )
            : 
              # si no eran validas ninguna de las 2 opciones, entonces se ha debido algun otro metodo para indicar el destino
              null
        )

        prefix_list_id = i.origin.prefix_list_id
        self = i.origin.self

        tags = {
          Name = i.description
          egress = false
          ingress = true

          security_group_name = key

          ip_protocol = i.ip_protocol

          destination_cidr_ipv4 = i.origin.cidr_ipv4

          destination_prefix_list_id = i.origin.prefix_list_id

          references_self = i.origin.self
        }
      }
    }
  ]...)

  # un map muy similar al anterior, que es el usado para la creacion de las reglas, simplemente añade algunas etiquetas en base a los valores computados en el map anterior
  security_group_rules_ingress_map = {
    for key, value in local.__security_group_rules_ingress_map : 
    key => merge( 
      value, 
      {
        tags = merge(
          value.tags,
          {
            security_group_id = value.security_group_id 

            referenced_security_group_id = value.referenced_security_group_id 

            from_port = value.from_port 

            to_port = value.to_port 
          }
        )
      }
    )
  }

  ##################################################
  # SECURITY GROUP - OUTPUT
  ##################################################

  # el objeto de los grupos de seguridad pero se añaden las propiedades ingres y egress con los objetos de las reglas
  output_security_groups = {
    for key, value in aws_security_group.security_groups : 
    key => merge(
      value, 
      {
        ingress_rules = {
          for key_rule, value_rule in aws_vpc_security_group_ingress_rule.ingress :
          value_rule.description => value_rule
          if value_rule.tags.security_group_name == aws_security_group.security_groups[key].tags.Name
        }

        egress_rules = {
          for key_rule, value_rule in aws_vpc_security_group_egress_rule.egress :
          value_rule.description => value_rule
          if value_rule.tags.security_group_name == aws_security_group.security_groups[key].tags.Name
        }
      }
    )
  }

  output_ingress_rules = aws_vpc_security_group_ingress_rule.ingress

  output_ingress_rules_per_security_group = {
    for 
      i 
    in
      keys(local.security_groups_config)
    : 
      i => {
        for 
          j 
        in 
          aws_vpc_security_group_ingress_rule.ingress 
        :
          j.tags.Name => j 
          if (
            j.tags.security_group_id
            == 
            # averiguar si se trata del sec group por defecto o no, para determinar de qué recurso obtener su ID
            (
              contains(
                keys(local.security_groups_config_non_default),
                i 
              ) ?
                aws_security_group.security_groups[i].id 
              :
                # averiguar si se ha creado el sec group por defecto o no
                (
                  length(aws_default_security_group.default_security_group) > 0 ?
                    aws_default_security_group.default_security_group[0].id
                  : 
                    null
                )
            )
          )
      }
  }

  output_egress_rules = aws_vpc_security_group_egress_rule.egress

  output_egress_rules_per_security_group = {
    for 
      i 
    in
      keys(local.security_groups_config)
    : 
      i => {
        for 
          j 
        in 
          aws_vpc_security_group_egress_rule.egress 
        :
          j.tags.Name => j 
          if (
            j.tags.security_group_id
            == 
            # averiguar si se trata del sec group por defecto o no, para determinar de qué recurso obtener su ID
            (
              contains(
                keys(local.security_groups_config_non_default),
                i 
              ) ?
                aws_security_group.security_groups[i].id 
              :
                # averiguar si se ha creado el sec group por defecto o no
                (
                  length(aws_default_security_group.default_security_group) > 0 ?
                    aws_default_security_group.default_security_group[0].id
                  : 
                    null
                )
            )
          )
      }
  }
}

