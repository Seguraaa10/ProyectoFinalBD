1.- STORE PRODECURE. Registrar un nuevo pedido, verificando el límite de 5 pedidos pendientes y stock suficiente.

------- CASO EXITOSO: El cliente NO tiene 5 pedidos pendientes y hay stock suficiente

mysql> CALL RegistrarPedido(1001, CURDATE(), 'pendiente', 1, 2, 2, 43.00);
Query OK, 1 row affected (0.02 sec)

mysql> SELECT * FROM pedidos WHERE id = 1001;

+------+--------------+-----------+------------+
| id   | fecha_pedido | estado    | id_cliente |
+------+--------------+-----------+------------+
| 1001 | 2025-08-05   | pendiente |          1 |
+------+--------------+-----------+------------+
1 row in set (0.00 sec)

------- CASO NO EXITOSO: El cliente tiene 5 pedidos pendientes.

mysql> SELECT * FROM pedidos WHERE id_cliente = 3;

+----+--------------+-----------+------------+
| id | fecha_pedido | estado    | id_cliente |
+----+--------------+-----------+------------+
|  3 | 2025-08-03   | Pendiente |          3 |
| 18 | 2025-08-04   | pendiente |          3 |
| 19 | 2025-08-04   | pendiente |          3 |
| 20 | 2025-08-04   | pendiente |          3 |
| 21 | 2025-08-04   | pendiente |          3 |
+----+--------------+-----------+------------+
5 rows in set (0.00 sec)

mysql> CALL RegistrarPedido(22, '2025-08-05', 'pendiente', 3, 1, 1, 87.00);   ------LLAMADA AL PROCEDURE 
ERROR 1644 (45000): Cliente con 5 pedidos pendientes, no se puede agregar otro pedido

------- CASO NO EXITOSO: Stock no suficiente.

mysql> SELECT * FROM productos WHERE id = 31;

+----+---------+-------------------+--------+-------+--------------+
| id | nombre  | descripcion       | Precio | Stock | id_categoria |
+----+---------+-------------------+--------+-------+--------------+
| 31 | Bacardi | Bebida Alcoholica | 350.00 |     0 |            5 |
+----+---------+-------------------+--------+-------+--------------+
1 row in set (0.00 sec)

mysql> CALL RegistrarPedido(22, '2025-08-05', 'pendiente', 1, 31, 1, 350);
ERROR 1644 (45000): No hay stock necesario para cumplir tu pedido.

-----------------------------------------------------------------------------------------------------------------------------------

2.- STORE PROCEDURE. Registrar una reseña, verificando que el cliente haya comprado el producto.

------- CASO EXITOSO 

mysql> CALL RegistrarResena(1, 5, 'Muy buen producto En todo sentido', '2025-08-05', 2, 1);
Query OK, 1 row affected (0.01 sec)

mysql> SELECT * FROM resenas;

+----+--------------+-----------------------------------+------------+-------------+------------+
| id | Calificacion | Comentario                        | Fecha      | id_producto | Id_cliente |
+----+--------------+-----------------------------------+------------+-------------+------------+
|  1 |            5 | Muy buen producto En todo sentido | 2025-08-05 |           2 |          1 |
|  3 |            3 | Regular                           | 2025-03-03 |           3 |          3 |
|  4 |            2 | Malo                              | 2025-04-04 |           4 |          4 |
|  5 |            1 | Muy malo                          | 2025-05-05 |           5 |          5 |
|  6 |            5 | Excelente calidad                 | 2025-06-06 |           6 |          6 |
|  7 |            4 | Buen producto                     | 2025-07-07 |           7 |          7 |
|  8 |            3 | Aceptable                         | 2025-08-08 |           8 |          8 |
|  9 |            2 | No lo recomiendo                  | 2025-09-09 |           9 |          9 |
| 10 |            1 | Pesimo                            | 2025-10-10 |          10 |         10 |
| 11 |            5 | Excelente                         | 2025-11-11 |          11 |         11 |
| 12 |            4 | Muy bueno                         | 2025-12-12 |          12 |         12 |
| 13 |            3 | Regular                           | 2025-01-13 |          13 |         13 |
| 14 |            2 | Malo                              | 2025-02-14 |          14 |         14 |
| 15 |            1 | Muy mal                           | 2025-03-15 |          15 |         15 |
+----+--------------+-----------------------------------+------------+-------------+------------+
14 rows in set (0.00 sec)

------- CASO NO EXITOSO 

mysql> CALL RegistrarResena(2, 4, 'MALO', '2025-08-05', 3, 1);
ERROR 1644 (45000): Solo compradores del producto pueden dejar una resena

-----------------------------------------------------------------------------------------------------------------------------------

3.- STORE PROCEDURE. Actualizar el stock de un producto después de un pedido

mysql> SELECT * FROM productos WHERE id = 9;
+----+--------+-----------------------------------+--------+-------+--------------+
| id | nombre | descripcion                       | Precio | Stock | id_categoria |
+----+--------+-----------------------------------+--------+-------+--------------+
|  9 | Barbie | Muneca de plastico con accesorios | 125.00 |    21 |            2 |
+----+--------+-----------------------------------+--------+-------+--------------+
1 row in set (0.00 sec)

mysql> CALL ActualizarStock(9,3);
Query OK, 1 row affected (0.01 sec)

mysql> SELECT * FROM productos WHERE id = 9;
+----+--------+-----------------------------------+--------+-------+--------------+
| id | nombre | descripcion                       | Precio | Stock | id_categoria |
+----+--------+-----------------------------------+--------+-------+--------------+
|  9 | Barbie | Muneca de plastico con accesorios | 125.00 |    18 |            2 |
+----+--------+-----------------------------------+--------+-------+--------------+
1 row in set (0.00 sec)

-----------------------------------------------------------------------------------------------------------------------------------

4.- STORE PROCEDURE. Cambiar el estado de un Producto.

mysql> SELECT * FROM pedidos WHERE id = 1001;

+------+--------------+------------+------------+
| id   | fecha_pedido | estado     | id_cliente |
+------+--------------+------------+------------+
| 1001 | 2025-08-05   | completado |          1 |
+------+--------------+------------+------------+
1 row in set (0.00 sec)

mysql> CALL ActualizarEstado(1001,'enviado');
Query OK, 1 row affected (0.00 sec)

mysql> SELECT * FROM pedidos WHERE id = 1001;

+------+--------------+---------+------------+
| id   | fecha_pedido | estado  | id_cliente |
+------+--------------+---------+------------+
| 1001 | 2025-08-05   | enviado |          1 |
+------+--------------+---------+------------+
1 row in set (0.00 sec)

-----------------------------------------------------------------------------------------------------------------------------------

5.-STORE PROCEDURE.Eliminar reseñas de un producto específico, actualizando el promedio de calificaciones. 

mysql> SELECT * FROM resenas WHERE id_producto = 1 ;

+----+--------------+------------+------------+-------------+------------+
| id | Calificacion | Comentario | Fecha      | id_producto | Id_cliente |
+----+--------------+------------+------------+-------------+------------+
| 16 |            4 | Muy bueno  | 2025-08-05 |           1 |          1 |
| 18 |            2 | Malos      | 2025-08-05 |           1 |          2 |
| 19 |            3 | Medio      | 2025-08-05 |           1 |          5 |
+----+--------------+------------+------------+-------------+------------+
3 rows in set (0.00 sec)

mysql> CALL EliminarResena(19,1);

+-------------+-----------------+----------------+
| id_producto | nombre_producto | nuevo_promedio |
+-------------+-----------------+----------------+
|           1 | Penicilina      |         3.0000 |
+-------------+-----------------+----------------+
1 row in set (0.01 sec)

Query OK, 0 rows affected (0.01 sec)

-----------------------------------------------------------------------------------------------------------------------------------

6.-STORE PROCEDURE. Agregar un nuevo producto, verificando que no exista un duplicado (mismo nombre y categoría).

mysql> SELECT * FROM productos WHERE id = 20;
+----+----------+-------------+--------+-------+--------------+
| id | nombre   | descripcion | Precio | Stock | id_categoria |
+----+----------+-------------+--------+-------+--------------+
| 20 | Sneakers | Chocolate   |  30.00 |    16 |            4 |
+----+----------+-------------+--------+-------+--------------+
1 row in set (0.00 sec)

mysql> CALL RegistrarProducto('Sneakers', 'Chocolate', 30.00, 16, 4);
ERROR 1644 (45000): Ya existe el producto
mysql> CALL RegistrarProducto('Sneakers Blancos', 'Chocolate blanco', 30.00, 10, 4);
Query OK, 1 row affected (0.01 sec)

mysql> SELECT * FROM productos WHERE id = 34;
+----+------------------+------------------+--------+-------+--------------+
| id | nombre           | descripcion      | Precio | Stock | id_categoria |
+----+------------------+------------------+--------+-------+--------------+
| 34 | Sneakers Blancos | Chocolate blanco |  30.00 |    10 |            4 |
+----+------------------+------------------+--------+-------+--------------+
1 row in set (0.00 sec)

-----------------------------------------------------------------------------------------------------------------------------------

7.-STORE PROCEDURE Actualizar la información de un cliente (por ejemplo, dirección o teléfono).

mysql> SELECT * FROM direcciones;
+----+------------------+--------+------------------+---------------+--------------------+---------------+------------+
| id | calle            | numero | estado           | colonia       | alcaldia_municipio | codigo_postal | id_cliente |
+----+------------------+--------+------------------+---------------+--------------------+---------------+------------+
|  1 | Terrones Benitez |   5556 | CDMX             | El molinito   | Cuajimalpa         | 05310         |          1 |
|  2 | Miguel Hidalgo   |   3131 | CDMX             | Memetla       | Alvaro Obregon     | 00218         |          2 |
|  3 | Ocotitla         |   7891 | CDMX             | Manzanita     | Miguel Hidalgo     | 00182         |          3 |
|  4 | Puebla           |   9220 | CDMX             | Las flores    | Azcapotzalco       | 09213         |          4 |
|  5 | Mexico           |   1123 | CDMX             | Pera          | Iztapalapa         | 02183         |          5 |
|  6 | Guadalupe        |   4567 | Estado de Mexico | San Juan      | Ecatepec           | 39130         |          6 |
|  7 | Morelos          |   2345 | Estado de Mexico | El sol        | Cocotitlan         | 04517         |          7 |
|  8 | Hidalgo          |   8217 | Estado de Mexico | Del valle     | Toluca             | 05122         |          8 |
|  9 | Revolucion       |   3456 | Estado de Mexico | Juarez        | Ixtapaluca         | 06821         |          9 |
| 10 | Independencia    |   7890 | Estado de Mexico | La mancha     | Almoloya del Rio   | 00319         |         10 |
| 11 | Colima           |  93103 | Jalisco          | Las arboledas | Tecamac            | 04517         |         11 |
| 12 | Insurgentes      |  12831 | Tijuana          | La Paz        | Acambay            | 09218         |         12 |
| 13 | Colegio Militar  |   3193 | Sinaloa          | Palmas        | Los Mochis         | 06821         |         13 |
| 14 | Amealco          |  11229 | Veracruz         | La pluma      | Cotorritos         | 00319         |         14 |
| 15 | San Pedro        |  33449 | Oaxaca           | Azura         | Guadalupe          | 04517         |         15 |
+----+------------------+--------+------------------+---------------+--------------------+---------------+------------+
15 rows in set (0.00 sec)

mysql> CALL ActualizarCliente(15, 'Av. Reforma', 456, 'CDMX', 'Juárez', 'Cuauhtémoc', '06600');
Query OK, 1 row affected (0.05 sec)

mysql> SELECT * FROM direcciones WHERE id = 15;
+----+-------------+--------+--------+---------+--------------------+---------------+------------+
| id | calle       | numero | estado | colonia | alcaldia_municipio | codigo_postal | id_cliente |
+----+-------------+--------+--------+---------+--------------------+---------------+------------+
| 15 | Av. Reforma |    456 | CDMX   | Juárez  | Cuauhtémoc         | 06600         |         15 |
+----+-------------+--------+--------+---------+--------------------+---------------+------------+
1 row in set (0.00 sec)


-----------------------------------------------------------------------------------------------------------------------------------
8.- STORE PROCEDURE. Generar un reporte de productos con stock bajo (menos de 5 unidades).

mysql> CALL PocoStock();
+----+------------------------+--------------------------------+----------+-------+--------------+
| id | nombre                 | descripcion                    | Precio   | Stock | id_categoria |
+----+------------------------+--------------------------------+----------+-------+--------------+
|  3 | Desinfectante de manos | Liquido para limpieza de manos |    30.00 |     3 |            1 |
|  6 | Jenga                  | Juego de mesa                  |   250.00 |     4 |            2 |
|  8 | Rompecabezas           | Juego de mesa                  |   100.00 |     2 |            2 |
| 15 | Franela                | Tela para limpiar superficies  |    35.00 |     3 |            3 |
| 26 | Televisor              | Pantalla de 90 pulgadas        | 20000.00 |     4 |            6 |
| 31 | Bacardi                | Bebida Alcoholica              |   350.00 |     0 |            5 |
+----+------------------------+--------------------------------+----------+-------+--------------+
6 rows in set (0.03 sec)

Query OK, 0 rows affected (0.20 sec)



