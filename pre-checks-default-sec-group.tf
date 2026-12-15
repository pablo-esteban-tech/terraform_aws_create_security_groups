##################################################
# DEFAULT SECURITY GROUP
##################################################

resource "null_resource" "pre_check_only_one_default_sec_group" {
  lifecycle {
    precondition {
      condition = length([
        for i in var.security_groups_config : 
        i 
        if i.is_default == true     
      ]) <= 1

      error_message = "ERROR: más de un grupo de seguridad tiene la propiedad is_default = true. Solamente uno como máximo puede ser el grupo de seguridad para la VPC."
    }
  }
}
