-- Iniciaremos com uma QUEST / MISSÃO
-- O cliente Walter Paulo Costenaro quer 1 pizza de Atum e 2 napolitanas.
-- cliente_id 98
-- pizza_id 5, valor 32.29
-- pizza_id 28, valor 33.41
SELECT valor FROM pizzas WHERE pizza_id = 5;
SELECT valor FROM pizzas WHERE pizza_id = 28;

INSERT INTO pedidos VALUES
(default, 98, CURDATE(), NOW(), null);

SELECT * FROM pedidos ORDER BY pedido_id DESC LIMIT 1;
SELECT LAST_INSERT_ID();
-- pedido_id 27

INSERT INTO itens_pedido VALUES
(27,5,1,(SELECT valor FROM pizzas WHERE pizza_id = 5)),
(27,28,2,(SELECT valor FROM pizzas WHERE pizza_id = 28));

SELECT * FROM itens_pedido WHERE pedido_id = 27;

-- Calcular o valor do pedido e atualizar
SELECT sum(valor * quantidade) FROM itens_pedido WHERE pedido_id = 27;

UPDATE pedidos
    SET valor = (SELECT sum(valor * quantidade) FROM itens_pedido WHERE pedido_id = 27)
    WHERE pedido_id = 27;

SELECT * FROM pedidos WHERE pedido_id = 27;

-- Vamos criar uma PROCEDURE que calcule o valor total do pedido
DELIMITER $
CREATE PROCEDURE atulizaValorPedido(id int)
    BEGIN
        UPDATE pedidos
        SET valor = (SELECT sum(valor * quantidade) FROM itens_pedido WHERE pedido_id = id)
        WHERE pedido_id = id;
    END $
DELIMITER ;

-- Excluir e criar denovo a mesma PROCEDURE sem alterar os delimitadores
DROP PROCEDURE IF EXISTS atulizaValorPedido;
CREATE PROCEDURE atulizaValorPedido(id int)
UPDATE pedidos
    SET valor = (SELECT sum(valor * quantidade) FROM itens_pedido WHERE pedido_id = id)
    WHERE pedido_id = id;

-- Para testar
SELECT * FROM pedidos WHERE pedido_id = 27;
-- Alterar o valor para nulo
UPDATE pedidos SET valor = null WHERE pedido_id = 27;
SELECT * FROM pedidos WHERE pedido_id = 27;
-- Utilizar o Procedimento para alterar
CALL atulizaValorPedido(27);
SELECT * FROM pedidos WHERE pedido_id = 27;

-- Para ver quais procedimentos um Banco de dados possui armazenado.
SHOW PROCEDURE STATUS;
-- Missão 2: A Cliente Sara Luzia de Melo quer 2 pizzas Napolitanas
-- Registre este pedido:
SELECT * FROM clientes;
SELECT * FROM pizzas;
INSERT INTO pedidos VALUES (default, 91, CURDATE(), NOW(), null);
INSERT INTO itens_pedido VALUES (28,28, 2,(SELECT valor FROM pizzas WHERE pizza_id = 28));
SELECT * FROM pedidos WHERE pedido_id = 28;
CALL atulizaValorPedido(28);
SELECT * FROM pedidos WHERE pedido_id = 28;



-- Desafio
-- Crie um Procedimento Armazenado que receba três parâmetros (cliente_id, pizza_id e quantidade) e registre um pedido de um item calculando o total ex: pedidoDeUmItem(cli_id int, piz_id int, qtd int)
-- Cadastre os seguintes pedidos para testar:
-- "Thamires de Campos Luz" quer uma pizza "Vienense"
-- "Everton Jose de Souza" que duas "Toscana"
-- "Silvia Roberta de Jesus Garcia" que uma "Canadense" e 2 "Cubanas"

drop procedure if exists pedidoDeUmItem;
delimiter $
create procedure pedidoDeUmItem(cli_id int, piz_id int, qtd int)
begin
insert into pedidos values
(default, cli_id, curdate(), now(), null);
set @id_pedido = last_insert_id();
insert into itens_pedido values
(@id_pedido, piz_id, qtd,
(select valor from pizzas where pizza_id = piz_id));
update pedidos
set valor = (
select sum(valor * quantidade)
from itens_pedido
where pedido_id = @id_pedido
)
where pedido_id = @id_pedido;
end $
delimiter ;
-- Pedido 1
select cliente_id into @cli
from clientes
where nome = 'Thamires de Campos Luz';
select pizza_id into @piz
from pizzas
where nome = 'Vienense';
call pedidoDeUmItem(@cli, @piz, 1);

-- Pedido 2
select cliente_id into @cli
from clientes
where nome = 'Everton Jose de Souza';
select pizza_id into @piz
from pizzas
where nome = 'Toscana';
call pedidoDeUmItem(@cli, @piz, 2);

-- Pedido 3

select cliente_id into @cli
from clientes
where nome = 'Silvia Roberta de Jesus Garcia';
select pizza_id into @piz
from pizzas
where nome = 'Canadense';
call pedidoDeUmItem(@cli, @piz, 1);
select pizza_id into @piz
from pizzas
where nome = 'Cubana';
call pedidoDeUmItem(@cli, @piz, 2);

--

select * from pedidos
order by pedido_id desc;
select * from itens_pedido
order by pedido_id desc;

-- show procedure status;