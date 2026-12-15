##################################################
# SECURITY GROUPS - TIME
##################################################
 
# al usar for_each, este recurso actualiza la fecha de creación por cada clave SSH al ser definida o destruida en los valores de entrada
resource "time_static" "security_group_creation" {
  for_each = local.security_groups_config
}

# al usar for_each, este recurso actualiza la fecha de modificacion por cada clave SSH al cambiar alguno de sus atributos definidos en triggers
resource "time_static" "security_group_modification" {
  for_each = local.security_groups_config

  triggers = local.security_groups_for_time_trigger_map[each.key]
}