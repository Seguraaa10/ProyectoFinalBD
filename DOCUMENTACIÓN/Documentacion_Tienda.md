# DOCUMENTACIÓN   TIENDA ONLINE 

### 📌Introducción 

Una tienda online de productos necesita un sistema para gestionar sus operaciones, incluyendo productos, clientes, pedidos, reseñas de productos y categorías. Se tuvo que diseñar e implementar una base de datos relacional con al menos 5 tablas que cumpla con los requisitos funcionales que se pidieron, los cuales fueron : 

- La gestión de productos, el registrar productos con diversos atributos. 

- Gestión de clientes. Registrar clientes con sus diversos atributos

- Pedidos. Gestionar pedidos 

- Reseñas. Contar con un sistema de calificación para los productos basado en(1-5 estrellas) y un respectivo comentario. 

- Categorías. Organización de productos en base a categorías. 

- Restricciones. Máximo 5 pedidos pendientes por cliente, Stock de productos no negativo, Reseñas para productos de solamente clientes que hayan comprado el producto. 


#

### 🎯 Objetivo 

El objetivo es diseñar una base de datos normalizada, implementar consultas y 8 procedimientos almacenados, optimizar con índices y validar con datos de prueba. 

Es de gran importancia el tener los conceptos principales para consultas, procedimientos almacenados y bases de datos para aplicarlos en el modelo.
#

### 🖼️ MODELO ER Y SU JUSTIFICACIÓN.


#### PRIMERA FORMA NORMAL:
Una tabla está en primera forma normal si:
-  No tiene atributos multivaluados.
- No tiene atributos compuestos.
- Todos los atributos son atómicos.

#### SEGUNDA FORMA NORMAL:
Una tabla está en segunda forma normal si:
- Está en primera forma normal.
-  Todos los atributos no clave dependen completamente de la clave primaria.

#### ERCERA FORMA NORMAL:
Una tabla está en tercera forma normal si:
- Está en segunda forma normal.
-  No hay dependencias transitivas entre los atributos no clave y la clave primaria.

Estos conceptos aplicados en nuestro modelo:

![Modelo ER del Proyecto](modelo.png)

-------- Table Cliente tiene los siguientes atributos: 

    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(70),
    apellido_paterno VARCHAR(70),
    apellido_materno VARCHAR(70),
    correo VARCHAR(100),

- En está tabla se tuvieron que considerar las FN en el atributo de nombre, ya que el nombre de un cliente, también lleva apellidos tanto el paterno como el materno. Con esto, si el modelo solo tuviera nombre, el valor de la columna si podría ser divisible no sería un atributo atómico. La columna de nombre si podría ser descompuesto en más partes pequeñas (nombre,apellido_paterno,apellido_materno), en consecuencia no cumpliría la Primera Forma normal. Por eso la agregación de columnas independientes para los apellidos del Cliente.

- Igualmente, para el apartado de direccion para un cliente, considere en el modelo que el cliente puede agregar varias direcciones, por lo tanto tendría que ocupar una tabla independiente. Además que al ser una dirección estamos hablando que es un atributo compuesto, ya que la dirección de un cliente la conforman varios aspectos (calle,numero,codigo_postal,etc.). 

- Algo similar sucede con los telefonos registrados por un cliente, solo que en este caso  estamos hablando de atributos multivaluados, como puedes agregar varios telefonos, no sería una pratica correcta que esten todos los telefonos agregados en una sola fila de la columna de telefono, por lo tanto se tiene que crear una tabla independiente. 

En base a esto hice las siguientes tablas: 

Table Direcciones : 

    id INT AUTO_INCREMENT PRIMARY KEY,
    calle VARCHAR(150),
    numero INT,
    estado VARCHAR(50),
    colonia VARCHAR(50),
    alcaldia_municipio VARCHAR(100),
    codigo_postal VARCHAR(10),
    id_cliente INT,
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id)

    


Table telefonos :

    id INT AUTO_INCREMENT PRIMARY KEY,
    telefono VARCHAR(20),
    id_cliente INT,
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id)


- Para las tablas restantes, los atributos que se tenían ya eran atómicos, no eran atributos multivaluados ni compuestos por lo tanto, ya estaban  aplicadas las reglas de la primera forma normal.

Table Pedidos : 

    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_pedido DATE,
    estado VARCHAR(100),
    id_cliente INT,
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id)


Table Categorias : 

    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50),
    descripcion VARCHAR(250)


Table Productos :

    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100),
    descripcion VARCHAR(250),
    Precio DECIMAL(10, 2),
    Stock INT,
    id_categoria INT,
    FOREIGN KEY (id_categoria) REFERENCES Categorias(id)


Table Resenas :

    id INT AUTO_INCREMENT,
    Calificacion INT,
    Comentario VARCHAR(300),
    Fecha DATE,
    id_producto INT,
    Id_cliente INT,
    FOREIGN KEY (id_producto) REFERENCES Productos(id),
    FOREIGN KEY (Id_cliente) REFERENCES Cliente(id)


Table Detalle_Pedido :

    id INT AUTO_INCREMENT PRIMARY KEY,
    id cantidad INT,
    Precio_unitario DECIMAL(10, 2),
    id_producto INT,
    id_pedido INT,
    FOREIGN KEY (id_producto) REFERENCES Productos(Id),
    FOREIGN KEY (id_pedido) REFERENCES Pedidos(id)


-  Para estas tablas, ya se sabe que cumple la Primera Forma Normal, y la segunda se justifica con el hecho de que por lo general esta regla se aplica si tiene varias llaves primarias, se les llama llaves primarias compuestas, y en ninguna los atributos dependen de dos PK, sino de una sola. En el caso de que tuviera dos PK los atributos no clave, tendrían que depender de ambas, y no solo de una, si no fuera el caso, no se estaría cumpliendo la segunda forma normal.

-  Para la tercera, igualmente esta aplicada en este modelo,¿Porqué?, en estas tablas ninguno de los atributos no clave dependen de alguna otra llave primaria que no sea la que le corresponde en su tabla, a que me refiero con esto, a que ningún atributo no clave depende de algun otro atributo dentro de la misma tabla o incluso de otra. Por lo tanto cumple la tercera Forma Normal. 

#

### 📝 SCRIPTS SQL 

- CREACIÓN DE TABLAS E ÍNDICES
```sql
Create DATABASE Tienda;
Use Tienda;

Create Table cliente(
	id INT AUTO_INCREMENT PRIMARY KEY,
	nombre VARCHAR(70),
	apellido_paterno VARCHAR(70),
	apellido_materno VARCHAR(70),
	correo VARCHAR(100) UNIQUE 
);

Create Table direcciones(
	id INT AUTO_INCREMENT PRIMARY KEY,
	calle VARCHAR(150),
	numero INT,
	estado VARCHAR(50),
	colonia VARCHAR(50),
	alcaldia_municipio VARCHAR(70),
	codigo_postal VARCHAR(10),
	id_cliente INT,
	FOREIGN KEY (id_cliente) REFERENCES cliente(id)
);

Create table telefonos(
	id INT AUTO_INCREMENT PRIMARY KEY,
	telefono VARCHAR(20),
	id_cliente INT,
	FOREIGN KEY (id_cliente) REFERENCES cliente(id)
);

Create Table pedidos(
	id INT AUTO_INCREMENT PRIMARY KEY,
	fecha_pedido DATE,
	estado VARCHAR(50),
	id_cliente INT,
	FOREIGN KEY (id_cliente) REFERENCES cliente(id)
);

Create Table categorias(
	id INT AUTO_INCREMENT PRIMARY KEY,
	nombre VARCHAR(50),
    descripcion VARCHAR(250)
);

Create Table productos(
	id INT AUTO_INCREMENT PRIMARY KEY,
	nombre VARCHAR(100),
	descripcion VARCHAR(250),
	Precio DECIMAL(10, 2),
	Stock INT,
	id_categoria INT,
	FOREIGN KEY (id_categoria) REFERENCES categorias(id)
);

Create Table resenas(
	id INT AUTO_INCREMENT PRIMARY KEY,
	Calificacion INT,
	Comentario VARCHAR(300),
	Fecha DATE,
	id_producto INT,
	Id_cliente INT,
	FOREIGN KEY (id_producto) REFERENCES productos(id),
	FOREIGN KEY (Id_cliente) REFERENCES cliente(id)
);

Create Table detalle_Pedido(
	id INT AUTO_INCREMENT PRIMARY KEY,
	cantidad INT CHECK (cantidad >= 0),   
	precio_unitario DECIMAL(10, 2),
	id_producto INT,
	id_pedido INT,
	FOREIGN KEY (id_producto) REFERENCES productos(id),
	FOREIGN KEY (id_pedido) REFERENCES pedidos(id)
);	

CREATE INDEX  idx_bus_producto ON productos(nombre);

CREATE INDEX idx_bus_producto_categoria ON productos(id_categoria);

CREATE INDEX idx_pedidos_clientes ON pedidos(id_cliente);

```

- Datos de Prueba

```sql
INSERT INTO categorias (nombre, descripcion) VALUES
('Farmacia', 'Todo tipo de productos para la salud'),
('Jugueteria','Juguetes para ninos para todas las edades'),
('Limpieza','Todo tipo de productos de limpieza del hogar'),
('Botanas', 'Botanas y dulces'),
('Bebidas', 'Bebidas de todo tipo'),
('Electronica', 'Todo tipo de productos electronicos');

INSERT INTO productos (nombre, descripcion, precio, stock, id_categoria) VALUES
('Penicilina', 'Antibiotico', 87, 16, 1),
('Paracetamol', 'Analgesico', 43, 8, 1),
('Desinfectante de manos', 'Liquido para limpieza de manos', 30, 3, 1),
('Vendas','Vendaje para diferentes heridas', 25, 11, 1),
('Talco', 'Desodorante para pies', 40, 9, 1),
('Jenga','Juego de mesa', 250, 4, 2),
('Balon', 'Balon de futbol', 150, 17, 2),
('Rompecabezas', 'Juego de mesa', 100, 2, 2),
('Barbie', 'Muneca de plastico con accesorios', 125, 21, 2),
('Nerf', 'Pistola de juguete', 400, 9, 2),
('Jabon liquido', 'Detergente para ropa', 20, 11, 3),
('Limpiavidrios', 'Liquido limpiador de vidrios', 100, 18, 3),
('Escoba', 'Escoba de fibra sintetica', 80, 21, 3),
('Trapeador', 'Trapeador de microfibra', 100, 27, 3),
('Franela', 'Tela para limpiar superficies', 35, 3, 3),
('Chips', 'Papas de sal', 20, 9, 4),
('Chettos', 'Papas de queso', 16, 12, 4),
('Palomitas', 'Papas de maiz', 15, 20, 4),
('Galletas', 'Galletas de chocolate', 21, 26, 4),
('Sneakers','Chocolate', 30, 16, 4),
('Penafiel Naranja', 'Bebida de gas sabor naranja', 17, 25, 5),
('Coca Cola', 'Bebida de gas sabor cola', 20, 31, 5),
('Cerveza', 'Bebida alcoholica', 22, 50, 5),
('Gatorade', 'Bebida deportiva', 25, 11, 5),
('Agua natural', 'Agua natural', 10, 32, 5),
('Televisor', 'Pantalla de 90 pulgadas', 20000, 4, 6),
('AirPods', 'Audifonos inalambricos', 4000, 10, 6),
('Laptop', 'Computadora portatil', 11000, 5, 6),
('iPhone', 'Telefono marca Apple', 16000, 8, 6),
('Tablet', 'Dispositivo inteligente', 6000, 12, 6);

INSERT INTO cliente (nombre, apellido_paterno, apellido_materno, correo) VALUES
('Leonardo', 'Segura', 'Baez', 'lslbcs@gmail.com'),
('Rodolfo','Segura','Alvarado','fito123@gamil.com'),
('Eduardo','Guzman','Lopez','lalo@gmail.com'),
('Liliana','Baez','Correa','lilianabz87@gmail.com'),
('Jose','Urquiza','Reyes','Reyesu@gamil.com'),
('Nestor','Baez','Correa','nesbes@outlook.com'),
('Silverio','Segrua','Urquiza','Silverl@gmail.com'), 
('Carlos','Arciniega','Castro','charlyac@gmail.com'),
('Javier','Cirilo','Vargas', 'jairo9@gmail.com'),
('Sebastian','Robledo','Torres','sebitas@gamil.com'),
('Emiliano','Yeic','Cuicame','yeic63@gmail.com'),
('Diana','Gutierrez','Gonzales','dianita90@gmail.com'),
('Andrea','Frias','Tovar','Pato71@gmail.com'),
('Camila','Cruz','Rodriguez','cami09@gmail.com'),
('Frida','Gonzales','Lopez','frii@gmail.com'),
('Valeria','Torres','Torres', 'valto@gmail.com');

INSERT INTO direcciones (calle, numero, estado, colonia, alcaldia_municipio, codigo_postal, id_cliente) VALUES
('Terrones Benitez', 5556, 'CDMX', 'El molinito', 'Cuajimalpa', '05310', 1),
('Miguel Hidalgo', 3131, 'CDMX', 'Memetla', 'Alvaro Obregon', '00218', 2),
('Ocotitla', 7891, 'CDMX', 'Manzanita', 'Miguel Hidalgo', '00182', 3),
('Puebla', 9220, 'CDMX', 'Las flores', 'Azcapotzalco', '09213', 4),
('Mexico', 1123, 'CDMX', 'Pera', 'Iztapalapa', '02183', 5),
('Guadalupe', 4567, 'Estado de Mexico', 'San Juan', 'Ecatepec', '39130', 6),
('Morelos', 2345, 'Estado de Mexico', 'El sol', 'Cocotitlan', '04517', 7),
('Hidalgo', 8217, 'Estado de Mexico', 'Del valle', 'Toluca', '05122', 8),
('Revolucion', 3456, 'Estado de Mexico', 'Juarez', 'Ixtapaluca', '06821', 9),
('Independencia', 7890, 'Estado de Mexico', 'La mancha', 'Almoloya del Rio', '00319', 10),
('Colima', 93103, 'Jalisco', 'Las arboledas', 'Tecamac', '04517', 11),
('Insurgentes', 12831, 'Tijuana', 'La Paz', 'Acambay', '09218', 12),
('Colegio Militar', 03193, 'Sinaloa', 'Palmas', 'Los Mochis', '06821', 13),
('Amealco', 11229, 'Veracruz', 'La pluma', 'Cotorritos', '00319', 14),
('San Pedro', 33449, 'Oaxaca', 'Azura', 'Guadalupe', '04517', 15);

INSERT INTO telefonos (telefono, id_cliente) VALUES
('+52 5613166483', 1),
('+52 5546327646', 2),
('+52 5558135651', 3),
('+52 5642698192', 4),
('+52 5537405207', 5),
('+52 7701928429', 6),
('+52 5501938139', 7),
('+52 5518293923', 8),
('+52 5538283502', 9),
('+52 5510841048', 10),
('+52 5519323049', 11),
('+52 1283813850', 12),
('+52 5519213194', 13),
('+52 5510395103', 14),
('+52 5511930582', 15);

INSERT INTO pedidos (fecha_pedido, estado, id_cliente) VALUES
('2025-01-01', 'Enviado', 1),
('2025-02-02', 'Entregado', 2),
('2025-08-03', 'Pendiente', 3),
('2025-03-04', 'Cancelado', 4),
('2025-05-05', 'Enviado', 5),
('2025-04-06', 'Entregado', 6),
('2025-08-07', 'Pendiente', 7),
('2025-03-08', 'Cancelado', 8),
('2025-03-09', 'Enviado', 9),
('2025-02-10', 'Entregado', 10),
('2025-08-11', 'Pendiente', 11),
('2025-05-12', 'Cancelado', 12),
('2025-06-13', 'Enviado', 13),
('2025-06-14', 'Entregado', 14),
('2025-07-15', 'Pendiente', 15);

INSERT INTO resenas (calificacion, comentario, fecha, id_producto, id_cliente) VALUES
(5, 'Excelente producto', '2025-01-01', 1, 1),
(4, 'Muy bueno', '2025-02-02', 2, 2),
(3, 'Regular', '2025-03-03', 3, 3),
(2, 'Malo', '2025-04-04', 4, 4),
(1, 'Muy malo', '2025-05-05', 5, 5),
(5, 'Excelente calidad', '2025-06-06', 6, 6),
(4, 'Buen producto', '2025-07-07', 7, 7),
(3, 'Aceptable', '2025-08-08', 8, 8),
(2, 'No lo recomiendo', '2025-09-09', 9, 9),
(1, 'Pesimo', '2025-10-10', 10, 10),
(5, 'Excelente', '2025-11-11', 11, 11),
(4, 'Muy bueno', '2025-12-12', 12, 12),
(3, 'Regular', '2025-01-13', 13, 13),
(2, 'Malo', '2025-02-14', 14, 14),
(1, 'Muy mal', '2025-03-15', 15, 15);

INSERT INTO detalle_pedido (cantidad, precio_unitario, id_producto, id_pedido) VALUES
(2, 87.00, 1, 1),
(1, 43.00, 2, 2),
(3, 30.00, 3, 3),
(4, 25.00, 4, 4),
(5, 40.00, 5, 5),
(2, 250.00, 6, 6),
(1, 150.00, 7, 7),
(3, 100.00, 8, 8),
(4, 125.00, 9, 9),
(5, 400.00, 10, 10),
(2, 20.00, 11, 11),
(1, 100.00, 12, 12),
(3, 80.00, 13, 13),
(4, 100.00, 14, 14),
(5, 20.00, 15, 15);


```

- CONSULTAS 

```sql
-- CONSULTA 1.- Listar productos por catgegoria, ordenados por precio ascendete

SELECT c.id AS id_categoria,c.nombre AS categoria, p.id AS producto_id, p.nombre,p.stock, p.precio 
FROM categorias c INNER JOIN productos p ON p.id_categoria = c.id 
WHERE p.stock > 0 AND c.nombre = 'farmacia' ORDER BY p.precio ASC; 


-- CONSULTA 2.- Listar a los clientes con pedidos pendientes y el total de compras

SELECT c.id AS id_cliente,c.nombre AS nombre_cliente, c.apellido_paterno AS apellido_paterno,  
COUNT(DISTINCT p.id) AS total_pedidos_pendientes, 
SUM(dp.cantidad * dp.precio_unitario) AS total_compras 

FROM cliente c 
LEFT JOIN  pedidos p ON p.id_cliente = c.id AND p.estado = 'pendiente' 
LEFT JOIN detalle_pedido dp ON p.id = dp.id_pedido 
GROUP BY  c.id, c.nombre, c.apellido_paterno, c.apellido_materno 
HAVING total_pedidos_pendientes > 0 ORDER BY total_compras DESC;


-- CONSULTA 3.- Reporte de los 5 productos con mejor calificacion

SELECT p.id AS id_producto, p.nombre AS nombre_producto, AVG(r.calificacion) AS promedio_calificacion 
FROM productos p 
INNER JOIN resenas r ON p.id = r.id_producto 
GROUP BY p.id, p.nombre ORDER BY promedio_calificacion DESC LIMIT 5; 

```

- PROCEDIMIENTOS ALMACENADOS

```sql 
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

```
#

### 📊  RESULTADOS Y ANÁLISIS DE RENDIMIENTO.

#### CONSULTAS

- CONSULTA 1.- Listar productos por catgegoria, ordenados por precio ascendete


![Resultado reseña](imagenes/Consulta1.png)

- CONSULTA 2.- Listar a los clientes con pedidos pendientes y el total de compras.


![Resultado reseña](imagenes/Consulta2.png)

- CONSULTA 3.- Reporte de los 5 productos con mejor calificacion.


![Resultado reseña](imagenes/Consulta3.png)

#

#### PROCEDIMIENTOS ALMACENADOS

- STORE PRODECURE 1. Registrar un nuevo pedido, verificando el límite de 5 pedidos pendientes y stock suficiente.


![Resultado reseña](imagenes/Procedure1.png)


![Resultado reseña](imagenes/Procedure11.png)




- STORE PROCEDURE 2. Registrar una reseña, verificando que el cliente haya comprado el producto. 


![Resultado reseña](imagenes/Procedure2.png)


- STORE PROCEDURE 3. Actualizar el stock de un producto después de un pedido.

![Resultado reseña](imagenes/Procedure3.png)


- STORE PROCEDURE 4. Cambiar el estado de un Producto.

![Resultado reseña](imagenes/Procedure4.png)


- STORE PROCEDURE 5.Eliminar reseñas de un producto específico, actualizando el promedio de calificaciones. 

![Resultado reseña](imagenes/Procedure5.png)



- STORE PROCEDURE 6. Agregar un nuevo producto, verificando que no exista un duplicado (mismo nombre y categoría).

![Resultado reseña](imagenes/Procedure6.png)

- STORE PROCEDURE 7. Actualizar la información de un cliente (por ejemplo, dirección o teléfono).

![Resultado reseña](imagenes/Procedure7.png)

- STORE PROCEDURE 8. Generar un reporte de productos con stock bajo (menos de 5 unidades).

![Resultado reseña](imagenes/Procedure8.png)

#

### 🏁 CONCLUSIONES Y LECCIONES APRENDIDAS.

Con este proyecto, puedo llegar a muchas cosas, desde el hecho que no aprendimos meros conceptos de bases de datos, sino que con la implementación en una base de datos que implica trabajo, esfuerzo, raciocinio, y capacidad de análisis te los dejan más claros. 

Cabe aclarar que el hecho de hacerlo solo y estar sometido a tus ideas propias es de gran ayuda, esto me fue desafiante pero nada que no pudiera cumplir. 

Otro punto importante de este proyecto, es la idea de ya comenzar a formalizar este tipo de trabajos, poniendo en marcha las buenas prácticas de organización e incluso de forma de entrega. Todos estos detalles hacen un trabajo más profesional 

Támbien cabe aclarar que no todo fue bueno, después de varios errores, comprendes que lo más importante de un proyecto es el análisis, ya que es la base de todo tu trabajo, aprendí la lección, con varios errores, pero lo importante fue que al final comprendi su importancia.

Ningun detalle es pequeño, debes de ser conciso en tus ideas y en la proyección de tus trabajos, no puedes dejar nada al azar, desde los plurales y singulares en los atributos el tenerlos bien definidos ahorran horas de trabajo. 

































  























