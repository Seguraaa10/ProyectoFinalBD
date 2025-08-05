-- COMENTARIOS EXPLICATIVOS DE LAS CONSULTAS:

-- CONSULTA 1.- Listar productos por catgegoria, ordenados por precio ascendete
SELECT c.id AS id_categoria,c.nombre AS categoria, p.id AS producto_id, p.nombre,p.stock, p.precio -- SELECT funciona para seleccioanr que columnas de alguna tabla ocupas, mientras que los AS sirven para dar alias a las filas a las cuales quieres acceder a la informacion 
FROM categorias c INNER JOIN productos p ON p.id_categoria = c.id -- FROM indica la union de tablas, en este caso la del lado izquierdo,  e INNNER JOIN servira para juntar otra tabla pero solo juntara los valores que coincidan en ambas tablas. En este caso se juntaran si el id_categoria que se encuentra en productos es igual a un id de tabla categorias
WHERE p.stock > 0 AND c.nombre = 'farmacia' ORDER BY p.precio ASC; -- WHERE  sirve para filtrar filas, en este caso filtra en donde el stock que tenga un prodcuto sea mayor a 0 AND es otra restriccion para la consulta, en donde la categoria es igual a farmacia, ahi puede ser la categoria deseada, ORDER BY sirve para ordenar valga la redundancia, en donde el precio que tine u  producto sea la clave, por qe seran ordenador de manera ascendente.

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- CONSULTA 2.- Listar a los clientes con pedidos pendientes y el total de compras
SELECT c.id AS id_cliente,c.nombre AS nombre_cliente, c.apellido_paterno AS apellido_paterno,  
COUNT(DISTINCT p.id) AS total_pedidos_pendientes, -- COUNT sirve para contar el numero de pedidos de un cliente, DISTINCT sirve para eliminar los pedidos duplicados, esto por que si un pedido tiene varios productos pendientes los contaria, por cada producto agregado en el pedido
SUM(dp.cantidad * dp.precio_unitario) AS total_compras -- SUM es para sumar el stock que tiene el producto seleccionado por el precio unitario o precio del producto. La multiplicacion dice cuanto sera el precio de un producto por la cantida de veces seleccionado y sum es para sumar todos los resultados de las multiplicaciones. Dando el total de un pedido

FROM cliente c -- Se selecciona la tabla cliente para la union con otra tabla
LEFT JOIN  pedidos p ON p.id_cliente = c.id AND p.estado = 'pendiente' -- LEFT JOIN sirve para la union de la segunda tabla con cliente pero en este caso se mantienen todos los valores de la tabla izquierda, en este contexto, como se uso left join se mantienen todos los valores de tabla cliente y se unen con la tabla pedidos si el id_cliente de la tabla de pedidos es igual al id cliente y el esatdo del pedido es pendiente.
LEFT JOIN detalle_pedido dp ON p.id = dp.id_pedido -- En este segundo left join se toma los resultados de la union de arriba y se unen con la tabla detalle_pedidos, no completa sino solo los que tengan el id_pedido igual al id_pedido de detalle_pedido. 
GROUP BY  c.id, c.nombre, c.apellido_paterno, c.apellido_materno -- GROUP BY es para que no se repitan los resultados, agrupa id del cliente, nombre y apellido. 
HAVING total_pedidos_pendientes > 0 ORDER BY total_compras DESC; -- HAVING es un filtro de busqueda, aqui solo mostrara los clientes que tienen pedidos pendientes y se ordenan de forma descendete 

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- CONSULTA 3.- Reporte de los 5 productos con mejor calificacion
SELECT p.id AS id_producto, p.nombre AS nombre_producto, AVG(r.calificacion) AS promedio_calificacion -- AVG sirve para sacar el promedio de la calificacion que tienen los productos,
FROM productos p --Union de la tabla productos
INNER JOIN resenas r ON p.id = r.id_producto -- con la tabla resenas, cuando el id de un prudocto, sea igual al id_producto que tenga la tabla resena
GROUP BY p.id, p.nombre ORDER BY promedio_calificacion DESC LIMIT 5; -- GROUP BY agrupa filas que tienen los mismos valores en columnas especificadas, en este caso id y nombre de producto, se ordenan en forma descendente en base al promedio de calificaion sacado por AVG(r.calificacion) Y LIMIT 5 es para que solo de los primero 5 resultados.




-- COMENTARIOS EXPLICATIVOS DE LOS STORE PROCEDURES


-- 1.- STORE PRODECURE
DELIMITER $$ -- Mysql usa el punto y coma por defecto para terminar sentencias, el poner DELIMITER $$ ayuda para que se ejecute todo el store procedure sin que pare cuando encuentre un punto y coma

CREATE PROCEDURE RegistrarPedido(IN rp_id_pedido INT, IN rp_fecha DATE, IN rp_estado VARCHAR(20), IN rp_id_cliente INT, IN rp_id_producto INT, IN rp_cantidad INT, IN rp_precioU DECIMAL(10,2)) -- Creacion del procedure, los IN son parametro de entrada que se le daran proximamente
BEGIN -- Inicio de procedure, begin indica el incio del conjunto de instrucciones que se ejecutaran 
    if( 
        (SELECT COUNT(*) FROM pedidos WHERE id_cliente = rp_id_cliente AND estado ='pendiente') -- Se cuenta el numero de pedidos que tiene un cliente, cuando el id_cliente sea igual al id cliente que le van a pasar para ejecutar el insert. Agregue la condicion de que el estado del pedido sea pendiente
    )>=5 THEN -- Se le da la condicion de que si es mayor a 5 pedidos pendientes no se podra hacer el INSERT de un nuevo pedido
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cliente con 5 pedidos pendientes, no se puede agregar otro pedido';
    END IF;

    if(
        (SELECT stock FROM productos WHERE id = rp_id_producto) -- Se recupera la informacion de stock de la tabla productos, donde el id de tabla productos sea igual al id_producto que le van a mandar para ejecutar el insert.
    ) <rp_cantidad THEN -- Se le da la condicion de que si la cantidad de stock que estan mandando para el nuevo insert es superior al stock del producto mande error
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No hay stock necesario para cumplir tu pedido';
    END IF;

    INSERT INTO pedidos(id, fecha_pedido, estado, id_cliente)VALUES (rp_id_pedido, rp_fecha, rp_estado, rp_id_cliente);-- Se hace el insert en la tabla pedidos con los valores de los parametros del store procedure, ocupe 3 valores de entrada para las condicionales de stock y pedidos pendientes las demas, son valores de entrada par un nuevo pedido
 
    INSERT INTO detalle_pedido(cantidad, precio_unitario, id_producto, id_pedido) VALUES (rp_cantidad, rp_precioU, rp_id_producto, rp_id_pedido); -- Lo mismo los parametros de entrada del store son los que le dara a la tabla de detalle_pedido

END $$ -- FIN DEL BEGIN Y POR LO TANTO DE LA SERIE DE Instrucciones

DELIMITER ; --Se vuelve a poner el pnto y coma por defecto para terminar sentencias.

-- 2.- STORE PROCEDURE. Registrar una reseña, verificando que el cliente haya comprado el producto.

DELIMITER $$

CREATE PROCEDURE RegistrarResena(IN rr_id INT,IN rr_calificacion INT,IN rr_comentario VARCHAR(300),IN rr_fecha DATE,IN rr_id_producto INT,IN rr_id_cliente INT)
BEGIN
    IF (
        (SELECT COUNT(*) FROM pedidos p --Creo un conteo que va a aumentar si las condiciones son las adecuadas, me ayuda a comprobar si un cliente en verdad compro un producto.
         INNER JOIN detalle_pedido dp ON p.id = dp.id_pedido --Union de la tabla de pedidos con detalle pedido cuando cumplen la igualdad de valores en pedido_id y detalle_pedido_id_pedido, asegurandose que se hable del mismo pedido
         WHERE p.id_cliente = rr_id_cliente AND dp.id_producto = rr_id_producto) --Asegura que el id del id_cliente del pedido y detalle_pedido_id_prodcuto sean iguales a los valores de la llamdada del Procedure, asi comprobando que el cliente haya comprado el producto
    ) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo compradores del producto pueden dejar una reseña'; --Manda este error si no lo ha comprado
    END IF;

    INSERT INTO resenas(id, calificacion, comentario, fecha, id_producto, id_cliente)VALUES (rr_id, rr_calificacion, rr_comentario, rr_fecha, rr_id_producto, rr_id_cliente); --Si ya compro el producto el contador sera 1, por lo tanto no marcara error y se ejecutara la insercion de la resena
END $$

DELIMITER ;

-- 3.- STORE PROCEDURE. Actualizar el stock de un producto después de un pedido

DELIMITER $$

CREATE PROCEDURE ActualizarStock(IN as_id_pedido INT, IN as_cantidad INT) -- Se crea el procedimiento, y declaro las variables que se tienen que dar, para actualizar un pedido. 
BEGIN -- Comienza el ciclo de instrucciones de este procedure
    UPDATE productos -- Actualizara la tabla productos, es la seleccion de la tabla. 
    SET stock = stock - as_cantidad -- Modifica la columna de stock con SET, primero tiene el valor guardado y la resta es la cantidad del producto seleccionado. 
    WHERE id = as_id_pedido; -- Cuando el id de la tabla productos es igual a el valor que se pone cuando llaman al procedure
END $$ --Termina el ciclo de instrucciones de este procedure

DELIMITER ; --ESTE PROCEDURE PUEDE FUNCIONAR MUY BIEN CON EL PROCEDURE DE REGISTRAR_PEDIDO, primero llamas a dicho procedure, se hace el registro y luego llamas a ActualizarStock Con los parametros iguales a los de RegistrarPedido
-- EJemplo
-- CALL RegistrarPedido(17, '2025-01-04', 'pendiente', 1, 11, 2, 20);
-- CALL ActualizarStock(11, 2);



-- 4.- STORE PROCEDURE.  Cambiar el estado de un pedido (por ejemplo, de pendiente a enviado).

DELIMITER $$

CREATE PROCEDURE ActualizarEstado(IN ae_id_pedido INT, IN ae_estado VARCHAR(50)) -- El valor de estado lo da el IN ae_estado mientras que ae_id_pedido, da el id del pedido que se desea modificar
BEGIN
    UPDATE pedidos
    SET estado = ae_estado
    WHERE id = ae_id_pedido;
END $$

DELIMITER ; --PROCEDIMIENTO SIMILAR O IGUAL AL ANTERIOR. Solo que se selecciona la tabla de pedidos, y se modifica su estado

--5.- STORE PROCEDURE.Eliminar reseñas de un producto específico, actualizando el promedio de calificaciones.

DELIMITER $$

CREATE PROCEDURE EliminarResena(IN er_id_resena INT,er_id_producto INT) -- Creacion del procedure, originalmente solo se ocuparia un valor de entrada, pero como se va a mostrar los resultados se le pasa el parametro del id del producto
BEGIN
   DELETE FROM resenas WHERE id = er_id_resena; -- Elimina la resena en base al id_resena y al valor de er_id_resena que se le da a la hora de la llamada del procedure

        SELECT p.id AS id_producto, p.nombre AS nombre_producto, AVG(r.calificacion) AS nuevo_promedio -- Consulta con el nombre de pedido, su id, y el promedio
        FROM productos p -- Union de la tabla producto
        LEFT JOIN resenas r ON p.id = r.id_producto -- Con la tabla resenas, donde con LEFT JEIN se quedan todos los valores de productos, y se unen las resenas que tengan el id_producto igual al id de la tabla producto
        WHERE p.id = er_id_producto -- cuando el p.id sea igual al valor de id_resena que se le da a la hora de llamar al procedure, estto asegura que solo se muestre el producto al cual se le elimino una resena
        GROUP BY p.id, p.nombre; -- Agrupa los valores de producto id y el nombre del producto
END $$

DELIMITER ;

-- 6.- Agregar un nuevo producto, verificando que no exista un duplicado (mismo nombre y categoría).

DELIMITER $$ 

CREATE PROCEDURE RegistrarProducto(IN rp_nombre VARCHAR(100),IN rp_descripcion VARCHAR(250),IN rp_precio DECIMAL (10,2),IN rp_stock INT,IN rp_id_categoria INT)
BEGIN
    IF(
        (SELECT COUNT(*) FROM productos WHERE nombre = rp_nombre AND id_categoria = rp_id_categoria) -- Se da la condicional, con un conteo de que si cumple con el mismo nombre de producto y de categoria,  devolvera un 1, y por lo tanto el error de que ya existe el pedido que quieres registrar
    )>=1 THEN                                                                                        -- la categoria se pide por que hay veces que los productos pueden coincider de nombre pero el conexto de categoria es diferente
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Ya existe el producto';   
END IF;

INSERT INTO productos(nombre,descripcion,precio,stock,id_categoria)VALUES(rp_nombre, rp_descripcion,rp_precio,rp_stock,rp_id_categoria);

END $$

DELIMITER ;

--7.- Actualizar la información de un cliente (por ejemplo, dirección o teléfono).

DELIMITER $$

CREATE PROCEDURE ActualizarCliente(IN ac_id_cliente INT,IN ac_calle VARCHAR(150),IN ac_numero INT,IN ac_estado VARCHAR(50), IN ac_colonia VARCHAR(50),IN ac_alcaldia VARCHAR(70),IN ac_codigo_postal VARCHAR(10))
BEGIN
    IF (
        (SELECT COUNT(*) FROM cliente WHERE id = ac_id_cliente)=0 ---- Comprueba que el cliente este registrado desde su campo id, sino manda error 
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
        (SELECT COUNT(*) FROM productos WHERE stock<5) --Conteo de cuantos productos tienen stock menor  A cinco, si no hay manda mensaje de error, que no hay productos con esa caracteristica
    )=0 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No hay productos con menos de 5 en el stock';
    END IF; 

    SELECT * FROM productos WHERE stock <5; -- Muestra todos los productos, que el stock sea menor a 5

END $$

DELIMITER ; 













