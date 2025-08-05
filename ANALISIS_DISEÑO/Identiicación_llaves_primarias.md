## Identificacion de Llaves primarias, fóraneas y candidatas 

     Tabla Cliente:  
     
     Atributos: 
         -id ------> PRIMARY KEY 
         -nombre
         -apellido_paterno  
         -apellido_materno
         -correo

    -------------------------------------------------------
   
    Tabla Direcciones:

     Atributos:
         -id ------> PRIMARY KEY
         -calle
         -numero
         -estado
         -colonia
         -alcaldia_municipio
         -codigo_postal
         -id_cliente ------> FOREIGN KEY (cliente.id)

    -------------------------------------------------------
    

    Tabla Telefonos: 

     Atributos:
        -id ------> PRIMARY KEY
        -telefono
        -id_cliente ------> FOREIGN KEY (cliente.id)

    --------------------------------------------------------------

    Tabla Pedidos: 
     Atributos:
        -id ------> PRIMARY KEY 
        -fecha_pedido
        -estado
        -id_cliente ------> FOREIGN KEY (cliente.id)

    --------------------------------------------------------------

    Tabla Categorias: 
     Atributos:
        -id ------> PRIMARY KEY
        -nombre
        -descripcion

    -------------------------------------------------------

    Tabla Productos: 
     Atributos:
        -id ------> PRIMARY KEY
        -nombre
        -descripción
        -precio
        -stock
        -id_categoria ------> FOREIGN KEY (categorias.id)

    -------------------------------------------------------

    Tabla Resenas: 
     Atributos:
        -id -------> PRIMARY KEY
        -calificacion
        -comentario
        -fecha
        -id_producto ------> FOREIGN KEY (producto.id)
        -id_cliente ------> FOREIGN KEY (cliente.id)

    -------------------------------------------------------

    Tabla Detalle_Pedido:
     Atributos: 
        -id ------> PRIMARY KEY
        -cantidad
        -precio_unitario
        -id_producto ------> FOREIGN KEY (producto.id)
        -id_pedido ------> FOREIGN KEY (pedidos.id)


