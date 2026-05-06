create database vip_users_managementdb;
-- drop database vip_users_managementdb;
use vip_users_managementdb;

create table if not exists users(
	id int primary key auto_increment,
    user_name varchar(255) not null,
    phone varchar(12) not null,
    email varchar(50) not null
);

create table if not exists bookings(
	booking_id int primary key auto_increment,
    user_id int not null,
    revenue decimal(18,2) not null check(revenue > 0),
    status enum('CANCELLED', 'COMPLETED') not null,
    foreign key (user_id) references users(id)
);

create table if not exists hotels(
	hotel_id int primary key auto_increment,
    booking_id int,
    star_rate tinyint  not null check( star_rate >=0 and star_rate <= 5 ),
    foreign key (booking_id) references bookings(booking_id)
);

-- ========== 1. USERS ==========
INSERT INTO users (user_name, phone, email) VALUES
('Nguyễn Văn A', '0912345001', 'a.nguyen@gmail.com'),
('Trần Thị B',   '0912345002', 'b.tran@gmail.com'),
('Lê Văn C',     '0912345003', 'c.le@gmail.com'),
('Phạm Thị D',   '0912345004', 'd.pham@gmail.com'),
('Hoàng Văn E',  '0912345005', 'e.hoang@gmail.com');
-- ========== 2. BOOKINGS ==========
-- A: 5 sao = 55M (HIỂN THỊ), 4 sao = 35M (ẨN), 3 sao = 10M (ẨN), 1 CANCELLED
INSERT INTO bookings (user_id, revenue, status) VALUES
(1, 30000000, 'COMPLETED'),   -- b1:  A, 5 sao
(1, 25000000, 'COMPLETED'),   -- b2:  A, 5 sao
(1, 20000000, 'COMPLETED'),   -- b3:  A, 4 sao
(1, 15000000, 'COMPLETED'),   -- b4:  A, 4 sao
(1, 10000000, 'COMPLETED'),   -- b5:  A, 3 sao
(1,  5000000, 'CANCELLED');   -- b6:  A (bỏ qua)
-- B: 5 sao = 60M (HIỂN THỊ), 3 sao = 55M (HIỂN THỊ)
INSERT INTO bookings (user_id, revenue, status) VALUES
(2, 60000000, 'COMPLETED'),   -- b7:  B, 5 sao
(2, 30000000, 'COMPLETED'),   -- b8:  B, 3 sao
(2, 25000000, 'COMPLETED');   -- b9:  B, 3 sao
-- C: 4 sao = 40M (ẨN - dưới 50M), + revenue âm (-2M) cần lọc
INSERT INTO bookings (user_id, revenue, status) VALUES
(3, 40000000, 'COMPLETED'),   -- b10: C, 4 sao
(3, 2000000, 'COMPLETED');   -- b11: C, 4 sao (dữ liệu rác)
-- D: 5 sao = 51M (HIỂN THỊ - cận biên), chỉ có CANCELLED ở 4 sao
INSERT INTO bookings (user_id, revenue, status) VALUES
(4, 51000000, 'COMPLETED'),   -- b12: D, 5 sao
(4, 30000000, 'CANCELLED');   -- b13: D (bỏ qua)
-- E: 5 sao = 50M (ẨN - bằng đúng ngưỡng, không vượt)
INSERT INTO bookings (user_id, revenue, status) VALUES
(5, 50000000, 'COMPLETED');   -- b14: E, 5 sao
-- ========== 3. HOTELS ==========
INSERT INTO hotels (booking_id, star_rate) VALUES
(1,  5),   -- A
(2,  5),   -- A
(3,  4),   -- A
(4,  4),   -- A
(5,  3),   -- A
(6,  5),   -- A (CANCELLED - không hiển thị)
(7,  5),   -- B
(8,  3),   -- B
(9,  3),   -- B
(10, 4),   -- Cbookings
(11, 4),   -- C
(12, 5),   -- D
(13, 4),   -- D (CANCELLED)
(14, 5);   -- E


select user_name as 'Ten Khach Hang', h.star_rate as'Hang sao', sum(b.revenue) as 'Tong chi tieu' from users u 
inner join bookings b on u.id = b.user_id -- noi bang booking vao bang join lay phan trung nhau
inner join hotels h on b.booking_id = h.booking_id -- noi bang hotels va 2 bang tren
where b.status ='COMPLETED' -- kiem tra xem status co completed hay khong neu completed moi lay khong thi k lay
group by user_id, user_name, h.star_rate -- toi se group by user_name va star_rate de dang bao 1 khach hang co the xuat hien 2 chi tieu o 2 khach san co so sao khac nhau va neu co 2 khach hang cung then thi toi se dung u.id de group by the id nua de tranh gop revenue cua 2 ng do chung 1 dong
having sum(b.revenue) > 50000000 -- loc gia tri sau khi gop bang
order by h.star_rate desc, sum(b.revenue) desc; -- sap xep bang theo thu tu