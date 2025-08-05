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





  
