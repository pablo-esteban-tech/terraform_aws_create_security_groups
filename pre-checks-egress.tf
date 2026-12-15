##################################################
# SECURITY GROUPS - EGRESS
##################################################

resource "null_resource" "pre_check_egress_rules_correct_ip_protocol" {
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for i in var.security_groups_config : 
          [
            for j in i.egress : 
            false
            if ! contains(
              local.ip_protocol_allowed_values,
              j.ip_protocol
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en el objeto ip_protocol dentro de egress de alguno de los grupos de seguridad, se ha dado un valor incorrecto. Los valores permitidos son '-1','tcp','udp','icmp','icmpv6'."
    }
  }
}

resource "null_resource" "pre_check_egress_rules_ip_protocol_all_does_not_include_ports" {
  depends_on = [ 
    null_resource.pre_check_egress_rules_correct_ip_protocol
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for i in var.security_groups_config : 
          [
            for j in i.egress : 
            false
            # si ip_protocol vale -1
            if (
              j.ip_protocol == "-1"
            # las propiedades de ports deben valer null
            ) && (
              (j.ports.port != null) 
              || 
              (j.ports.from_port != null)
              || 
              (j.ports.to_port != null)
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en el objeto egress de alguno de los grupos de seguridad, se ha indicado que ip_protocol vale -1, permitiendo a todos los protocolos y puertos, y al mismo tiempo se ha dado valor al objeto ports. O bien no se debe dar valor a ports, o bien ip_protocol debe tener un valor más concreto."
    }
  }
}


resource "null_resource" "pre_check_egress_rules_port_indication" {
  depends_on = [ 
    null_resource.pre_check_egress_rules_ip_protocol_all_does_not_include_ports
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for i in var.security_groups_config :
          [
            for j in i.egress : 
            false
            # o bien port vale algo, o bien tanto to_port como from_port valen algo
            if (
              ! (
                ( j.ports.port == null )
                != (
                  ( j.ports.from_port == null )
                  &&  
                  ( j.ports.to_port == null )
                )
              # si to_port y from_port valen algo que valgan lo mismo
              ) || ! (
                ( j.ports.from_port == null )
                == 
                ( j.ports.to_port == null )
              )
            # si ip_protocol vale -1 no se realiza esta comprobación, porque ports debe valer null en ese caso
            ) && (
              j.ip_protocol != "-1"
            )
          ]
        ]),
        false
      )

      error_message = "ERROR: en el objeto ports, dentro de egress de alguno de los grupos de seguridad, no se ha dado el valor correcto. O bien port debe valer un número, o bien from_port y to_port deben valer un número. Si port vale algo, from_port y to_port no deben tener valor, y viceversa."
    }
  }
}

resource "null_resource" "pre_check_egress_rules_to_port_bigger_than_from_port" {
  depends_on = [ 
    null_resource.pre_check_egress_rules_port_indication
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for i in var.security_groups_config :
          [
            for j in i.egress : 
            false
            # si se ha dado valor a to_port y from_port
            if (
              ( j.ports.from_port != null )
              &&  
              ( j.ports.to_port != null )
            # se comprueba si to_port es mayor a from_port
            ) && ! (
              j.ports.from_port < j.ports.to_port
            )
          ]
        ]),
        false
      )

      error_message = "ERROR: en el objeto ports, dentro de egress de alguno de los grupos de seguridad, no se ha dado el valor correcto. to_port debe ser mayor a from_port. Si se les ha dado valores iguales, es mejor utilizar solamente la propiedad port, en lugar de estas dos."
    }
  }
}

resource "null_resource" "pre_check_egress_rules_only_one_origin_specified" {
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for i in var.security_groups_config : 
          [
            for j in i.egress : 
            false
            # si a alguna de estas propiedades se le ha dado valor, se suma 1
            # si el resultado es algo distinto de 1, es decir, o bien ninguna propiedad tiene valor, o bien más de una lo tiene, se falla
            if sum([
              j.destination.cidr_ipv4 != null ? 1 : 0 ,
              j.destination.prefix_list_id != null ? 1 : 0 ,
              j.destination.referenced_security_group_id != null ? 1 : 0 , 
              j.destination.self != null ? 1 : 0
            ]) != 1
          ]
        ]),
        false 
      )

      error_message = "ERROR: en el objeto destination dentro de egress de alguno de los grupos de seguridad, se ha dado valor a más de uno de los destinos, o a ninguno. Solamente una de las propiedades debe tener valor."
    }
  }
}

resource "null_resource" "pre_check_egress_rules_duplicate_description" {
  lifecycle {
    precondition {
      # el array con todas las descripciones de las reglas de salida, tiene que tener la misma longitud que dicho array, habiendo eliminado los duplicados con la funcion distinct()
      # si las longitudes son diferentes, entonces hay descripciones duplicadas
      condition = [
        for i in var.security_groups_config : 
        length(distinct([
          for j in i.egress : 
          j.description
        ]))
      ] == [
        for i in var.security_groups_config : 
        length([
          for j in i.egress : 
          j.description
        ])
      ]

      error_message = "ERROR: se han creado más de una reglas de salida de alguno de los grupos de seguridad con la misma descripción. Cada descripción para el mismo grupo de seguridad debe ser única."
    }
  }
}

resource "null_resource" "pre_check_egress_rules_self_not_equals_false" {
  lifecycle {
    precondition {
      # si ningun egress tiene self = false, se devuelve 0 y por tanto es correcto
      condition = length(
        flatten([
          for i in var.security_groups_config : 
          [
            for j in i.egress : 
            j 
            if j.destination.self == false
          ]
        ])
      ) == 0

      error_message = "ERROR: en el objeto destination dentro de egress de alguno de los grupos de seguridad, se ha dado valor false a la propiedad self. Este atributo, en caso de indicarse, solo debe valer true."
    }
  }
}