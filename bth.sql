create database cntt8_session12;
use cntt8_session12;
create table guests (
    guest_id int primary key,
    full_name varchar(100) not null,
    email varchar(100) unique not null,
    phone varchar(15) not null,
    loyalty_points int default 0,
    check (loyalty_points >= 0)
);
create table guest_profiles (
    profile_id int primary key,
    guest_id int unique,
    address varchar(255) not null,
    birthday date not null,
    national_id varchar(20) unique not null,
    foreign key (guest_id) references guests(guest_id)
);
create table rooms (
    room_id int primary key,
    room_name varchar(100) not null,
    room_type enum('standard','deluxe','suite') not null,
    price_per_night decimal(12,2) not null,
    room_status enum('available','occupied','maintenance') not null,
    check(price_per_night > 0)
);
create table bookings (
    booking_id int primary key,
    guest_id int not null,
    room_id int not null,
    check_in_date datetime not null,
    check_out_date datetime not null,
    total_charge decimal(15,2),
    booking_status enum('pending','completed','cancelled') not null,
    created_at datetime default current_timestamp,
    foreign key (guest_id) references guests(guest_id),
    foreign key (room_id) references rooms(room_id)
);
create table room_log (
    log_id int primary key,
    room_id int not null,
    action_type enum('check-in','check-out','maintenance','cancelled') not null,
    change_note varchar(255),
    logged_at datetime not null,
    foreign key (room_id) references rooms(room_id)
);
insert into guests
values
(1,'nguyen van a','anv@gmail.com','901234567',150),
(2,'tran thi b','btt@gmail.com','912345678',500),
(3,'le van c','cle@yahoo.com','922334455',0),
(4,'pham minh d','dpham@hotmail.com','933445566',1000),
(5,'hoang anh e','ehoang@gmail.com','944556677',20);

insert into guest_profiles
values
(101,1,'123 le loi, q1, hcm','1990-05-15','1234'),
(102,2,'456 nguyen hue, q1, hcm','1985-10-20','2345'),
(103,3,'789 phan chu trinh, da nang','1995-12-01','3456'),
(104,4,'101 hoang hoa tham, ha noi','1988-03-25','4567'),
(105,5,'202 tran hung dao, can tho','2000-07-10','5678');

insert into rooms
values
(1,'room 101','standard',10000000,'available'),
(2,'room 202','deluxe',5000000,'occupied'),
(3,'room 303','suite',50000000,'available'),
(4,'room 104','standard',1000000,'occupied'),
(5,'room 205','deluxe',20000000,'maintenance');

insert into bookings
(booking_id,guest_id,room_id,check_in_date,check_out_date,total_charge,booking_status)
values
(1001,1,2,'2023-11-15 10:30:00','2023-11-18 12:00:00',35500000,'completed'),
(1002,2,3,'2023-12-01 14:20:00','2023-12-04 12:00:00',28000000,'completed'),
(1003,1,1,'2024-01-10 09:15:00','2024-01-11 12:00:00',500000,'pending'),
(1004,3,4,'2023-05-20 16:45:00','2023-05-22 12:00:00',7000000,'cancelled'),
(1005,4,5,'2024-01-18 11:00:00','2024-01-20 12:00:00',1200000,'completed');

insert into room_log
values
(1,1,'check-in','guest checked in','2023-10-01 09:00:00'),
(2,1,'check-out','guest checked out','2023-11-15 12:00:00'),
(3,4,'maintenance','room reported as damaged','2023-11-20 10:30:00'),
(4,2,'check-in','new guest arrival','2023-11-25 14:00:00'),
(5,3,'maintenance','schedule maintenance','2023-12-01 08:00:00');
update guests
set loyalty_points = loyalty_points + 200
where email like '%@gmail.com';

delete from room_log
where logged_at < '2023-11-10';

select room_name,price_per_night,room_status
from rooms
where price_per_night > 1000000
or room_status = 'maintenance'
or room_type = 'suite';

select full_name,email
from guests
where email like '%@gmail.com'
and loyalty_points between 50 and 300;

select *
from bookings
order by total_charge desc
limit 3 offset 1;

select g.full_name,gp.national_id,b.booking_id,b.check_in_date,b.total_charge
from bookings b
inner join guests g on b.guest_id = g.guest_id
inner join guest_profiles gp on gp.guest_id = g.guest_id;

select g.guest_id,g.full_name,sum(b.total_charge) as total_spending
from guests g
inner join bookings b on g.guest_id = b.guest_id
where b.booking_status = 'completed'
group by g.guest_id,g.full_name
having sum(b.total_charge) > 20000000;

select *
from rooms
where price_per_night =
(
    select max(r.price_per_night)
    from rooms r
    inner join bookings b on r.room_id = b.room_id
    where b.booking_status = 'completed'
);

create index idx_booking_status_date
on bookings(
    booking_status,
    created_at
);

create view vw_guest_booking_stats as
select
    g.full_name as guest_name,
    count(b.booking_id) as total_bookings,
    ifnull(sum(b.total_charge),0) as total_paid
from guests g
left join bookings b
    on g.guest_id = b.guest_id
    and b.booking_status <> 'cancelled'
group by g.guest_id,g.full_name;

select *
from vw_guest_booking_stats;

delimiter //
create procedure sp_get_all_rooms()
begin
    select *
    from rooms;
end //
call sp_get_all_rooms();

create procedure sp_get_room_by_id
(
    in p_room_id int
)
begin
    select *
    from rooms
    where room_id = p_room_id;
end //
call sp_get_room_by_id(1);

create procedure sp_insert_room
(
    in p_room_id int,
    in p_room_name varchar(100),
    in p_room_type varchar(50),
    in p_price decimal(12,2),
    in p_status varchar(50)
)
begin
    insert into rooms(room_id,room_name,room_type,price_per_night,room_status)
    values(p_room_id,p_room_name,p_room_type,p_price,p_status);
end //
call sp_insert_room(6,'room 606','suite',15000000,'available');

create procedure sp_update_room
(
    in p_room_id int,
    in p_room_name varchar(100),
    in p_room_type varchar(50),
    in p_price decimal(12,2),
    in p_status varchar(50)
)
begin
    update rooms
    set
        room_name = p_room_name,
        room_type = p_room_type,
        price_per_night = p_price,
        room_status = p_status
    where room_id = p_room_id;
end //
call sp_update_room(1,'vip room 101','deluxe',25000000,'occupied');

create procedure sp_delete_room(in p_room_id int)
begin
    declare room_booking_count int;
    select count(*)
    into room_booking_count
    from bookings
    where room_id = p_room_id;
    if room_booking_count > 0 then
        select 'khong the xoa phong da co booking' as message;
    else
        delete from rooms
        where room_id = p_room_id;
        select 'xoa phong thanh cong' as message;
    end if;
end //
call sp_delete_room(5);

create procedure sp_get_room_status(in p_room_id int)
begin
    declare v_status varchar(50);
    select room_status
    into v_status
    from rooms
    where room_id = p_room_id;
    if v_status = 'available' then
        select 'phong trong' as message;
    elseif v_status = 'occupied' then
        select 'dang co khach' as message;
    elseif v_status = 'maintenance' then
        select 'bao tri' as message;
    else
        select 'khong tim thay phong' as message;
    end if;
end //
call sp_get_room_status(1);

create procedure sp_cancel_booking
(in p_booking_id int)
begin
    declare v_room_id int;
    declare v_log_id int;
    start transaction;
    select room_id
    into v_room_id
    from bookings
    where booking_id = p_booking_id;

    select ifnull(max(log_id),0) + 1
    into v_log_id
    from room_log;

    update bookings
    set booking_status = 'cancelled'
    where booking_id = p_booking_id;

    update rooms
    set room_status = 'available'
    where room_id = v_room_id;

    insert into room_log(log_id,room_id,action_type,change_note,logged_at)
    values(v_log_id,v_room_id,'cancelled','booking cancelled',now());
    commit;
end //
delimiter ;

call sp_cancel_booking(1003);
