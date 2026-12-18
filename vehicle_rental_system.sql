create schema vehicle_rental_system;

use vehicle_rental_system;

create table Car_Brands (
brand_id int auto_increment primary key ,
brand_name VARCHAR(50) not null unique 
);

create table Car_Categories (
category_id int auto_increment primary key ,
category_name VARCHAR(50) not null unique 
);

create table customers (
customer_id int auto_increment primary key ,
first_name VARCHAR(50) not null ,
last_name VARCHAR(50) not null ,
email VARCHAR(50) not null unique ,
phone_number VARCHAR(20) ,
driving_license_number VARCHAR(50) not null unique ,
address VARCHAR(255)
)

create table Employees (
employee_id int auto_increment primary key ,
first_name VARCHAR(50) not null ,
last_name VARCHAR(50) not null ,
email VARCHAR(100) not null unique ,
phone_number VARCHAR(20) ,
employee_role VARCHAR(50) not null
)

create table Cars (
car_id int auto_increment primary key ,
brand_id int not null ,
category_id int not null ,
registration_number VARCHAR(20) not null unique ,
model VARCHAR(50) not null ,
colour VARCHAR(50) ,
price_per_day DECIMAL(10,2) not null ,
availability_status VARCHAR(20) default 'Available',
foreign key (brand_id) references Car_Brands (brand_id) ,
foreign key (category_id) references Car_Categories (category_id)
)

create table Bookings (
booking_id int auto_increment primary key , 
customer_id int not null ,
car_id int not null ,
booking_date DATETIME not null default current_timestamp ,
booking_status VARCHAR(20) default 'Pending' ,
foreign key (customer_id) references Customers (customer_id) ,
foreign key ( car_id) references Cars (car_id)
)

create table Rentals (
rental_id int auto_increment primary key ,
booking_id int not null unique ,
employee_id int not null ,
pickup_date DATETIME not null ,
return_date DATETIME not null ,
rental_status VARCHAR(20) default 'Active' ,
total_cost DECIMAL(10,2) not null ,
foreign key (booking_id) references Bookings (booking_id) ,
foreign key (employee_id) references Employees (employee_id) 
)

create table Payments (
payment_id int auto_increment primary key ,
rental_id int not null ,
payment_date DATETIME not null default current_timestamp ,
total_amount DECIMAL(10,2) not null ,
payment_status VARCHAR(20) default 'Pending' ,
foreign key (rental_id) references Rentals (rental_id)
)

-- A query to display all available cars  
select c.car_id, c.brand_id, c.model, c.category_id, c.colour, c.price_per_day, c.availability_status
from Cars c
join car_brands cb on c.brand_id = cb.brand_id 
join car_categories cc on c.category_id = cc.category_id 
where c.availability_status = 'Available';

-- A Query to display all bookings with customer and car details
select b.booking_id,CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
c.phone_number, ca.registration_number, cb.brand_name, ca.model, b.booking_date, b.booking_status
from Bookings b
inner join Customers c ON b.customer_id = c.customer_id
inner join Cars ca ON b.car_id = ca.car_id
inner join Car_Brands cb ON ca.brand_id = cb.brand_id
order by b.booking_date DESC;


-- A Query to display all customers 
select c.customer_id,CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
c.email, b.booking_id, b.booking_date, b.booking_status
from customers c 
left join bookings b on c.customer_id = b.customer_id 
order by c.customer_id ;

-- A Query to display all car categories
select cc.category_id, cc.category_name, c.car_id,c.model, c.registration_number, c.availability_status
from cars c 
right join car_categories cc on c.category_id = cc.category_id 
order by cc.category_name;

-- A query to display all active rentals
select r.rental_id, b.booking_id,CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
 ca.registration_number, ca.model, r.pickup_date, r.return_date, r.total_cost, r.rental_status
 from rentals r 
 inner join bookings b on r.booking_id = b.booking_id 
 inner join customers c on b.customer_id = c.customer_id 
 inner join cars ca on b.car_id = ca.car_id  
 where r.rental_status = 'Active';

-- A Query to Display customeres and their total number of bookings 
select  c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
c.email,COUNT(b.booking_id) AS total_bookings
from customers c 
left join bookings b on c.customer_id = b.customer_id
group by  c.customer_id, c.first_name, c.last_name, c.email
order by total_bookings desc; 

-- A Query to find overdue rentals
select r.rental_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
ca.registration_number, ca.model,
r.return_date, DATEDIFF(CURDATE(), DATE(r.return_date)) AS days_overdue
from rentals r 
inner join bookings b on r.booking_id = b.booking_id
inner join customers c on b.customer_id = c.customer_id 
inner join Cars ca on b.car_id = ca.car_id 
where r.return_date < NOW()
and r.rental_status = 'Active';

-- A Query to calculate total revenue
select SUM(total_amount) as total_revenue
from payments p
where payment_status = 'Paid';

-- A Query to display outstanding customer payments
select  p.payment_id, r.rental_id,
CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
p.total_amount,p.payment_status,p.payment_date
from  payments p 
inner join rentals r on p.rental_id = r.rental_id 
inner join bookings b on r.booking_id = b.booking_id 
inner join customers c on b.customer_id = c.customer_id 
where p.payment_status in ('Pending', 'Failed');


use vehicle_rental_system;
-- Procedures

-- Registering new customers

DELIMITER //

CREATE PROCEDURE AddCustomer(
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(50),
    IN p_phone_number VARCHAR(20),
    IN p_license_number VARCHAR(50),
    IN p_address VARCHAR(255)
)
BEGIN
    INSERT INTO Customers (
        first_name,
        last_name,
        email,
        phone_number,
        driving_license_number,
        address
    )
    VALUES (
        p_first_name,
        p_last_name,
        p_email,
        p_phone_number,
        p_license_number,
        p_address
    );
END //

DELIMITER ;


-- Searching for available cars to rent out

DELIMITER //

create procedure  SearchAvailableCars(
    in p_category_id int 
)
begin 
    select
        c.car_id,
        cb.brand_name,
        c.model,
        cc.category_name,
        c.colour,
        c.price_per_day
    from Cars c
    join Car_Brands cb on c.brand_id = cb.brand_id
    join Car_Categories cc on c.category_id = cc.category_id
    where c.availability_status = 'Available'
      and (p_category_id is null
           or c.category_id = p_category_id);
end  //

DELIMITER ;

-- Create a booking

DELIMITER //

create procedure  CreateBooking(
    in p_customer_id int,
    in p_car_id int 
)
begin 
    declare v_car_Status VARCHAR(20) default null;
    declare v_customer_Exists int default 0;

    declare exit  HANDLER for  sqlexception 
    begin 
        rollback;
        resignal;
    end;

    start transaction;

    -- Check customer
    select COUNT(*)
    into v_customer_Exists
    from Customers
    where customer_id = p_customer_ID;

    if v_customer_Exists = 0 then 
        signal  sqlstate '45000'
        set MESSAGE_TEXT = 'Customer does not exist';
    end if;

    -- Check car and lock its row
    begin 
        declare continue handler for not found
            set v_car_status = null;

        select availability_status
        into v_car_status 
        from cars
        where car_id = p_car_id
        limit 1
        for update;
    end;

    if v_car_status is null then
        signal sqlstate '45000'
        set message_text = 'Car does not exist';
    end if;

    if v_car_status <> 'Available' then
        signal sqlstate '45000'
        set message_text = 'Car is not available';
    end if;

    -- Insert booking
insert into bookings (customer_id, car_id, booking_status)
values (
        p_customer_id,
        p_car_id,
        'Pending'
    );

    -- update car status
    update cars
    set availability_status = 'Booked'
    where car_id = p_car_id;

    commit;
end //

DELIMITER ;

-- Creating a Rental
DELIMITER //

create procedure startrental(
    in p_booking_id int,
    in p_employee_id int,
    in p_pickup_date datetime,
    in p_return_date datetime,
    in p_total_cost decimal(10,2)
)
begin
    declare v_booking_status VARCHAR(20);

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    if p_pickup_date >= p_return_date then
        signal sqlstate '45000'
        set message_text = 'Return date must be after pickup date';
    end if;

    if p_total_cost < 0 then
        signal sqlstate '45000'
        set message_text = 'Rental cost cannot be negative';
    end if;

    if not exists (
        select 1
        from employees
        where employee_id = p_employee_id
    ) then
        signal sqlstate '45000'
        set message_text = 'Employee does not exist';
    end if;

    select booking_status
    into v_booking_status
    from Bookings
    where booking_id = p_booking_id
    for update;

    if v_booking_status <> 'Pending' then
        signal sqlstate '45000'
        set message_text = 'Booking is not pending';
    end if;

    insert into rentals (
        booking_id,
        employee_id,
        pickup_date,
        return_date,
        rental_status,
        total_cost
    )
    values (
        p_booking_id,
        p_employee_id,
        p_pickup_date,
        p_return_date,
        'Active',
        p_total_cost
    );

    update bookings
    set booking_status = 'Confirmed'
    where booking_id = p_booking_id;

    update cars
    set availability_status = 'Rented'
    where car_id = (
        select car_id
        from bookings
        where booking_id = p_booking_id
    );

    commit;
end //

DELIMITER ;

-- Complete a Rental

DELIMITER //

create procedure completerental(
    in p_rental_id int
)
begin
    declare v_car_id int;
    declare v_status VARCHAR(20);

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    select
        b.car_id,
        r.rental_status
    into
        v_car_id,
        v_status
    from Rentals r
    join Bookings b
        on r.booking_id = b.booking_id
    where r.rental_id = p_rental_id
    for update;

    if v_status <> 'Active' then
        signal sqlstate '45000'
        set Message_text = 'Rental is not active';
    end if;

    update rentals
    set rental_status = 'Completed'
    where rental_id = p_rental_id;

    update cars
    set availability_status = 'Available'
    where car_id = v_car_id;

    commit;
end //

DELIMITER ;

-- Cancel a Booking

DELIMITER //

create procedure cancelbooking(
    in p_booking_id int
)
begin
    declare v_car_id int;
    declare v_status VARCHAR(20);

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    if not exists (
        select 1
        from bookings
        where booking_id = p_booking_id
    ) then
        signal sqlstate '45000'
        set message_text = 'Booking does not exist';
    end if;

    select car_id, booking_status
    into v_car_id, v_status
    from bookings
    where booking_id = p_booking_id
    for update;

    if v_status <> 'Pending' then
        signal sqlstate '45000'
        set message_text = 'Only pending bookings can be cancelled';
    end if;

    update Bookings
    set booking_status = 'Cancelled'
    where booking_id = p_booking_id;

    update Cars
    set availability_status = 'Available'
    where car_id = v_car_id;

    commit;
end //

DELIMITER ;

-- Record a Payment

DELIMITER //

create procedure recordpayment(
    in p_rental_id int,
    in p_amount DECIMAL(10,2),
    in p_status VARCHAR(20)
)
begin 
    if not exists (
        select 1
        from rentals
        where rental_id = p_rental_id
    ) then
        signal sqlstate '45000'
        set message_text = 'Rental does not exist';
    end if;

    if p_amount <= 0 then
        signal sqlstate '45000'
        set message_text = 'Payment amount must be greater than zero';
    end if;

    if p_status not in ('pending', 'paid', 'failed') then
        signal sqlstate '45000'
        set message_text = 'Invalid payment status';
    end if;

    insert into payments (
        rental_id,
        total_amount,
        payment_status
    )
    values (
        p_rental_id,
        p_amount,
        p_status
    );
end //

DELIMITER ;


show procedure status 
where db = 'vehicle_rental_system';
-- all procedures have been succesfully created

--Creating substantial triggers


-- preventing invalid payments

create trigger BeforePaymentInsert

before insert on Payments

for each row 
begin
	if new.total_amount <= 0 then
	signal sqlstate '45000'
	set MESSAGE_TEXT = 'Payment amount must be greater than 0';
    end if;

end;


-- tests for my procedures 


-- Adding a customer

call AddCustomer(
    'Ezra',
    'Miller',
    'ezra.miller@example.com',
    '+49 151 23456789',
    'DL123456',
    'Berlin, Germany'
);

select *
from customers
where email = 'ezra.miller@example.com';


-- searching for available cars

call SearchAvailableCars(null);


-- creating a booking 

call CreateBooking(31, 4);

-- check whether booking was done

select *
from bookings
where customer_id = 31
order by booking_id desc;

-- create a rental 

call StartRental(
    49,
    3,
    '2026-12-26 09:00:00',
    '2026-12-31 09:00:00',
    380.00
);


select *
from rentals
where booking_id = 49;

-- Complete rental

call CompleteRental(36);

-- Record Payment

call RecordPayment(36, 380.00, 'Paid');




































