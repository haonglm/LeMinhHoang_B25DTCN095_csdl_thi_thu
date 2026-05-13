drop database if exists ticket_management;
create database ticket_management;
use ticket_management;

CREATE TABLE Customers(
	Customer_ID VARCHAR(10) PRIMARY KEY,
    Full_Name VARCHAR(50) NOT NULL,
    Phone_Number VARCHAR(20) UNIQUE NOT NULL,
    Email VARCHAR(50) UNIQUE NOT NULL,
    Register_Date DATE DEFAULT(CURRENT_DATE())
);

CREATE TABLE Internet_Packages(
	Package_ID VARCHAR(10) PRIMARY KEY,
    Package_Name VARCHAR(50) NOT NULL,
	Max_Speed INT NOT NULL CHECK( Max_Speed > 0),
    Monthly_Fee DECIMAL(10,2) NOT NULL CHECK (Monthly_Fee > 0)
);

CREATE TABLE Subscriptions(
	Subscription_ID VARCHAR(10) PRIMARY KEY,
    Customer_ID VARCHAR(10) NOT NULL,
    Package_ID VARCHAR(10) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Status VARCHAR(20) CHECK ( status IN ('Active', 'Expired', 'Cancelled')),
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Package_ID) REFERENCES Internet_Packages(Package_ID)
);

CREATE TABLE Support_Tickets(
	Ticket_ID VARCHAR(10) PRIMARY KEY,
    Subscription_ID VARCHAR(10) NOT NULL,
    Created_Date DATE NOT NULL,
    Issue_Content VARCHAR(255) NOT NULL,
    Status VARCHAR(20) CHECK ( Status IN('Pending', 'Resolved', 'Rejected')),
    FOREIGN KEY (Subscription_ID) REFERENCES Subscriptions(Subscription_ID)
);

CREATE TABLE Ticket_Processing_Log(
	Log_ID VARCHAR(10) PRIMARY KEY,
    Ticket_ID VARCHAR(10) NOT NULL,
    Action_Detail VARCHAR(255) NOT NULL,
    Recorded_At DATETIME NOT NULL DEFAULT(CURRENT_TIMESTAMP()),
    Processor VARCHAR(10) NOT NULL,
    FOREIGN KEY (Ticket_ID) REFERENCES Support_Tickets(Ticket_ID)
);

INSERT INTO Customers (Customer_ID, Full_Name, Phone_Number, Email, Register_Date) VALUES
('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');

INSERT INTO Internet_Packages (Package_ID, Package_Name, Max_Speed, Monthly_Fee) VALUES
('PKG01', 'Fiber Basic', 100, 250000),
('PKG02', 'Fiber Premium', 300, 500000),
('PKG03', 'Fiber Business', 500, 1200000),
('PKG04', 'Gaming Ultra', 1000, 2000000),
('PKG05', 'Home Economy', 50, 180000);

INSERT INTO Subscriptions (Subscription_ID, Customer_ID, Package_ID, Start_Date, End_Date, Status) VALUES
('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');

INSERT INTO Support_Tickets (Ticket_ID, Subscription_ID, Created_Date, Issue_Content, Status) VALUES
('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');

INSERT INTO Ticket_Processing_Log (Log_ID, Ticket_ID, Action_Detail, Recorded_At, Processor) VALUES
('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00:00', 'Staff_01'),
('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30:00', 'Staff_02'),
('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');

-- Viết câu lệnh tăng giá cước hàng tháng thêm 10% cho các gói có tốc độ mạng trên 300 Mbps
UPDATE Internet_Packages
SET Monthly_Fee = Monthly_Fee * 1.1
WHERE Max_Speed > 300;

-- Viết câu lệnh xóa các nhật ký xử lý được ghi nhận trước ngày '2025-01-01'.
DELETE FROM Ticket_Processing_Log
WHERE Recorded_At < '2025-01-01';

-- PHẦN 2: CƠ BẢN
-- câu 1: Liệt kê thông tin các đăng ký có trạng thái 'Active' và có ngày kết thúc trong năm 2027.
SELECT * 
FROM Subscriptions
WHERE Status = 'Active' AND YEAR(End_Date) = 2027;

-- câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoang' và đăng ký dịch vụ từ năm 2025 trở lại đây.
SELECT Full_Name, Email
FROM Customers
WHERE Full_Name LIKE '%Hoang%' AND YEAR(Register_Date) >= 2025;

-- câu 3: Sắp xếp Monthly_Fee giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
SELECT *
FROM Internet_Packages
ORDER BY Monthly_Fee DESC
LIMIT 3 OFFSET 1;

-- PHẦN 3: NÂNG CAO
-- câu 1: Sử dụng LEFT JOIN để hiển thị cả khách hàng chưa có yêu cầu hỗ trợ
SELECT Customers.Full_Name, Internet_Packages.Package_Name, Subscriptions.Start_Date, Issue_Content
FROM Customers
LEFT JOIN Subscriptions ON Customers.Customer_ID = Subscriptions.Customer_ID
LEFT JOIN Internet_Packages ON Subscriptions.Package_ID = Internet_Packages.Package_ID
LEFT JOIN Support_Tickets ON Subscriptions.Subscription_ID = Support_Tickets.Subscription_ID;

-- câu 2: Thống kê số lượng yêu cầu hỗ trợ đã xử lý thành công ('Resolved') cho từng khách hàng. Chỉ hiện những khách hàng có số lượng yêu cầu >= 1.
SELECT Subscriptions.Customer_ID, COUNT(Support_Tickets.Ticket_ID) AS Resolved_support
FROM Support_Tickets
JOIN Subscriptions ON Support_Tickets.Subscription_ID = Subscriptions.Subscription_ID
WHERE Support_Tickets.Status = 'Resolved'
GROUP BY Subscriptions.Customer_ID
HAVING Resolved_support >= 1;

-- câu 3: Tìm gói cước có số lượng khách hàng đăng ký nhiều nhất.
SELECT Internet_Packages.Package_ID, Internet_Packages.Package_Name, COUNT(Subscriptions.Subscription_ID) AS total_Subscription
FROM Subscriptions
JOIN Internet_Packages ON Subscriptions.Package_ID = Internet_Packages.Package_ID
GROUP BY Internet_Packages.Package_ID, Internet_Packages.Package_Name
ORDER BY total_Subscription DESC
LIMIT 1;

-- PHẦN 4: INDEX VÀ VIEW 
-- CÂU 1: Tạo Composite Index tên idx_subscription_status_date trên bảng Subscriptions
CREATE INDEX idx_subscription_status_date ON Subscriptions(status,start_date);

-- CÂU 2:  Tạo View tên vw_customer_package_summary 
CREATE VIEW vw_customer_package_summary AS
SELECT Customers.Full_Name, COUNT(Internet_Packages.Package_ID) AS total_Internet_Package, SUM(Internet_Packages.Monthly_Fee) AS total_price
FROM Customers
JOIN Subscriptions ON Subscriptions.Customer_ID = Customers.Customer_ID
JOIN Internet_Packages ON Subscriptions.Package_ID = Internet_Packages.Package_ID
GROUP BY Customers.Full_Name;

select * from vw_customer_package_summary;

-- PHẦN 5: TRIGGER 
-- câu 1:



-- câu 2: 
DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_subscription
BEFORE DELETE
ON Subscriptions
FOR EACH ROW
BEGIN
	DECLARE v_status VARCHAR(10);
    
    SELECT status INTO v_status 
    FROM Subscriptions
    where Subscription_ID = old.Subscription_ID;
    
    IF v_status = 'Active'
		THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'lỗi: tài khoản đang hoạt động, không được xóa';
	END IF;
END //
DELIMITER ;

DELETE FROM Subscriptions
WHERE Subscription_ID = 'SUB102';

-- PHẦN 6: STORED PROCEDURE & TRANSACTION 
-- CÂU 1:
DELIMITER //
CREATE PROCEDURE sp_check_package_speed(
	IN P_package_id VARCHAR(10),
	OUT P_message VARCHAR(50)
)
BEGIN
	DECLARE v_speed INT;
    SELECT Max_Speed INTO v_speed
    FROM Internet_Packages
    WHERE Package_ID = p_package_id;

    IF v_speed >= 500 THEN
        SET p_message = 'High Speed';
    ELSE
        SET p_message = 'Normal Speed';
    END IF;

END //
DELIMITER ;

call sp_check_package_speed('PKG01', @message);
select @message;
