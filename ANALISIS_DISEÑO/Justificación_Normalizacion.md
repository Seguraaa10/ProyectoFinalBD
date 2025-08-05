## JUSTIFICACIÓN DE NORMALIZACIÓN  

Primero, tenemos que tener en cuenta cuales son las características y restricciones de las tres primeras Formas Normales.

PRIMERA FORMA NORMAL:
Una tabla está en primera forma normal si:
— No tiene atributos multivaluados.
— No tiene atributos compuestos.
— Todos los atributos son atómicos.

SEGUNDA FORMA NORMAL:
Una tabla está en segunda forma normal si:
— Está en primera forma normal.
— Todos los atributos no clave dependen completamente de la clave primaria.

TERCERA FORMA NORMAL:
Una tabla está en tercera forma normal si:
— Está en segunda forma normal.
— No hay dependencias transitivas entre los atributos no clave y la clave primaria.

Estos conceptos aplicados en nuestro modelo: 

![Modelo ER del Proyecto](modelo.png)

-------- Table Cliente tiene los siguientes atributos: 

	id INT AUTO_INCREMENT PRIMARY KEY,
	nombre VARCHAR(70),
	apellido_paterno VARCHAR(70),
	apellido_materno VARCHAR(70),
	correo VARCHAR(100),

1. En está tabla se tuvieron que considerar las FN en el atributo de nombre, ya que el nombre de un cliente, también lleva apellidos tanto el paterno como el materno. Con esto, si el modelo solo tuviera nombre, el valor de la columna si podría ser divisible no sería un atributo atómico. La columna de nombre si podría ser descompuesto en más partes pequeñas (nombre,apellido_paterno,apellido_materno), en consecuencia no cumpliría la Primera Forma normal. Por eso la agregación de columnas independientes para los apellidos del Cliente.

2. Igualmente, para el apartado de direccion para un cliente, considere en el modelo que el cliente puede agregar varias direcciones, por lo tanto tendría que ocupar una tabla independiente. Además que al ser una dirección estamos hablando que es un atributo compuesto, ya que la dirección de un cliente la conforman varios aspectos (calle,numero,codigo_postal,etc.). 

3. Algo similar sucede con los telefonos registrados por un cliente, solo que en este caso  estamos hablando de atributos multivaluados, como puedes agregar varios telefonos, no sería una pratica correcta que esten todos los telefonos agregados en una sola fila de la columna de telefono, por lo tanto se tiene que crear una tabla independiente. 

En base a esto hice las siguientes tablas: 

-------- Table Direcciones tiene los atributos: 

	id INT AUTO_INCREMENT PRIMARY KEY,
	calle VARCHAR(150),
	numero INT,
	estado VARCHAR(50),
	colonia VARCHAR(50),
	alcaldia_municipio VARCHAR(100),
	codigo_postal VARCHAR(10),
	id_cliente INT,
	FOREIGN KEY (id_cliente) REFERENCES Cliente(id)

	


-------- Table telefonos tiene los atributos: 

	id INT AUTO_INCREMENT PRIMARY KEY,
	telefono VARCHAR(20),
	id_cliente INT,
	FOREIGN KEY (id_cliente) REFERENCES Cliente(id)


Para las tablas restantes, los atributos que se tenían ya eran atómicos, no eran atributos multivaluados ni compuestos por lo tanto, ya estaban  aplicadas las reglas de la primera forma normal.

-------- Table Pedidos tiene los atributos: 

	id INT AUTO_INCREMENT PRIMARY KEY,
	fecha_pedido DATE,
	estado VARCHAR(100),
	id_cliente INT,
	FOREIGN KEY (id_cliente) REFERENCES Cliente(id)


-------- Table Categorias tiene los atributos:

	id INT AUTO_INCREMENT PRIMARY KEY,
	nombre VARCHAR(50),
    descripcion VARCHAR(250)


-------- Table Productos tiene los atributos

	id INT AUTO_INCREMENT PRIMARY KEY,
	nombre VARCHAR(100),
	descripcion VARCHAR(250),
	Precio DECIMAL(10, 2),
	Stock INT,
	id_categoria INT,
	FOREIGN KEY (id_categoria) REFERENCES Categorias(id)


-------- Table Resenas tiene los atributos

	id INT AUTO_INCREMENT,
	Calificacion INT,
	Comentario VARCHAR(300),
	Fecha DATE,
	id_producto INT,
	Id_cliente INT,
	FOREIGN KEY (id_producto) REFERENCES Productos(id),
	FOREIGN KEY (Id_cliente) REFERENCES Cliente(id)


-------- Table Detalle_Pedido tiene los atributos:

	id INT AUTO_INCREMENT PRIMARY KEY,
	id cantidad INT,
	Precio_unitario DECIMAL(10, 2),
	id_producto INT,
	id_pedido INT,
	FOREIGN KEY (id_producto) REFERENCES Productos(Id),
	FOREIGN KEY (id_pedido) REFERENCES Pedidos(id)


4. Para estas tablas, ya se sabe que cumple la Primera Forma Normal, y la segunda se justifica con el hecho de que por lo general esta regla se aplica si tiene varias llaves primarias, se les llama llaves primarias compuestas, y en ninguna los atributos dependen de dos PK, sino de una sola. En el caso de que tuviera dos PK los atributos no clave, tendrían que depender de ambas, y no solo de una, si no fuera el caso, no se estaría cumpliendo la segunda forma normal.

5. Para la tercera, igualmente esta aplicada en este modelo,¿Porqué?, en estas tablas ninguno de los atributos no clave dependen de alguna otra llave primaria que no sea la que le corresponde en su tabla, a que me refiero con esto, a que ningún atributo no clave depende de algun otro atributo dentro de la misma tabla o incluso de otra. Por lo tanto cumple la tercera Forma Normal. 






