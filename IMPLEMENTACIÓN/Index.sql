CREATE INDEX  idx_bus_producto ON productos(nombre);

CREATE INDEX idx_bus_producto_categoria ON productos(id_categoria);

CREATE INDEX idx_pedidos_clientes ON pedidos(id_cliente);
