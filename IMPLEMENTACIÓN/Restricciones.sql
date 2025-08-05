DELIMITER $$

CREATE TRIGGER MaxPedidosPendientes
BEFORE INSERT ON pedidos
FOR EACH ROW 
BEGIN 
    if(
        SELECT COUNT (*) FROM pedidos WHERE id_cliente = New.id_cliente AND estado ='pendiente'
    )>=5 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cliente con 5 pedidos pendientes, no se puede agregar otro pedido';
    END IF;
END $$

DELIMITER ; 


DELIMITER $$

CREATE TRIGGER SoloCompradores
BEFORE INSERT ON resenas
FOR EACH ROW
BEGIN 
IF (
    SELECT COUNT(*) FROM pedidos p
    INNER JOIN detalle_pedido dp ON p.id = dp.id_pedido
    WHERE p.id_cliente = NEW.id_cliente AND dp.id_producto = NEW.id_producto
  )=0 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Solo compradores del producto pueden dejar reseña';
  END IF;
END $$

DELIMITER ;






