##################################################
# SECURITY GROUPS
##################################################

resource "aws_security_group" "security_groups" {
  depends_on = [ 
    null_resource.pre_check_main
  ]

  lifecycle {
    create_before_destroy = true 
  }

  for_each = local.security_groups_config_map

  vpc_id = var.vpc_config.id

  name = each.key 
  description = each.value.description

  tags = {
    Name = each.key
    is_default = false
    vpc_id = var.vpc_config.id
  }
}

##################################################
# EGRESS RULES
##################################################

resource "aws_vpc_security_group_egress_rule" "security_group_rules_egress" {
  for_each = local.security_group_rules_egress_map

  description = each.value.description

  security_group_id = aws_security_group.security_groups[each.value.security_group_name].id

  ip_protocol = each.value.ip_protocol

  # valores generados en local.security_group_rules_egress_map, que valen null o lo que haga falta según la circunstancia
  from_port = each.value.from_port
  to_port = each.value.to_port

  # valores de destino, si valen null no se los tiene en cuenta, y tras los pre checks, tenemos la seguridad que solo uno de ellos tiene valor
  cidr_ipv4 = each.value.cidr_ipv4    
  # se calcula si el ID del grupo es el de otro grupo de seguridad, o de este mismo a traves de self = true
  referenced_security_group_id = (
    each.value.referenced_security_group_id != null ? 
      each.value.referenced_security_group_id
    : 
      # si referenced_security_group_id es null, comprobamos si self = true
      each.value.self == true ? 
        aws_security_group.security_groups[each.value.security_group_name].id
      : 
        # si no eran validas ninguna de las 2 opciones, entonces se ha debido algun otro metodo para indicar el destino
        null
  ) 
  prefix_list_id = each.value.prefix_list_id

  tags = {
    Name = each.value.description

    egress = true

    security_group_name = aws_security_group.security_groups[each.value.security_group_name].tags.Name

    security_group_id = aws_security_group.security_groups[each.value.security_group_name].id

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

resource "aws_vpc_security_group_ingress_rule" "security_group_rules_ingress" {
  for_each = local.security_group_rules_ingress_map

  description = each.value.description

  security_group_id = aws_security_group.security_groups[each.value.security_group_name].id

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
      # si referenced_security_group_id es null, comprobamos si self = true
      each.value.self == true ? 
        aws_security_group.security_groups[each.value.security_group_name].id
      : 
        # si no eran validas ninguna de las 2 opciones, entonces se ha debido algun otro metodo para indicar el destino
        null
  )  
  prefix_list_id = each.value.prefix_list_id

  tags = {
    Name = each.value.description

    egress = false

    security_group_name = aws_security_group.security_groups[each.value.security_group_name].tags.Name

    security_group_id = aws_security_group.security_groups[each.value.security_group_name].id

    ip_protocol = each.value.ip_protocol

    from_port = each.value.from_port
    to_port = each.value.to_port

    origin_cidr_ipv4 = each.value.cidr_ipv4

    origin_referenced_security_group_id = each.value.referenced_security_group_id

    origin_prefix_list_id = each.value.prefix_list_id
  }
}