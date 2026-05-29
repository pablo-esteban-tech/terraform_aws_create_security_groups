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

  for_each = local.security_groups_config_non_default

  vpc_id = each.value.vpc_id

  name = each.key 
  description = each.value.description

  tags = each.value.tags
}

##################################################
# EGRESS RULES
##################################################

resource "aws_vpc_security_group_egress_rule" "egress" {
  for_each = local.security_group_rules_egress_map

  description = each.value.description

  security_group_id = each.value.security_group_id

  ip_protocol = each.value.ip_protocol

  # valores generados en local.security_group_rules_egress_map, que valen null o lo que haga falta según la circunstancia
  from_port = each.value.from_port
  to_port = each.value.to_port

  # valores de destino, si valen null no se los tiene en cuenta, y tras los pre checks, tenemos la seguridad que solo uno de ellos tiene valor
  cidr_ipv4 = each.value.cidr_ipv4    
  
  referenced_security_group_id = each.value.referenced_security_group_id

  prefix_list_id = each.value.prefix_list_id

  tags = each.value.tags
}


##################################################
# INGRESS RULES
##################################################

resource "aws_vpc_security_group_ingress_rule" "ingress" {
  for_each = local.security_group_rules_ingress_map

  description = each.value.description

  security_group_id = each.value.security_group_id

  ip_protocol = each.value.ip_protocol

  # valores generados en local.security_group_rules_ingress_map, que valen null o lo que haga falta según la circunstancia
  from_port = each.value.from_port
  to_port = each.value.to_port

  # valores de destino, si valen null no se los tiene en cuenta, y tras los pre checks, tenemos la seguridad que solo uno de ellos tiene valor
  cidr_ipv4 = each.value.cidr_ipv4    
  
  referenced_security_group_id = each.value.referenced_security_group_id

  prefix_list_id = each.value.prefix_list_id

  tags = each.value.tags
}