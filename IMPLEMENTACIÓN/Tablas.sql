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
