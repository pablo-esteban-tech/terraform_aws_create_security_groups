locals {
  ##################################################
  # DEFAULT SECURITY GROUP
  ##################################################

  # creamos un list con el unico grupo de seguridad que deberia poder tener el atributo is_default = true
  default_security_group_config_map = [
    for 
      i 
    in 
      var.security_groups_config 
    : 
      i
      # se incluye solo al grupo que sea el de por defecto
      if i.is_default == true
  ]

  ##################################################
  # DEFAULT SECURITY GROUP RULES
  ##################################################

  # generamos un map donde cada clave es el nombre que se aplicará a cada regla de salida y seguirá la siguiente sintaxis:
  # <nombre_security_group>_<descripcion_egress_rule>
  # además algunos de los valores son autogenerados
  default_security_group_rules_egress_map = merge([
    for i in local.default_security_group_config_map : 
    {
      for j in i.egress : 
      # key es el nombre del grupo de seguridad
      # las claves de este map serán los nombres de las reglas
      j.description => {
        description = j.description
        
        security_group_name = i.name
        ip_protocol = j.ip_protocol

        from_port = (
          # si ip_protocol vale -1 , entonces en from_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          j.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            j.ports.port != null
            ?
              j.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de from_port
              j.ports.from_port 
        )

        to_port = (
          # si ip_protocol vale -1 , entonces en to_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          j.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            j.ports.port != null
            ?
              j.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de to_port
              j.ports.to_port 
        )

        # como tras los pre checks sabemos que solo uno de los siguientes valores vale algo distinto de null, podemos asignarlos directamente sin realizar ningñun procesamiento adicional
        cidr_ipv4 = j.destination.cidr_ipv4
        referenced_security_group_id = j.destination.referenced_security_group_id
        prefix_list_id = j.destination.prefix_list_id
        self = j.destination.self
      }
    }
  ]...)


  # generamos un map donde cada clave es el nombre que se aplicará a cada regla de entrada y seguirá la siguiente sintaxis:
  # <nombre_security_group>_<descripcion_ingress_rule>
  # además algunos de los valores son autogenerados
  default_security_group_rules_ingress_map = merge([
    for i in local.default_security_group_config_map : 
    {
      for j in i.ingress : 
      # key es el nombre del grupo de seguridad
      # las claves de este map serán los nombres de las reglas
      j.description => {
        description = j.description

        security_group_name = i.name
        ip_protocol = j.ip_protocol

        from_port = (
          # si ip_protocol vale -1 , entonces en from_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          j.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            j.ports.port != null
            ?
              j.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de from_port
              j.ports.from_port 
        )

        to_port = (
          # si ip_protocol vale -1 , entonces en to_port no hay que indicar nada, porque ya se asume que se permite todo, y por tanto se usa null
          j.ip_protocol == "-1" 
          ? 
            null 
          : 
            # si se ha indicado la propiedad port, to_port y from_port valen lo mismo
            j.ports.port != null
            ?
              j.ports.port 
            :
              # si no se ha indicado la propiedad port, se usa el valor de to_port
              j.ports.to_port 
        )

        # como tras los pre checks sabemos que solo uno de los siguientes valores vale algo distinto de null, podemos asignarlos directamente sin realizar ningun procesamiento adicional
        cidr_ipv4 = j.origin.cidr_ipv4
        referenced_security_group_id = j.origin.referenced_security_group_id
        prefix_list_id = j.origin.prefix_list_id
        self = j.origin.self
      }
    }
  ]...)

  ##################################################
  # DEFAULT SECURITY GROUP - OUTPUT
  ##################################################

  # TODO añadir aqui propiedades ingres y egress con los objetos de las reglas
  output_default_security_group = aws_default_security_group.default_security_group

  # TODO cuando integre las reglas del sec group por defecto aqui, esto tendra que cambiar
  output_default_security_group_ingress_rules = aws_vpc_security_group_ingress_rule.default_security_group_rules_ingress

  # TODO cuando integre las reglas del sec group por defecto aqui, esto tendra que cambiar
  output_default_security_group_egress_rules = aws_vpc_security_group_egress_rule.default_security_group_rules_egress


}

