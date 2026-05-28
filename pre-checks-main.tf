# recurso que agrupa todos los pre checks (solo aparecen unos cuantos porque los demas caen por la dependencia de unos a otros), para que las dependencias de los recursos reales no sean muy extensas
resource "null_resource" "pre_check_main" {
  depends_on = [
    null_resource.pre_check_ingress_rules_to_port_bigger_than_from_port,
    null_resource.pre_check_ingress_rules_only_one_origin_specified,
    null_resource.pre_check_ingress_rules_duplicate_description,
    null_resource.pre_check_ingress_rules_self_not_equals_false,
    null_resource.pre_check_egress_rules_to_port_bigger_than_from_port,
    null_resource.pre_check_egress_rules_only_one_origin_specified,
    null_resource.pre_check_egress_rules_duplicate_description,
    null_resource.pre_check_egress_rules_self_not_equals_false
  ]
}