CONSULTA 1.- Listar productos por catgegoria, ordenados por precio ascendete

mysql> SELECT c.id AS id_categoria,c.nombre AS categoria, p.id AS producto_id, p.nombre,p.stock, p.precio
    -> FROM categorias c INNER JOIN productos p ON p.id_categoria = c.id
    -> WHERE p.stock > 0 AND c.nombre = 'farmacia' ORDER BY p.precio ASC;

+--------------+-----------+-------------+------------------------+-------+--------+
| id_categoria | categoria | producto_id | nombre                 | stock | precio |
+--------------+-----------+-------------+------------------------+-------+--------+
|            1 | Farmacia  |           4 | Vendas                 |    11 |  25.00 |
|            1 | Farmacia  |           3 | Desinfectante de manos |     3 |  30.00 |
|            1 | Farmacia  |           5 | Talco                  |     9 |  40.00 |
|            1 | Farmacia  |           2 | Paracetamol            |     8 |  43.00 |
|            1 | Farmacia  |           1 | Penicilina             |    16 |  87.00 |
+--------------+-----------+-------------+------------------------+-------+--------+
5 rows in set (0.01 sec)


-----------------------------------------------------------------------------------------------------------------------------------

CONSULTA 2.- Listar a los clientes con pedidos pendientes y el total de compras.

mysql> SELECT c.id AS id_cliente,c.nombre AS nombre_cliente, c.apellido_paterno AS apellido_paterno,
    -> COUNT(DISTINCT p.id) AS total_pedidos_pendientes,
    -> SUM(dp.cantidad * dp.precio_unitario) AS total_compras
    ->
    -> FROM cliente c
    -> LEFT JOIN  pedidos p ON p.id_cliente = c.id AND p.estado = 'pendiente'
    -> LEFT JOIN detalle_pedido dp ON p.id = dp.id_pedido
    -> GROUP BY  c.id, c.nombre, c.apellido_paterno, c.apellido_materno
    -> HAVING total_pedidos_pendientes > 0 ORDER BY total_compras DESC;

+------------+----------------+------------------+--------------------------+---------------+
| id_cliente | nombre_cliente | apellido_paterno | total_pedidos_pendientes | total_compras |
+------------+----------------+------------------+--------------------------+---------------+
|          5 | Jose           | Urquiza          |                        1 |        300.00 |
|          3 | Eduardo        | Guzman           |                        5 |        275.00 |
|          7 | Silverio       | Segrua           |                        1 |        150.00 |
|         15 | Frida          | Gonzales         |                        1 |        100.00 |
|         11 | Emiliano       | Yeic             |                        1 |         40.00 |
+------------+----------------+------------------+--------------------------+---------------+
5 rows in set (0.02 sec)


-----------------------------------------------------------------------------------------------------------------------------------

CONSULTA 3.- Reporte de los 5 productos con mejor calificacion.

mysql> SELECT p.id AS id_producto, p.nombre AS nombre_producto, AVG(r.calificacion) AS promedio_calificacion
    -> FROM productos p
    -> INNER JOIN resenas r ON p.id = r.id_producto
    -> GROUP BY p.id, p.nombre ORDER BY promedio_calificacion DESC LIMIT 5;

+-------------+-----------------+-----------------------+
| id_producto | nombre_producto | promedio_calificacion |
+-------------+-----------------+-----------------------+
|          11 | Jabon liquido   |                5.0000 |
|           6 | Jenga           |                5.0000 |
|          12 | Limpiavidrios   |                4.0000 |
|           7 | Balon           |                4.0000 |
|           8 | Rompecabezas    |                3.0000 |
+-------------+-----------------+-----------------------+
5 rows in set (0.01 sec)


-----------------------------------------------------------------------------------------------------------------------------------


