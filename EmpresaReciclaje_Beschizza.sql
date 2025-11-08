create database empresa_beschizza;

use empresa_beschizza;

create table socios (
id_socio int auto_increment primary key,
nombre varchar(30) not null,
área varchar(30),
puesto varchar(30));

create table clientes (
id_cliente int auto_increment primary key,
nombre varchar(30) not null,
teléfono varchar(30),
edad varchar(30),
correo varchar(30));

create table proveedores (
id_proveedor int auto_increment primary key,
organización varchar(30) not null,
correo varchar (30),
teléfono varchar (30));

create table productos (
id_producto int auto_increment primary key,
nombre varchar(30) not null,
costo decimal(5,0) not null,
precio decimal(5,0) not null);

create table empleados (
id_empleado int auto_increment primary key,
nombre varchar(30) not null,
área varchar(30) not null,
puesto varchar(30) not null);

create table prestamistas (
id_prestamista int auto_increment primary key,
nombre varchar(30) not null,
entidad varchar(30));

create table empresa (
id_empresa int auto_increment primary key,
RUT varchar(30),
rubro varchar(30),
direccion varchar(30),
razon_social varchar(30));

create table prestamos (
id_prestamo int auto_increment primary key,
id_prestamista int not null,
id_empresa int not null,
monto decimal(8,0),
fecha date not null,
tasa decimal(5,2),
foreign key (id_prestamista) references prestamistas (id_prestamista),
foreign key (id_empresa) references empresa (id_empresa));

create table suministros (
id_suministro int auto_increment primary key,
id_proveedor int not null,
id_producto int not null,
tipo varchar(30),
precio_unitario decimal(5,0),
monto_total decimal(10,0),
foreign key (id_proveedor) references proveedores (id_proveedor),
foreign key (id_producto) references productos (id_producto));

create table ventas (
id_venta int auto_increment primary key,
id_producto int not null,
id_cliente int not null,
fecha date,
monto decimal(7,2),
foreign key (id_producto) references productos (id_producto),
foreign key (id_cliente) references clientes (id_cliente));

create view vista_prestamos as
select
p.nombre as prestamista,
pr.monto,
pr.tasa,
pr.fecha
from prestamos pr
join prestamistas p on pr.id_prestamista = p.id_prestamista;

create view vista_ventas_totales as
select
c.nombre as cliente,
sum(v.monto) as total_comprado
from ventas v
join clientes c on v.id_cliente = c.id_cliente
group by c.id_cliente, c.nombre;

create view vista_productos_mas_vendidos as
select
p.id_producto,
p.nombre as producto,
count(v.id_venta) as cantidad_ventas,
sum(v.monto) as ingresos_generados
from ventas v
join productos p on v.id_producto = p.id_producto
group by p.id_producto, p.nombre
order by ingresos_generados desc;

create view vista_clientes_recientes as
select distinct
c.id_cliente,
c.nombre,
c.correo,
c.teléfono
from clientes c
join ventas v on c.id_cliente = v.id_cliente
where v.fecha >= date_sub(curdate(), interval 1 month);

create view vista_balance_general as
select
(select sum(v.monto) from ventas v) as total_ingresos_ventas,
(select sum(p.costo) from productos p) as valor_inventario,
(select sum(monto) from prestamos) as total_prestamos,
(
select sum(v.monto) from ventas v)
+ (select sum(p.costo) from productos p)
-(select sum(monto) from prestamos) as balance_general;

delimiter $$

create function fn_total_vendido_producto(p_id_producto int)
returns decimal(10,2)
deterministic
begin
declare total decimal(10,2);

select sum(monto) into total
from ventas
where id_producto = p.id_producto;
return ifnull(total, 0);
end $$
delimiter $$

delimiter $$

create function fn_total_prestamos()
returns decimal(10,2)
deterministic
begin
declare total decimal(10,2);

select sum(monto) into total
from prestamos;

return ifnull(total, 0);
end $$
delimiter ;

delimiter $$

delimiter $$

create procedure sp_registrar_venta(
in p_id_cliente int,
in p_id_producto int,
in p_fecha date,
in p_monto decimal(10,2))

begin
insert into ventas (id_cliente, id_producto, fecha, monto)
values (p_id_cliente, p_id_producto, p_fecha, p_monto);
end $$

delimiter ;

delimiter $$

create procedure sp_total_ventas_cliente(
in p_id_cliente int,
out p_total decimal(10,2))

begin
select sum(monto) into p_total
from ventas
where id_cliente = p_id_cliente;
set p_total = ifnull(p_total, 0);
end $$

delimiter ;

insert into socios (nombre, área, puesto)
values
("Diego Spagnuolo", "Finanzas", "Socio Contador"),
("José Espert", "Administración", "Director General"),
("Fred Machado", "Producción", "Socio Técnico");

insert into clientes (nombre, teléfono, edad, correo)
values
("Roberto Navarro", "094503582", "62", "eldestapeweb@gmail.com"),
("Cristina Pérez", "097894512", "52", "layelacho@gmail.comn"),
("Juan Grabois", "091112638", "48", "trotskyvengaran@outlook.com"),
("Julia Mengolini", "098765432", "41", "futurockandroll@hotmail.com"),
("Jorge Fontevecchia", "097856425", "65", "socialdemocracia@outlook.com");

insert into proveedores (organización, correo, teléfono)
values
("Suizo Uruguaya S.A.", "koimaykariunsolokora@gmail.com", "22003205"),
("Paka Paka S.R.L.", "josephstiglitz@hotmail.com", "22097320"),
("Nacional Nacional S.A.", "elmasgrandedeuruguay@gmail.com", "22005004");

insert into productos (nombre, costo, precio)
values
("Bandeja", 250, 500),
("Tabla", 400, 800),
("Canasto", 500, 1000),
("Maceta", 200, 400),
("Balde", 300, 600);

insert into empleados (nombre, área, puesto)
values
("Ricardo Murphy", "Ventas", "Cajero"),
("Javier Santaolalla", "Producción", "Operario"),
("Luis Suárez", "Administración", "Administrativo"),
("Atilio García", "Depósito", "Encargado de Stock"),
("Juangra Bois", "Ventas", "Vendedor");

insert into prestamistas (nombre, entidad)
values
("Banco República", "Banco estatal"),
("Pronto", "Financiera"),
("Arrancacabezas", "Banco privado");

insert into ventas (id_cliente, id_producto, fecha, monto)
values
(1, 1, "2025-08-04", 1000),
(2, 3, "2025-04-10", 2000),
(5, 4, "2025-09-16", 1200),
(2, 4, "2025-08-30", 400),
(4, 2, "2025-10-04", 800);


insert into empresa (id_empresa, RUT, direccion, rubro, razon_social)
values
(1, 216395620014, "San José 1111", "Plástico", "Revolución de Plástico SAS");

insert into prestamos (id_prestamista, id_empresa, monto, tasa, fecha)
values
(1, 1, 50000, 7.8, "2025-03-22"),
(3, 1, 30000, 9.9, "2025-05-14");

insert into suministros (id_proveedor, id_producto, tipo, precio_unitario, monto_total)
values
(1, 2, "materia prima", 100, 1000),
(2, 3, "reventa", 500, 5000);

alter table empleados
add column id_empresa int,
add foreign key (id_empresa) references empresa (id_empresa);

alter table socios
add column id_empresa int,
add foreign key (id_empresa) references empresa (id_empresa);

delimiter $$

drop function if exists fn_total_vendido_producto; $$

delimiter $$

create function fn_total_vendido_producto (p_id_producto int)
returns decimal (10,2)
deterministic
begin
declare total decimal (10,2);

select sum(monto) into total
from ventas
where id_producto = p_id_producto;

return ifnull (total,0);

end $$

delimiter ;

alter table ventas
add column id_empleado int not null;

update ventas
set id_empleado = 1
where id_empleado is null;

set sql_safe_updates = 0;

update ventas
set id_empleado = 1
where id_empleado = 0;

alter table ventas
add constraint fk_venta_empleado
foreign key (id_empleado) references empleados (id_empleado);

alter table prestamos
add column id_socio int,
add foreign key (id_socio) references socios(id_socio);

alter table productos
add column stock int default 0;

delimiter $$

create trigger tr_actualizar_stock_venta
after insert on ventas
for each row
begin
update productos
set stock = stock - 1
where id_producto = new.id_producto;
end $$

delimiter ;

alter table ventas
add column ganancia decimal (10,2) default 0;

delimiter $$

create trigger tr_calcular_ganancia_venta
before insert on ventas
for each row
begin
declare v_costo decimal (10,2);
declare v_precio decimal (10,2);

select costo, precio into v_costo, v_precio
from productos
where id_producto = new.id_producto;

set new.ganancia = new.monto - v_costo;

end$$

delimiter ;

alter table suministros
add column cantidad int default 1;

alter table ventas
add column cantidad int default 1;

create table compras (
id_compra int auto_increment primary key,
id_proveedor int not null,
fecha date not null,
monto_total decimal(10,2),
id_empleado int,
foreign key (id_proveedor) references proveedores(id_proveedor),
foreign key (id_empleado) references empleados(id_empleado));

create table facturas (
id_factura int auto_increment primary key,
id_venta int not null,
fecha date not null,
total decimal(10,2),
estado varchar(20) default 'pendiente',
foreign key (id_venta) references ventas(id_venta));

create table pagos (
id_pago int auto_increment primary key,
id_factura int,
fecha_pago date,
monto decimal(10,2),
metodo varchar(30),
foreign key (id_factura) references facturas(id_factura));

create table inventario_movimientos (
id_movimiento int auto_increment primary key,
id_producto int not null,
tipo_movimiento enum('entrada','salida') not null,
cantidad int not null,
fecha date not null,
id_origen int null,
comentario varchar(255),
foreign key (id_producto) references productos(id_producto));

delimiter $$

drop trigger if exists tr_actualizar_stock_venta$$
create trigger tr_actualizar_stock_venta
after insert on ventas
for each row
begin
update productos
set stock = stock - new.cantidad
where id_producto = new.id_producto;
insert into inventario_movimientos (id_producto, tipo_movimiento, cantidad, fecha, id_origen, comentario)
values (new.id_producto, 'salida', new.cantidad, new.fecha, new.id_venta, concat('Venta id ', new.id_venta));
end$$

insert into compras (id_proveedor, fecha, monto_total, id_empleado)
values
(1, "2025-01-15", 15000, 2),
(3, "2025-02-21", 12500, 3),
(2, "2025-02-28", 10800,2);

insert into facturas (id_venta, fecha, total, estado)
values
(1, "2025-08-04", 1000, "pagada"),
(2, "2025-04-10", 2000, "pendiente"),
(3, "2025-09-16", 1200, "pendiente"),
(4, "2025-08-30", 400, "paga"),
(5, "2025-10-04", 800, "paga");

insert into pagos (id_factura, fecha_pago, monto, metodo)
values
(1, "2025-08-04", 1000, "transferencia"),
(2, "2025-05-10", 2000, "transferencia"),
(3, "2025-10-16", 1200, "efectivo"),
(4, "2025-08-30", 400, "efectivo"),
(5, "2025-10-04", 800, "débito");

insert into inventario_movimientos (id_producto, tipo_movimiento, cantidad, fecha, comentario)
values
(1, "entrada", 10, "2025-02-20", "compra proveedor id 2"),
(3, "entrada", 5, "2025-3-11", "reposición stock proveedor 1"),
(5, "salida", 3, "2025-2-25", "venta id 2"),
(4, "entrada", 10, "2025-3-14", "compra proveedor id 3"),
(2, "salida", 4, "2025-2-26", "venta id 2");

INSERT INTO inventario_movimientos (id_producto, tipo_movimiento, cantidad, fecha, id_origen, comentario)
VALUES
(1, 'entrada', 50, '2025-01-15', 1, 'Compra de proveedor ID 1'),
(2, 'entrada', 30, '2025-01-20', 2, 'Reposición stock proveedor 2'),
(1, 'salida', 5, '2025-01-22', 3, 'Venta ID 3'),
(2, 'salida', 2, '2025-01-23', 2, 'Venta ID 2');


