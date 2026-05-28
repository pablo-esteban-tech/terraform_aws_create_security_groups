##################################################
# SECURITY GROUP
##################################################

output "security_groups" {
  value = local.output_security_groups
}

##################################################
# INGRESS RULES
##################################################

output "ingress_rules" {
  value = local.output_ingress_rules
}

output "ingress_rules_per_security_group" {
  value = local.output_ingress_rules_per_security_group
}

##################################################
# EGRESS RULES
##################################################

output "egress_rules" {
  value = local.output_egress_rules
}

output "egress_rules_per_security_group" {
  value = local.output_egress_rules_per_security_group
}

##################################################
# DEFAULT SECURITY GROUP
##################################################

output "default_security_group" {
  value = local.output_default_security_group
}

##################################################
# INGRESS RULES
##################################################

output "default_security_group_ingress_rules" {
  value = local.output_default_security_group_ingress_rules
}

##################################################
# EGRESS RULES
##################################################

output "default_security_group_egress_rules" {
  value = local.output_default_security_group_egress_rules
}