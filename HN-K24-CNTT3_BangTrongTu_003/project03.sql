create database project;
use project;

create table Customers(
	customer_id int primary key auto_increment,
    customer_name varchar(255) not null,
    customer_email varchar(255) not null unique,
    customer_phone varchar(11) not null unique,
    customer_point int check(customer_point >= 0) default(0)
);
-- drop table Customers;
-- drop table CustomerDetail;
-- drop table Bookings;
-- drop table Rooms;
-- drop table RoomDetail;

create table CustomerDetail(
	customer_detail_id int primary key auto_increment,
    customer_id int not null,
    address varchar(255) not null,
    birth date not null,
    identifi char(12) not null unique,
    
    foreign key (customer_id) references Customers(customer_id)
);

create table Rooms(
	room_id int primary key auto_increment,
    room_name varchar(100) not null,
    room_level enum('Standard', 'Deluxe', 'Suite') not null,
    price int check(price >= 0) not null,
    room_status enum('Available', 'Occupied', 'Maintenance') not null
);

create table Bookings(
	booking_id int primary key auto_increment,
    customer_id int not null,
    check_in date not null,
    check_out date not null,
    total_spent decimal(10,2) not null,
    booking_status enum('Pending', 'Completed', 'Cancelled'),
    
    foreign key (customer_id) references Customers(customer_id)
);

create table RoomDetail(
	room_detail_id int primary key auto_increment,
    room_id int not null,
    action_type enum('Check-in', 'Check-out', 'Maintenance', 'Cancelled'),
    change_note varchar(255),
    time_check datetime not null,
    
    foreign key (room_id) references Rooms(room_id)
);

-- Thêm dữ liệu
insert into Customers(customer_name, customer_email, customer_phone, customer_point)
values
	('Nguyen Van A', 'anv@gmail.com', '901234567', 150),
    ('Tran Thi B', 'btt@gmail.com', '912345678', 500),
    ('Le Van C', 'cle@yahoo.com', '922334455', 1),
    ('Pham Minh D',	'dpham@hotmail.com', '933445566', 1000),
    ('Hoang Anh E',	'ehoang@gmail.com',	'944556677', 20);
    
insert into CustomerDetail(customer_id, address, birth, identifi)
values
	(1, '123 Le Loi, Q1, HCM', '1990-05-15', 12345),
    (2,	'456 Nguyen Hue, Q1, HCM',	'1985-10-20',	23456),
    (3,	'789 Phan Chu Trinh, Da Nang',	'1995-12-1',	34567),
    (4,	'101 Hoang Hoa Tham, Ha Noi',	'1988-3-25',	45678),
    (5,	'202 Tran Hung Dao, Can Tho',	'2000-7-10',	56789);
    
insert into Rooms(room_name, room_level, price, room_status)
values
	('Room 101',	'Standard',	10,	'Available'),
    ('Room 202',	'Deluxe',	5,	'Occupied'),
    ('Room 303',	'Suite',	50,	'Available'),
    ('Room 104',	'Standard',	0,	'Occupied'),
    ('Room 205',	'Deluxe',	20,	'Maintenance');
    
insert into Bookings(customer_id, check_in, check_out, total_spent, booking_status)
values
	(1,	'2023-11-15 10:30',	'2023-11-18 12:00',	35500000,	'Completed'),
    (2,	'2023-1-12 14:20',	'2023-12-4 12:00',	28000000,	'Completed'),
    (1,	'2024-10-1 9:15',	'2024-1-11 12:00',	500000,	'Pending'),
    (3,	'2023-5-20 16:45',	'2023-5-22 12:00',	7000000,	'Cancelled'),
    (4,	'2024-1-18 11:00',	'2024-1-24 12:00',	1200000,	'Completed');
    
insert into RoomDetail(room_id, action_type, change_note, time_check)
values
	(1,	'Check-in',	'Guest Checked-in',	'2023-10-1 8:00'),
    (1,	'Check-out',	'Guest Checked-out',	'2023-11-15 10:35'),
    (4,	'Maintenance',	'Room reported as damaged',	'2023-11-20 15:00'),
    (2,	'Check-in',	'New guest arrival',	'2023-11-25 9:00'),
    (3,	'Maintenance',	'Schedule maintenance',	'2023-12-1 13:00');

-- 1.   - Viết câu lệnh UPDATE cộng 200 điểm tích lũy cho các khách hàng có email là đuôi '@gmail.com'
update Customers
set customer_point = customer_point + 200
where customer_email like '%@gmail.com';

-- 2.   - Viết câu lệnh DELETE xóa các bản ghi trong Room_Log có logged_at trước ngày 10/11/2023.
delete from RoomDetail
where time_check < '2023-11-10';

-- Phần 2 câu 1. Lấy danh sách phòng (room_name, price_per_night, room_status) có giá thuê > 1.000.000 
-- hoặc room_status = 'Maintenance' hoặc room_type = 'Suite'.
select room_name, price, room_status
from Rooms
where price > 1000000 or room_status = 'Maintenance' or room_level = 'Suite';

/*
Phần 2 câu 2. Lấy thông tin khách (full_name, email) có email thuộc domain '@gmail.com' và loyalty_points nằm trong khoảng từ 50 đến 300.
*/
select customer_name, customer_email
from Customers
where customer_email like '%a@gmail.com' and customer_point between 50 and 300;

-- Phần 2 câu 3. Hiển thị 3 booking có total_charge cao nhất, sắp xếp giảm dần, và bỏ qua booking cao nhất (chỉ lấy từ booking thứ 2 → thứ 4). Yêu cầu 
-- dùng LIMIT + OFFSET
select customer_id, check_in, check_out, total_spent, booking_status
from Bookings
order by total_spent desc
limit 3 offset 1;

/*
Phần 4 câu 1. - Tạo Composite Index tên idx_booking_status_date trên bảng Bookings gồm 2 cột:
  - booking_status
  - created_at
*/
create index idx_booking_status_date on Bookings(booking_status, check_in);

/*
Phần 3 câu 1. - Viết câu lệnh truy vấn lấy ra các thông tin lịch đặt phòng gồm :
  - full_name
  - national_id
  - booking_id
  - check_in_date
  - total_charge
*/
select 
	c.customer_name,
    cd.identifi,
    b.booking_id,
    b.check_in,
    b.total_spent
from Customers as c join Bookings as b on c.customer_id = b.customer_id
						join CustomerDetail as cd on c.customer_id = cd.customer_id
group by c.customer_name,
    cd.identifi,
    b.booking_id,
    b.check_in,
    b.total_spent;
    
/*
Phần 4 câu 2. - Tạo View vw_guest_booking_stats hiển thị:
  - Guest Name
  - Tổng số booking đã đặt
  - Tổng số tiền đã thanh toán (chỉ lấy booking không bị hủy)
*/
create or replace view vw_guest_booking_stats as
select
	c.customer_name,
    count(b.booking_id) as was_booking,
    b.total_spent
from Customers as c join Bookings as b on c.customer_id = b.customer_id
group by c.customer_name, b.total_spent;

/*
Phần 3 câu 2: Tính tổng số tiền thanh toán của mỗi khách. Chỉ hiển thị các khách có tổng chi tiêu của 
booking đã hoàn thành > 20.000.000 VNĐ.
*/
select customer_id, check_in, check_out, total_spent, booking_status
from Bookings
where booking_status = 'Completed'
group by customer_id, check_in, check_out, total_spent, booking_status
having sum(total_spent) > 20000000;

/*
Phần 3 câu 3: Tìm thông tin phòng có price_per_night cao nhất trong danh sách các phòng đã từng xuất hiện trong booking thành công.
*/
select customer_id, check_in, check_out, total_spent, booking_status
from Bookings
where booking_status = 'Completed'
order by total_spent desc
limit 1;

/*
Phần 6 câu 1: - Câu 1 (10đ): Viết Procedure sp_get_room_status nhận vào room_id. Trả về message:
  - 'Phòng trống' nếu room_status = 'Available'
  - 'Đang có khách' nếu room_status = 'Occupied'
  - 'Bảo trì' nếu room_status = 'Maintenance'
*/
/*
DELIMITER $$
create procedure sp_get_room_status(
	IN room_id_in
)
begin
	if
end $$
DELIMITER ;
*/