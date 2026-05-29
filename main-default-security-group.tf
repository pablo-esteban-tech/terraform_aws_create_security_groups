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

  vpc_id = local.default_security_group_config[count.index].vpc_id
  
  tags = local.default_security_group_config[count.index].tags

  # como de este tipo de grupo solo vamos a crear uno como maximo, usamos count
  count = (
    length(local.default_security_group_config) > 0 ? 
      1 
    : 
      0
    )
}