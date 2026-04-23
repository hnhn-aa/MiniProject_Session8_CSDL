create database salesmanagement;
use salesmanagement;

create table category (
    categoryid int primary key auto_increment,
    categoryname varchar(50) not null unique
);

create table customer (
    customerid int primary key auto_increment,
    fullname varchar(100) not null,
    email varchar(100) unique,
    gender bit,
    birthdate date
);

create table product (
    productid int primary key auto_increment,
    productname varchar(100) not null,
    price decimal(10, 2) not null,
    categoryid int,
    foreign key (categoryid) references category(categoryid)
);

create table `order` (
    orderid int primary key auto_increment,
    customerid int,
    orderdate datetime default current_timestamp,
    foreign key (customerid) references customer(customerid)
);

create table order_detail (
    orderid int,
    productid int,
    quantity int not null,
    unitprice decimal(10, 2) not null,
    primary key (orderid, productid),
    foreign key (orderid) references `order`(orderid),
    foreign key (productid) references product(productid)
);

insert into category (categoryname) values 
('điện tử'), 
('gia dụng'), 
('thời trang'),
('sách');

insert into customer (fullname, email, gender, birthdate) values 
('nguyễn văn a', 'a@gmail.com', 1, '2000-05-15'),
('trần thị b', 'b@gmail.com', 0, '1995-10-20'),
('lê văn c', 'c@gmail.com', 1, '1998-01-05');

insert into product (productname, price, categoryid) values 
('laptop', 15000000, 1),
('điện thoại', 20000000, 1), -- tạo danh mục điện tử có >= 2 sp
('bàn ủi', 500000, 2),
('máy giặt', 12000000, 2),
('sách lập trình', 200000, 4);

insert into `order` (customerid, orderdate) values 
(1, '2026-04-20 10:00:00'),
(2, '2026-04-21 11:00:00');

insert into order_detail (orderid, productid, quantity, unitprice) values 
(1, 1, 1, 15000000),
(2, 2, 1, 20000000),
(2, 4, 1, 12000000);

-- cập nhật giá sản phẩm
update product 
set price = 14500000 
where productid = 1;

-- cập nhật email khách hàng
update customer 
set email = 'new_a@gmail.com' 
where customerid = 1;

-- xóa chi tiết đơn hàng
delete from order_detail 
where orderid = 1 and productid = 1;

select fullname, email, 
case 
	when gender = 1 then 'nam' 
    else 'nữ' 
    end as gioitinh 
from customer;

select fullname, (year(now()) - year(birthdate)) as age 
from customer 
order by age asc 
limit 3;

select o.orderid, c.fullname 
from `order` o 
inner join customer c 
on o.customerid = c.customerid;

select c.categoryname, count(p.productid) as sl_sanpham 
from category c 
join product p 
on c.categoryid = p.categoryid 
group by c.categoryid 
having sl_sanpham >= 2;

select productname, price 
from product 
where price > (
	select avg(price) 
    from product
);

select fullname 
from customer 
where customerid not in (
	select distinct customerid 
	from `order`
);

select categoryid, sum(quantity * unitprice) as totalrevenue 
from order_detail od 
join product p 
on od.productid = p.productid 
group by p.categoryid 
having totalrevenue > (
	select sum(quantity * unitprice) * 1.2 / count(distinct orderid) 
	from order_detail
);

select p1.productname, p1.price, p1.categoryid 
from product p1 
where p1.price = (
	select max(p2.price) 
    from product p2 
    where p2.categoryid = p1.categoryid
);

select distinct c.fullname 
from customer c 
where c.customerid 
in (
	select o.customerid 
    from `order` o 
    where o.orderid in (
		select od.orderid 
        from order_detail od 
        where od.productid in (
			select p.productid 
            from product p 
            where p.categoryid = (
				select cat.categoryid 
                from category cat 
                where cat.categoryname = 'điện tử'
			)
		)
	)
);