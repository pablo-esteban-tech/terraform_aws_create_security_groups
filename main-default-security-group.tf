##################################################
# DEFAULT SECURITY GROUP
##################################################

resource "aws_default_security_group" "default_security_group" {
  depends_on = [ 
    null_resource.pre_check_main
  ]
  
  lifecycle {
    create_before_destroy = true 
  }

  vpc_id = var.vpc_config.id
  
  tags = {
    Name = local.default_security_group_config_map[count.index].name
    is_default = true
    vpc_id = var.vpc_config.id
  }

  # como de este tipo de grupo solo vamos a crear uno como maximo, usamos count
  count = (
    length(local.default_security_group_config_map) > 0 ? 
      1 
    : 
      0
    )
}

##################################################
# EGRESS RULES
##################################################

resource "aws_vpc_security_group_egress_rule" "default_security_group_rules_egress" {
  for_each = local.default_security_group_rules_egress_map

  description = each.value.description

  security_group_id = aws_default_security_group.default_security_group[0].id

  ip_protocol = each.value.ip_protocol

  # valores generados en local.default_security_group_rules_egress_map, que valen null o lo que haga falta según la circunstancia
  from_port = each.value.from_port
  to_port = each.value.to_port

  # valores de destino, si valen null no se los tiene en cuenta, y tras los pre checks, tenemos la seguridad que solo uno de ellos tiene valor
  cidr_ipv4 = each.value.cidr_ipv4    
  # se calcula si el ID del grupo es el de otro grupo de seguridad, o de este mismo a traves de self = true
  referenced_security_group_id = (
    each.value.referenced_security_group_id != null ? 
      each.value.referenced_security_group_id
    : 
      # si referenced_security_group_id es null, comprobamos si self = true y en ese caso se usa el ID del propio grupo de seguridad de esta regla
      each.value.self == true ? 
        aws_default_security_group.default_security_group[0].id
      : 
        # si no eran validas ninguna de las 2 opciones, entonces se ha debido algun otro metodo para indicar el destino
        null
  ) 
  prefix_list_id = each.value.prefix_list_id

  tags = {
    Name = each.value.description

    egress = true

    security_group_name = aws_default_security_group.default_security_group[0].tags.Name

    security_group_id = aws_default_security_group.default_security_group[0].id

    ip_protocol = each.value.ip_protocol

    from_port = each.value.from_port
    to_port = each.value.to_port

    destination_cidr_ipv4 = each.value.cidr_ipv4

    destination_referenced_security_group_id = each.value.referenced_security_group_id

    destination_prefix_list_id = each.value.prefix_list_id
  }
}


##################################################
# INGRESS RULES
##################################################

resource "aws_vpc_security_group_ingress_rule" "default_security_group_rules_ingress" {
  for_each = local.default_security_group_rules_ingress_map

  description = each.value.description

  security_group_id = aws_default_security_group.default_security_group[0].id

  ip_protocol = each.value.ip_protocol

  # valores generados en local.security_group_rules_ingress_map, que valen null o lo que haga falta según la circunstancia
  from_port = each.value.from_port
  to_port = each.value.to_port

  # valores de destino, si valen null no se los tiene en cuenta, y tras los pre checks, tenemos la seguridad que solo uno de ellos tiene valor
  cidr_ipv4 = each.value.cidr_ipv4    
  # se calcula si el ID del grupo es el de otro grupo de seguridad, o de este mismo a traves de self = true
  referenced_security_group_id = (
    each.value.referenced_security_group_id != null ? 
      each.value.referenced_security_group_id
    : 
      # si referenced_security_group_id es null, comprobamos si self = true y en ese caso se usa el ID del propio grupo de seguridad de esta regla
      each.value.self == true ? 
        aws_default_security_group.default_security_group[0].id
      : 
        # si no eran validas ninguna de las 2 opciones, entonces se ha debido algun otro metodo para indicar el destino
        null
  ) 
  prefix_list_id = each.value.prefix_list_id

  tags = {
    Name = each.value.description

    egress = false

    security_group_name = aws_default_security_group.default_security_group[0].tags.Name

    security_group_id = aws_default_security_group.default_security_group[0].id

    ip_protocol = each.value.ip_protocol

    from_port = each.value.from_port
    to_port = each.value.to_port

    origin_cidr_ipv4 = each.value.cidr_ipv4

    origin_referenced_security_group_id = each.value.referenced_security_group_id

    origin_prefix_list_id = each.value.prefix_list_id
  }
}