create table customers (
	id serial primary key,
	name varchar(50) not null,
	credit_limit numeric(10,2) not null check (credit_limit >= 0)
);

create table orders (
	id serial primary key,
	customer_id int not null references customers(id),
	order_amount numeric(10,2) not null check (order_amount >= 0)
);

create or replace function check_credit_limit()
returns trigger
as $$
declare 
	customer_credit_limit numeric(10,2);
	total_order_amount numeric(10,2);
begin
	select credit_limit
	into customer_credit_limit
	from customers
	where id = new.customer_id;

	select coalesce(sum(order_amount), 0)
	into total_order_amount
	from orders
	where customer_id = new.customer_id;

	if total_order_amount + new.order_amount > customer_credit_limit then
		raise exception 'Giá trị đơn hàng vượt quá hạn mức';
	end if;

	return new;
end;
$$ language plpgsql;

create or replace trigger trg_check_credit
before insert 
on orders
for each row
execute function check_credit_limit();

insert into customers (name, credit_limit)
values
('Nguyen Van A', 10000000),
('Tran Thi B', 5000000),
('Le Van C', 15000000),
('Pham Thi D', 8000000),
('Hoang Van E', 12000000);

insert into orders (customer_id, order_amount)
values (1, 3000000);

insert into orders (customer_id, order_amount)
values (1, 4000000);

insert into orders (customer_id, order_amount)
values (1, 5000000);

select
	customer_id,
	sum(order_amount) as total_order_amount
from orders
group by customer_id;

insert into orders (customer_id, order_amount)
values (2, 2000000);

insert into orders (customer_id, order_amount)
values (2, 2500000);

insert into orders (customer_id, order_amount)
values (2, 1000000);

select
	customer_id,
	sum(order_amount) as total_order_amount
from orders
group by customer_id;
