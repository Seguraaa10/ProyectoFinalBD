-- 1.- STORE PRODECURE. Registrar un nuevo pedido, verificando el límite de 5 pedidos pendientes y stock suficiente.
DELIMITER $$ 

CREATE PROCEDURE RegistrarPedido(IN rp_id_pedido INT, IN rp_fecha DATE, IN rp_estado VARCHAR(20), IN rp_id_cliente INT, IN rp_id_producto INT, IN rp_cantidad INT, IN rp_precioU DECIMAL(10,2)) 
BEGIN 
    if( 
        (SELECT COUNT(*) FROM pedidos WHERE id_cliente = rp_id_cliente AND estado ='pendiente') 
    )>=5 THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cliente con 5 pedidos pendientes, no se puede agregar otro pedido';
    END IF;

    if(
        (SELECT stock FROM productos WHERE id = rp_id_producto) 
    ) <rp_cantidad THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No hay stock necesario para cumplir tu pedido';
    END IF;

    INSERT INTO pedidos(id, fecha_pedido, estado, id_cliente)VALUES (rp_id_pedido, rp_fecha, rp_estado, rp_id_cliente); 
 
    INSERT INTO detalle_pedido(cantidad, precio_unitario, id_producto, id_pedido) VALUES (rp_cantidad, rp_precioU, rp_id_producto, rp_id_pedido); 

END $$ 
DELIMITER ; 


-- 2.- STORE PROCEDURE. Registrar una reseña, verificando que el cliente haya comprado el producto.

DELIMITER $$

CREATE PROCEDURE RegistrarResena(IN rr_id INT,IN rr_calificacion INT,IN rr_comentario VARCHAR(300),IN rr_fecha DATE,IN rr_id_producto INT,IN rr_id_cliente INT)
BEGIN
    IF (
        (SELECT COUNT(*)  FROM pedidos p
         INNER JOIN detalle_pedido dp ON p.id = dp.id_pedido 
         WHERE p.id_cliente = rr_id_cliente AND dp.id_producto = rr_id_producto)
    ) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo compradores del producto pueden dejar una resena';
    END IF;

    INSERT INTO resenas(id, calificacion, comentario, fecha, id_producto, id_cliente)VALUES (rr_id, rr_calificacion, rr_comentario, rr_fecha, rr_id_producto, rr_id_cliente);
END $$

DELIMITER ;

-- 3.- STORE PROCEDURE. Actualizar el stock de un producto después de un pedido

DELIMITER $$

CREATE PROCEDURE ActualizarStock(IN as_id_pedido INT, IN as_cantidad INT) 
BEGIN 
    UPDATE productos 
    SET stock = stock - as_cantidad 
    WHERE id = as_id_pedido; 
END $$ 
DELIMITER ;

-- 4.- STORE PROCEDURE. Cambiar el estado de un Producto.

DELIMITER $$

CREATE PROCEDURE ActualizarEstado(IN ae_id_pedido INT, IN ae_estado VARCHAR(50)) 
BEGIN
    UPDATE pedidos
    SET estado = ae_estado
    WHERE id = ae_id_pedido;
END $$

DELIMITER ;

-- 5.- STORE PROCEDURE.Eliminar reseñas de un producto específico, actualizando el promedio de calificaciones.

DELIMITER $$

CREATE PROCEDURE EliminarResena(IN er_id_resena INT,er_id_producto INT) 
BEGIN
   DELETE FROM resenas WHERE id = er_id_resena; 

        SELECT p.id AS id_producto, p.nombre AS nombre_producto, AVG(r.calificacion) AS nuevo_promedio 
        FROM productos p 
        LEFT JOIN resenas r ON p.id = r.id_producto 
        WHERE p.id = er_id_producto 
        GROUP BY p.id, p.nombre;
END $$

DELIMITER ;

-- 6.- Agregar un nuevo producto, verificando que no exista un duplicado (mismo nombre y categoría).

DELIMITER $$ 

CREATE PROCEDURE RegistrarProducto(IN rp_nombre VARCHAR(100),IN rp_descripcion VARCHAR(250),IN rp_precio DECIMAL (10,2),IN rp_stock INT,IN rp_id_categoria INT)
BEGIN
    IF(
        (SELECT COUNT(*) FROM productos WHERE nombre = rp_nombre AND id_categoria = rp_id_categoria) 
    )>=1 THEN                                                                                        
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Ya existe el producto';   
END IF;

INSERT INTO productos(nombre,descripcion,precio,stock,id_categoria)VALUES(rp_nombre, rp_descripcion,rp_precio,rp_stock,rp_id_categoria);

END $$

DELIMITER ;

-- 7.- Actualizar la información de un cliente (por ejemplo, dirección o teléfono).

DELIMITER $$

CREATE PROCEDURE ActualizarCliente(IN ac_id_cliente INT,IN ac_calle VARCHAR(150),IN ac_numero INT,IN ac_estado VARCHAR(50), IN ac_colonia VARCHAR(50),IN ac_alcaldia VARCHAR(70),IN ac_codigo_postal VARCHAR(10))
BEGIN
    IF (
        (SELECT COUNT(*) FROM cliente WHERE id = ac_id_cliente)=0 
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El cliente no existe';
    END IF;

    UPDATE direcciones SET calle = ac_calle,numero = ac_numero,estado= ac_estado,colonia= ac_colonia,alcaldia_municipio= ac_alcaldia,codigo_postal= ac_codigo_postal -- Actualiza la direccion del cliente mientras el id_cliente que se le da al llamar el procedure sea el mismo al id de un cliente ya registrado 
    WHERE id_cliente = ac_id_cliente; 

END $$

DELIMITER ;

-- 8.- Generar un reporte de productos con stock bajo (menos de 5 unidades).

DELIMITER $$

Create PROCEDURE PocoStock()
BEGIN
    IF(
        (SELECT COUNT(*) FROM productos WHERE stock<5) 
    )=0 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No hay productos con menos de 5 en el stock';
    END IF; 

    SELECT * FROM productos WHERE stock <5;

END $$

DELIMITER ; 










