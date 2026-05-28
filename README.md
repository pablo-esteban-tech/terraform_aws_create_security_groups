# AWS Create Security Groups - Terraform Module

## Contents

* [Introduccion](#introduccion)
* [Variables de Entrada](#variables-de-entrada)
* [Valores de Salida](#valores-de-salida)
* [Limitaciones](#limitaciones)
* [Ejemplos de Uso](#ejemplos-de-uso)
* [Modulos Secundarios](#modulos-secundarios)
* [Backlog](#backlog)

## Introduccion

Este módulo de Terraform se utiliza para la creación de grupos de seguridad en una VPC concreta.

Se crean los siguientes recursos:

* **Grupos de Seguridad**
* **Reglas de Ingress** (opcionalmente)
* **Reglas de Egress** (opcionalmente)
* **Grupo de Seguridad por Defecto** para la VPC en uso (opcionalmente)
* **Reglas de Ingress** para el grupo de seguridad por defecto (opcionalmente)
* **Reglas de Egress** para el grupo de seguridad por defecto (opcionalmente)

## Variables de Entrada

* [Variables Generales](#variables-generales)
* [Variables para Grupos de Seguridad](#variables-para-grupos-de-seguridad)

### Variables Generales

Las variables generales son las siguientes:

* **vpc_config**: (requerida) un objeto que represente la VPC en que se crearán los grupos de seguridad que se definan. Se recomienda pasar el objeto devuelto por el recurso **aws_vpc**, pero solamente con el id del mismo es suficiente.

### Variables para Grupos de Seguridad

La variable para la definición de los grupos de seguridad es **security_groups_config**, que se trata de una lista de objetos. Cada objeto tiene las siguientes propiedades:

* **name**: el nombre del grupo, se utilizará para referenciarlo en los valores de salida.
* **description**: descripción para el grupo.
* **is_default**: si esta propiedad vale true, se indica que este grupo será el grupo por defecto para la VPC que se trate. Solamente un grupo como máximo puede tener este atributo con valor true, aunque no es requierido que se indique, puede valer false ó null en todos. 
* **egress**: una lista de objetos donde se definen las reglas de salida para el grupo. Tiene los siguientes parámetros:
  * **description**: descripción sobre la función de la regla. No es meramente decorativo, se utiliza para referenciar a las reglas individualmente en los objetos de salida del módulo, y por tanto su valor no debe repetirse entre las reglas de un mismo grupo. 
  * **ports**: un objeto donde se indican los puertos permitidos. Hay dos maneras de expresarlo, según cómo se utilicen sus propiedades:
    * **port**: se utiliza para indicar un solo puerto. En este caso, tanto las propiedades from_port como to_port del recurso aws_security_group_egress_rule valdrán lo mismo. Si se da valor a esta propiedad, **from_port** y **to_port** no deben indicarse. 
    * **from_port**: se utiliza para indicar el valor inicial de un rango de puertos. Se mapea directamente a la propiedad from_port del recurso aws_security_group_egress_rule. Si se da valor a esta propiedad, **port** no debe indicarse, y el valor de ésta será menor que **to_port**.
    * **to_port**: se utiliza para indicar el valor final de un rango de puertos. Se mapea directamente a la propiedad to_port del recurso aws_security_group_egress_rule. Si se da valor a esta propiedad, **port** no debe indicarse, y el valor de ésta será mayor que **from_port**.
  * **ip_protocol**: se utiliza para indicar el protocolo IP que quiere permitirse. Puede tomar los siguientes valores: 'tcp','udp','icmp','icmpv6', '-1' . Si vale '-1', se referencia a todos los protocolos y puertos, y por tanto la propiedad **ports** no debe indicarse.
  * **destination**: objeto donde se indica el destino al que se permite el envío de tráfico. Tiene cuatro posibles propiedades, pero no puede indicarse más de una a la vez:
    * **prefix_list_id**: ID de un prefix list.
    * **cidr_ipv4**: bloque IPv4 CIDR de posibles destinos.
    * **referenced_security_group_id**: ID de un grupo de seguridad. Si otra instancia o recurso está añadido al grupo aquí mencionado, podrá recibir tráfico.
    * **self**: es un shortcut de **referenced_security_group_id**, que se utiliza cuando se quiere indicar que el ID del grupo de seguridad a indicar es el del propio grupo que se está creando. Esta propiedad, en caso de tener valor, no puede valer false, solamente null ó true. Esta propiedad puede resultar útil para permitir que distintos recursos, todos ellos añadidos a un miemo grupo de seguridad, puedan hablar entre sí sin necesidad de reglas demasiado complejas.
* **ingress**: una lista de objetos donde se definen las reglas de entrada para el grupo. Tiene los siguientes parámetros:
  * **description**: descripción sobre la función de la regla. No es meramente decorativo, se utiliza para referenciar a las reglas individualmente en los objetos de salida del módulo, y por tanto su valor no debe repetirse entre las reglas de un mismo grupo.
  * **ports**: un objeto donde se indican los puertos permitidos. Hay dos maneras de expresarlo, según cómo se utilicen sus propiedades:
    * **port**: se utiliza para indicar un solo puerto. En este caso, tanto las propiedades from_port como to_port del recurso aws_security_group_ingress_rule valdrán lo mismo. Si se da valor a esta propiedad, **from_port** y **to_port** no deben indicarse. 
    * **from_port**: se utiliza para indicar el valor inicial de un rango de puertos. Se mapea directamente a la propiedad from_port del recurso aws_security_group_ingress_rule. Si se da valor a esta propiedad, **port** no debe indicarse, y el valor de ésta será menor que **to_port**.
    * **to_port**: se utiliza para indicar el valor final de un rango de puertos. Se mapea directamente a la propiedad to_port del recurso aws_security_group_ingress_rule. Si se da valor a esta propiedad, **port** no debe indicarse, y el valor de ésta será mayor que **from_port**.
  * **ip_protocol**: se utiliza para indicar el protocolo IP que quiere permitirse. Puede tomar los siguientes valores: 'tcp','udp','icmp','icmpv6', '-1' . Si vale '-1', se referencia a todos los protocolos y puertos, y por tanto la propiedad **ports** no debe indicarse.
  * **origin**: objeto donde se indica el origen al que se permite el envío de tráfico. Tiene cuatro posibles propiedades, pero no puede indicarse más de una a la vez:
    * **prefix_list_id**: ID de un prefix list.
    * **referenced_security_group_id**: ID de un grupo de seguridad. Si otra instancia o recurso está añadido al grupo aquí mencionado, podrá enviar tráfico a las instancias al grupo que se está definiendo.
    * **cidr_ipv4**: bloque IPv4 CIDR de posibles orígenes.
    * **self**: es un shortcut de **referenced_security_group_id**, que se utiliza cuando se quiere indicar que el ID del grupo de seguridad a indicar es el del propio grupo que se está creando. Esta propiedad, en caso de tener valor, no puede valer false, solamente null ó true. Esta propiedad puede resultar útil para permitir que distintos recursos, todos ellos añadidos a un miemo grupo de seguridad, puedan hablar entre sí sin necesidad de reglas demasiado complejas.


## Valores de Salida

Los valores de salida del módulo son los siguientes:

* [security_groups](#security_groups)
* [ingress_rules](#ingress_rules)
* [ingress_rules_per_security_group](#ingress_rules_per_security_group)
* [egress_rules](#egress_rules)
* [egress_rules_per_security_group](#egress_rules_per_security_group)
* [default_security_group](#default_security_group)
* [default_security_group_ingress_rules](#default_security_group_ingress_rules)
* [default_security_group_egress_rules](#default_security_group_egress_rules)

### security_groups 

Se trata de un map donde cada grupo está referenciado por su nombre, y se incluyen los objetos devueltos por el recurso **security_groups**.

```hcl
security_groups                  = {
  sec_group_bastion_ssh = {
    arn                    = (known after apply)
    description            = "sec_group_bastion_ssh"
    name                   = "sec_group_bastion_ssh"
    tags                   = {
      Name = "sec_group_bastion_ssh"
    }
    ...
  }
  sec_group_server_web  = {
    arn                    = (known after apply)
    description            = "sec_group_server_web"
    name                   = "sec_group_server_web"
    tags                   = {
      Name = "sec_group_server_web"
    }
    ...
  }
}
```

### ingress_rules 

Devuelve un map con todas las reglas de entrada creadas (salvo las del grupo de seguridad por defecto, si se ha creado) representadas por los objetos que deuelve el recurso **aws_vpc_security_group_ingress_rule**. Las claves son una combinación del nombre del grupo al que pertenecen, y la descripción de la regla, como puede verse a continuación:

```hcl
ingress_rules                    = {
  sec_group_bastion_ssh_allow_tcp_port_22_from_any_in = {
    cidr_ipv4                    = "0.0.0.0/0"
    description                  = "allow_tcp_port_22_from_any_in"
    from_port                    = 22
    ip_protocol                  = "tcp"
    tags                         = {
      Name = "allow_tcp_port_22_from_any_in"
      origin_cidr_ipv4 = "0.0.0.0/0"
      origin_prefix_list_id               = null
      origin_referenced_security_group_id = null
      egress                                   = "false"
      from_port                                = "22"
      ip_protocol                              = "tcp"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_bastion_ssh"
      to_port                                  = "22"
    }
    ...
  }
  sec_group_server_web_allow_tcp_port_443_from_any_in = {
    cidr_ipv4                    = "0.0.0.0/0"
    description                  = "allow_tcp_port_443_from_any_in"
    from_port                    = 443
    ip_protocol                  = "tcp"
    tags                         = {
      Name = "allow_tcp_port_443_from_any_in"
      origin_cidr_ipv4 = "0.0.0.0/0"
      origin_prefix_list_id               = null
      origin_referenced_security_group_id = null
      egress                                   = "false"
      from_port                                = "443"
      ip_protocol                              = "tcp"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_server_web"
      to_port                                  = "443"
    }
    ...
  }
  sec_group_server_web_allow_tcp_port_80_from_any_in  = {
    cidr_ipv4                    = "0.0.0.0/0"
    description                  = "allow_tcp_port_80_from_any_in"
    from_port                    = 80
    ip_protocol                  = "tcp"
    tags                         = {
      Name = "allow_tcp_port_80_from_any_in"
      origin_cidr_ipv4 = "0.0.0.0/0"
      origin_prefix_list_id               = null
      origin_referenced_security_group_id = null
      egress                                   = "false"
      from_port                                = "80"
      ip_protocol                              = "tcp"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_server_web"
      to_port                                  = "80"
    }
    ...
  }
}
```

### ingress_rules_per_security_group

Se trata de un map, al igual que [ingress_rules](#ingress_rules), que representa las reglas de entrada creadas. Sin embargo en este caso, en lugar de devolverse las reglas en un map, referenciadas cada una por un nombre que concatena el nombre del grupo de seguridad y la descripción de las mismas, se devuelve un map donde las claves son los nombres de cada grupo de seguridad creado, que a su vez cada uno referencia a un map, donde aparecen las reglas creadas para dicho grupo, y las claves son las descripciones de cada regla.

```hcl
ingress_rules_per_security_group = {
  sec_group_bastion_ssh = {
    allow_tcp_port_22_from_any_in = {
      cidr_ipv4                    = "0.0.0.0/0"
      description                  = "allow_tcp_port_22_from_any_in"
      from_port                    = 22
      ip_protocol                  = "tcp"
      tags                         = {
        Name = "allow_tcp_port_22_from_any_in"
        origin_cidr_ipv4                    = "0.0.0.0/0"
        origin_prefix_list_id               = null
        origin_referenced_security_group_id = null
        egress                                   = "false"
        from_port                                = "22"
        ip_protocol                              = "tcp"
        security_group_id                        = (known after apply)
        security_group_name                      = "sec_group_bastion_ssh"
        to_port                                  = "22"
      }
      ...
    }
  }
  sec_group_server_web  = {
    allow_tcp_port_443_from_any_in = {
      cidr_ipv4                    = "0.0.0.0/0"
      description                  = "allow_tcp_port_443_from_any_in"
      from_port                    = 443
      ip_protocol                  = "tcp"
      tags                         = {
        Name = "allow_tcp_port_443_from_any_in"
        origin_cidr_ipv4                    = "0.0.0.0/0"
        origin_prefix_list_id               = null
        origin_referenced_security_group_id = null
        egress                                   = "false"
        from_port                                = "443"
        ip_protocol                              = "tcp"
        security_group_id                        = (known after apply)
        security_group_name                      = "sec_group_server_web"
        to_port                                  = "443"
      }
      ...
    }
    allow_tcp_port_80_from_any_in = {
      cidr_ipv4                    = "0.0.0.0/0"
      description                  = "allow_tcp_port_80_from_any_in"
      from_port                    = 80
      ip_protocol                  = "tcp"
      tags                         = {
        Name = "allow_tcp_port_80_from_any_in"
        origin_cidr_ipv4                    = "0.0.0.0/0"
        origin_prefix_list_id               = null
        origin_referenced_security_group_id = null
        egress                                   = "false"
        from_port                                = "80"
        ip_protocol                              = "tcp"
        security_group_id                        = (known after apply)
        security_group_name                      = "sec_group_server_web"
        to_port                                  = "80"
      }
      ...
    }
  }
}
```

### egress_rules

Devuelve un map con todas las reglas de salida creadas, representadas por los objetos que deuelve el recurso **aws_vpc_security_group_egress_rule**. Las claves son una combinación del nombre del grupo al que pertenecen, y la descripción de la regla, como puede verse a continuación:

```hcl
egress_rules                    = {
  sec_group_bastion_ssh_allow_any_to_local_out = {
    cidr_ipv4                    = "10.0.0.0/16"
    description                  = "allow_any_to_local_out"
    from_port                    = null
    ip_protocol                  = "-1"
    tags                         = {
      Name = "allow_any_to_local_out"
      destination_cidr_ipv4 = "10.0.0.0/16"
      destination_prefix_list_id               = null
      destination_referenced_security_group_id = null
      egress                                   = "true"
      from_port                                = null
      ip_protocol                              = "-1"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_bastion_ssh"
      to_port                                  = "null"
    }
    ...
  }
  sec_group_bastion_ssh_allow_port_22_to_any_out = {
    cidr_ipv4                    = "0.0.0.0/0"
    description                  = "allow_port_22_to_any_out"
    from_port                    = 22
    ip_protocol                  = "tcp"
    tags                         = {
      Name = "allow_port_22_to_any_out"
      destination_cidr_ipv4 = "0.0.0.0/0"
      destination_prefix_list_id               = null
      destination_referenced_security_group_id = null
      egress                                   = "true"
      from_port                                = "22"
      ip_protocol                              = "tcp"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_bastion_ssh"
      to_port                                  = "22"
    }
    ...
  }
  sec_group_server_web_allow_any_out  = {
    cidr_ipv4                    = "0.0.0.0/0"
    description                  = "allow_any_out"
    from_port                    = null
    ip_protocol                  = "-1"
    tags                         = {
      Name = "allow_any_out"
      destination_cidr_ipv4 = "0.0.0.0/0"
      destination_prefix_list_id               = null
      destination_referenced_security_group_id = null
      egress                                   = "true"
      from_port                                = null
      ip_protocol                              = "-1"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_server_web"
      to_port                                  = null
    }
    ...
  }
}
```

### egress_rules_per_security_group

Se trata de un map, al igual que [egress_rules](#egress_rules), que representa las reglas de salida creadas. Sin embargo en este caso, en lugar de devolverse las reglas en un map, referenciadas cada una por un nombre que concatena el nombre del grupo de seguridad y la descripción de las mismas, se devuelve un map donde las claves son los nombres de cada grupo de seguridad creado, que a su vez cada uno referencia a un map, donde aparecen las reglas creadas para dicho grupo, y las claves son las descripciones de cada regla.

```hcl
egress_rules_per_security_group = {
  sec_group_bastion_ssh = {
    allow_any_to_local_out = {
      cidr_ipv4                    = "10.0.0.0/16"
      description                  = "allow_any_to_local_out"
      from_port                    = null
      ip_protocol                  = "-1"
      tags                         = {
        Name = "allow_tcp_port_22_from_any_in"
        destination_cidr_ipv4                    = "10.0.0.0/16"
        destination_prefix_list_id               = null
        destination_referenced_security_group_id = null
        egress                                   = "true"
        from_port                                = null
        ip_protocol                              = "-1"
        security_group_id                        = (known after apply)
        security_group_name                      = "sec_group_bastion_ssh"
        to_port                                  = null
      }
      ...
    }
    allow_port_22_to_any_out = {
      cidr_ipv4                    = "0.0.0.0/0"
      description                  = "allow_port_22_to_any_out"
      from_port                    = 22
      ip_protocol                  = "tcp"
      tags                         = {
        Name = "allow_tcp_port_22_from_any_in"
        destination_cidr_ipv4                    = "0.0.0.0/0"
        destination_prefix_list_id               = null
        destination_referenced_security_group_id = null
        egress                                   = "true"
        from_port                                = "22"
        ip_protocol                              = "tcp"
        security_group_id                        = (known after apply)
        security_group_name                      = "sec_group_bastion_ssh"
        to_port                                  = "22"
      }
      ...
    }
  }
  sec_group_server_web  = {
    allow_any_out = {
      cidr_ipv4                    = "0.0.0.0/0"
      description                  = "allow_any_out"
      from_port                    = null
      ip_protocol                  = "-1"
      tags                         = {
        Name = "allow_any_out"
        destination_cidr_ipv4                    = "0.0.0.0/0"
        destination_prefix_list_id               = null
        destination_referenced_security_group_id = null
        egress                                   = "true"
        from_port                                = null
        ip_protocol                              = "-1"
        security_group_id                        = (known after apply)
        security_group_name                      = "sec_group_server_web"
        to_port                                  = null
      }
      ...
    }
  }
}
```

### default_security_group

Se trata de un array, con una sola posición que contiene un map con el objeto devuelto por el recurso **aws_default_security_group** en caso de que se haya creado un grupo de seguridad por defecto, o vacío si no se ha creado.

```hcl
default_security_group                  = [
  default_security_group = {
    arn                    = (known after apply)
    description            = "default_security_group"
    name                   = "default_security_group"
    tags                   = {
      Name = "default_security_group"
    }
    ...
  }
]
```

### default_security_group_ingress_rules

Devuelve un map con todas las reglas de entrada creadas para el grupo de seguridad por defecto, representadas por los objetos que deuelve el recurso **aws_vpc_security_group_ingress_rule**. A diferencia de [ingress_rules](#ingress_rules), en este caso las claves son solamente la descripción de la regla, porque al ser reglas solo para un grupo de seguridad concreto, no hay riesgo de duplicidad en ese aspecto:

```hcl
ingress_rules                    = {
  allow_tcp_port_22_from_any_in = {
    cidr_ipv4                    = "0.0.0.0/0"
    description                  = "allow_tcp_port_22_from_any_in"
    from_port                    = 22
    ip_protocol                  = "tcp"
    tags                         = {
      Name = "allow_tcp_port_22_from_any_in"
      origin_cidr_ipv4 = "0.0.0.0/0"
      origin_prefix_list_id               = null
      origin_referenced_security_group_id = null
      egress                                   = "false"
      from_port                                = "22"
      ip_protocol                              = "tcp"
      security_group_id                        = (known after apply)
      security_group_name                      = "default_security_group"
      to_port                                  = "22"
    }
    ...
  }
}
```

### default_security_group_egress_rules

Devuelve un map con todas las reglas de salida creadas para el grupo de seguridad por defecto, representadas por los objetos que deuelve el recurso **aws_vpc_security_group_ingress_rule**. A diferencia de [egress_rules](#egress_rules), en este caso las claves son solamente la descripción de la regla, porque al ser reglas solo para un grupo de seguridad concreto, no hay riesgo de duplicidad en ese aspecto:

```hcl
egress_rules                    = {
  allow_any_to_local_out = {
    cidr_ipv4                    = "10.0.0.0/16"
    description                  = "allow_any_to_local_out"
    from_port                    = null
    ip_protocol                  = "-1"
    tags                         = {
      Name = "allow_any_to_local_out"
      destination_cidr_ipv4 = "10.0.0.0/16"
      destination_prefix_list_id               = null
      destination_referenced_security_group_id = null
      egress                                   = "true"
      from_port                                = null
      ip_protocol                              = "-1"
      security_group_id                        = (known after apply)
      security_group_name                      = "sec_group_bastion_ssh"
      to_port                                  = "null"
    }
    ...
  }
}
```



## Limitaciones

Antes de utilizar este módulo es necesario tener en cuenta las siguientes limitaciones:

* [Reglas que se Pisan](#reglas-que-se-pisan)
* [Grupo de Seguridad por Defecto - Outputs](#sec-group-por-defecto-output)
* [Más de un Grupo de Seguridad por Defecto](#mas-de-un-sec-group-por-defecto)

### Reglas que se Pisan

Este módulo no tiene en cuenta, ni realiza comprobaciones previas, sobre el diseño de las reglas de entrada y salida. Confiamos en el saber hacer de los usuarios para diseñar sus reglas de manera que, en la medida de lo posible, no se pisen ni entran unas en terreno cubierto por otras.

De todas maneras, la API de AWS es bastante permisiva en este aspecto y suele permitir la creación de reglas en grupos de seguridad, aunque existan previamente otras que cubran parte del mismo terreno.

### Grupo de Seguridad por Defecto - Outputs

Este módulo tiene entre sus outputs a **default_security_group**, que es un array con una sola posición en caso de que se cree un grupo de seguridad por defecto, o con ninguna si no se crea.

Nos hubiera gustado que la salida fuese el objeto devuelto por **aws_default_security_group** en caso de haberse creado, o un map vacío {} en caso de no haberlo creado. Sin embargo, por el funcionamiento de Terraform, que está basado en valores estáticos, el map vacío no se acepta, porque tanto en caso de ser creado o no, se debería entregar un objeto con las mismas propiedades.

Se intentó mitigar esto creando el recurso **aws_default_security_group** con for_each en lugar de con count y referenciándolo con un nombre estático, pero al final llegábamos al mismo resultado.

Por tanto, finalmente se ha decidido que el valor devuelto es un list, que incluirá al recurso creado en caso de haberlo hecho, o estará vaciío en el caso contrario.

### Más de un Grupo de Seguridad por Defecto

Si bien este módulo comprueba que en las definiciones de grupos de seguridad no haya más de uno con la propiedad **is_default = true**, no podemos garantizar que la VPC no cuente ya con un grupo de seguridad por defecto, y no es posible comprobar si, aparte de los creados por este módulo, ya existe previamente algún grupo de seguridad por defecto en la VPC, porque los data sources no permiten filtrar por esa característica, ni ninguna que podamos emplear de manera genérica.

Por tanto depende del usuario que tenga control y no cree un grupo de seguridad por defecto para una VPC que ya cuenta con uno, ya que los resultados pueden no ser los esperados.

## Ejemplos de Uso

En el siguiente ejemplo se muestra el uso de gran parte de las funcionalidades que proporciona este módulo. 

```hcl
module "security_groups" {
    source = ...

    vpc_config = aws_vpc.vpc

    # se crean dos grupos
    security_groups_config = [
        {
            name = "sec_group_server_web"
            description = "sec_group_server_web"

            ingress = [
                {
                    description = "allow_tcp_port_80_from_any_in"
                    ip_protocol = "tcp"
                    ports = {
                        # solo se indica la propiedad port, ni from_port, ni to_port, porque no se trata de un rango
                        port = 80
                    }
                    origin = {
                        cidr_ipv4 = "0.0.0.0/0"
                    }
                },
                {
                    description = "allow_tcp_port_443_from_any_in"
                    ip_protocol = "tcp"
                    ports = {
                        port = 443
                    }
                    origin = {
                        cidr_ipv4 = "0.0.0.0/0"
                    }
                }
            ]

            egress = [
                {
                    description = "allow_any_out"
                    # al valer ip_protocol -1, no se da valor aob objeto ports, porque ya se asumen todos los protocolos, y todos los puertos
                    ip_protocol = "-1"
                    destination = {
                        cidr_ipv4 = "0.0.0.0/0"
                    }
                }
            ]
        },
        {
            name = "sec_group_bastion_ssh"
            description = "sec_group_bastion_ssh"

            ingress = [
                {
                    description = "allow_tcp_port_22_to_24_from_any_in"
                    ip_protocol = "tcp"
                    ports = {
                        # al indicar un rango, usamos from_port y to_port
                        from_port = 22
                        to_port = 24
                    }
                    origin = {
                        cidr_ipv4 = "0.0.0.0/0"
                    }
                }
            ]

            egress = [
                {
                    description = "allow_any_to_local_out"
                    ip_protocol = "-1"
                    destination = {
                        cidr_ipv4 = "10.0.0.0/16"
                    }
                },
                {
                    description = "allow_port_22_to_self_out"
                    ip_protocol = "tcp"
                    ports = {
                        port = 22
                    }
                    destination = {
                        # como se indica la propiedad self, el resultado es que referenced_security_group_id tendrá el ID de este mismo grupo de seguridad
                        self = true
                    }
                }
            ]
        },
        {
            name = "sec_group_default"
            is_default = true

            ingress = [
                {}
            ]

            egress = [
                {
                    description = "allow_any_to_local_out"
                    ip_protocol = "-1"
                    destination = {
                        cidr_ipv4 = "10.0.0.0/16"
                    }
                }
            ]
        }
    ]
}
```

## Backlog

* Dar soporte a IPv6 en las reglas de entrada y de salida