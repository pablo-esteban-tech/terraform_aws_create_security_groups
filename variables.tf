##################################################
# VALORES GENERALES
##################################################

variable "validate_only" {
  type = bool 

  default = false 

  description = "Indica si este módulo se ejecuta solamente para comprobar si los valores de entrada son correctos. Si esta variable vale true, no se creará ningún recurso, aparte de los pre checks."
}

variable "vpc_config" {
  # esto representa (a muy grandes rasgos) un objeto devuelto por el recurso aws_vpc. Solo indicamos las propiedades del objeto que nos interesan, pero se puede pasar más propiedades
  type = object({
    id = string
    tags = object({
      Name = string
    })
  })

  description = "Configuración de la VPC en donde serán creados los grupos de seguridad. Se recomienda pasar un objeto devuelto por el recurso aws_vpc." 
}

##################################################
# SECURITY GROUPS
##################################################

variable "security_groups_config" {
  type = map(object({
    description = string

    # se indica si este grupo es el grupo por defecto para la VPC, solo puede haber un grupo por defecto en una declaracion de este modulo
    is_default = optional(bool, false)

    egress = list(object({
      ports = optional(
        object({
          port = optional(number, null)
          from_port = optional(number, null)
          to_port = optional(number, null)
        }),
        {}
      )

      ip_protocol = string

      destination = optional(
        object({
          prefix_list_id = optional(string, null)
          referenced_security_group_id = optional(string, null) 
          cidr_ipv4 = optional(string, null) 
          self = optional(bool, null)
        }),
        {}
      )

      description = string
    }))

    ingress = list(object({
      ports = optional(
        object({
          port = optional(number, null)
          from_port = optional(number, null)
          to_port = optional(number, null)
        }),
        {}
      )

      ip_protocol = string

      origin = optional(
        object({
          prefix_list_id = optional(string, null)
          referenced_security_group_id = optional(string, null) 
          cidr_ipv4 = optional(string, null) 
          self = optional(bool, null)
        }),
        {}
      )

      description = string
    }))

    tags = optional(map(string), {})
  }))

  default = {
    sec_group_default = {
      description = "Grupo de seguridad por defecto."
    
      egress = [{
        ip_protocol = "-1"

        destination = {
          cidr_ipv4 = "0.0.0.0/0"
        }  

        description = "allow_all_out"              
      }]

      ingress = [{
        ports = {
          port = 80
        }

        ip_protocol = "tcp"

        origin = {
          cidr_ipv4 = "0.0.0.0/0"
        }

        description = "allow_port_22_in"           
      }]
    }
  }

  description = "Configuración para los grupos de seguridad que se quieran crear, así como sus reglas de entrada y salida. Tener en cuenta que se debe pasar un map de objetos."
}



