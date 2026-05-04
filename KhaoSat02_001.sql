create database KhaoSat;
use KhaoSat;

create table books (
bookId varchar(5) primary key not null, -- Mã sách
title varchar(150) not null unique, -- Tên sách
author varchar(100) not null, -- Tác giả
category varchar(50) not null, -- Thể loại
price decimal(10,2) not null, -- Giá sách
status varchar(20) not null -- 'Available', 'Borrowed', 'Lost'
);

create table members (
memberId varchar(5) primary key not null, -- Mã độc giả
fullName varchar(100) not null, -- Họ và tên
email varchar(100) not null unique,
phone varchar(15) not null, -- Số điện thoại
membershipType varchar(50) not null -- 'Student', 'Teacher', 'Guest'
);

create table loans (
loanId int primary key not null auto_increment,
bookId varchar(5) not null,
memberId varchar(5) not null,
loanDate date not null, -- Ngày mượn
returnDate date, -- Ngày trả thực tế
foreign key (bookId) references books(bookId),
foreign key (memberId) references members(memberId)
);

create table fines (
fineId int primary key not null auto_increment,
loanId int not null,
fineAmount decimal(10,2) not null, -- Số tiền phạt
fineReason varchar(255) not null, -- Lý do (Quá hạn, Hỏng sách...)
foreign key (loanId) references loans(loanId)
);

-- 1. Thêm ràng buộc cho cột price: giá sách phải lớn hơn 0.
alter table books
add constraint priceCheck check (price > 0);

-- 2. Thiết lập giá trị mặc định cho cột status trong bảng Books là 'Available'.
alter table books
alter column status set default 'Available';

-- 3. Thêm cột published_year (INT) vào bảng Books.
alter table books
add column publishedYear int;

-- Chèn dữ liệu
insert into books(bookId, title, author, category, price, status, publishedYear) values
('B01', 'Đất rừng phương Nam', 'Đoàn Giỏi', 'Tiểu thuyết', 120000.00, 'Available', 2020),
('B02', 'Lập trình Python', 'Nguyễn Anh', 'Công nghệ', 250000.00, 'Borrowed', 2022),
('B03', 'Kỹ thuật lập trình C', 'Lê Nam', 'Công nghệ', 180000.00, 'Available', 2021),
('B04', 'Số đỏ', 'Vũ Trọng Phụng', 'Tiểu thuyết', 85000.00, 'Borrowed', 2019),
('B05', 'Tư duy logic', 'Phạm Minh', 'Kỹ năng', 150000.00, 'Available', 2023);

insert into members(memberId, fullName, email, phone, membershipType) values
('M01', 'Trần Văn An', 'an.tv@gmail.com', '0912345678', 'Student'),
('M02', 'Nguyễn Thị Bình', 'binh.nt@gmail.com', '0987654321', 'Teacher'),
('M03', 'Nguyễn Minh Hiếu', 'hieu.nm@gmail.com', '0911223344', 'Student'),
('M04', 'Phạm Bảo Ngọc', 'ngoc.pb@gmail.com', '0922334455', 'Guest'),
('M05', 'Lê Hồng Anh', 'anh.lh@gmail.com', '0933445566', 'Student');

insert into loans(loanId, bookId, memberId, loanDate, returnDate) values
(1, 'B02', 'M01', '2025-11-10', '2025-11-20'),
(2, 'B04', 'M03', '2025-11-12', NULL),
(3, 'B01', 'M02', '2025-11-15', '2025-11-25'),
(4, 'B02', 'M05', '2025-12-01', NULL),
(5, 'B03', 'M01', '2025-12-05', '2025-12-15'),
(6, 'B05', 'M03', '2025-12-10', NULL);

insert into fines(fineId, loanId, fineAmount, fineReason) values
(1, 1, 15000.00, 'Quá hạn 5 ngày'),
(2, 3, 5000.00, 'Làm rách trang sách'),
(3, 5, 20000.00, 'Quá hạn 7 ngày');

-- Cập nhật membership_type của độc giả 'M01' thành 'Teacher'.
update members
set membershipType = 'Teacher'
where memberId = 'M01';

-- Tăng giá sách (price) thêm 5% cho các sách thuộc thể loại 'Công nghệ'.
update books
set price = price * 1.05
where category = 'Công nghệ';

-- Xóa các khoản phạt (Fines) có số tiền (fine_amount) nhỏ hơn 10,000.
delete from fines
where fineAmount < 10000;

-- Cập nhật status của tất cả các cuốn sách có năm xuất bản (published_year) trước năm 2020 thành 'Lost'. 
update books
set status = 'Lost'
where publishedYear < 2020;

-- Cập nhật return_date thành ngày hiện tại cho tất cả các đơn mượn (Loans) của độc giả có mã 'M01' mà chưa trả sách (đang có return_date là NULL) 
update loans
set returnDate = current_date()
where memberId = 'M01' and returnDate = NULL;

-- Truy vấn dữ liệu cơ bản
-- 1. Liệt kê tất cả sách có giá từ 100,000 đến 500,000.
select title
from books
where price between 100000 and 500000;

-- 2. Lấy thông tin full_name, email của độc giả có họ 'Nguyễn'.
select fullName, email
from members
where fullName like '%Nguyễn%';

-- 3. Hiển thị danh sách sách gồm title, author, sắp xếp theo price giảm dần.
select title, author
from books
order by price desc;

-- 4. Lấy ra 3 cuốn sách mới nhất (dựa trên published_year).
select * from books
order by publishedYear desc
limit 3;

-- 5. Hiển thị thông tin mượn sách (Loans) diễn ra trong tháng 11/2025.
select * from loans
where loanDate between '2025-11-01' and '2025-11-30';

-- 6. Hiển thị danh sách các cuốn sách có tên (title) bắt đầu bằng chữ 'L' hoặc kết thúc bằng chữ 'n'
select title
from books
where title like 'L%' or title like '%n';

-- 7. Lấy thông tin các đơn mượn sách có ngày mượn (loan_date) nằm trong khoảng từ '2025-11-01' đến '2025-12-15' .
select * from loans
where loanDate between '2025-11-01' and '2025-12-15';

-- 8. Hiển thị danh sách độc giả gồm member_id, full_name, phone và sắp xếp theo tên độc giả (full_name) theo bảng chữ cái (A-Z) 
select memberId, fullName, phone
from members
order by fullName asc;

-- Truy vấn dữ liệu nâng cao
-- 1. Hiển thị loan_id, full_name (độc giả), title (sách), loan_date của các độc giả loại 'Student'.
select l.loanId, m.fullName, b.title, l.loanDate
from loans l
join members m on l.memberId = m.memberId
join books b on l.bookId = b.bookId
where m.membershipType = 'Student';

-- 2. Thống kê mỗi thể loại (category) có bao nhiêu cuốn sách.
select category, count(*) as bookCount
from books
group by category;

-- 3. Liệt kê danh sách độc giả và tổng số lần họ đã mượn sách. Hiển thị cả người chưa mượn lần nào.
select m.fullName, count(l.loanId) as totalLoans
from members m
left join loans l on m.memberId = l.memberId
group by m.memberId