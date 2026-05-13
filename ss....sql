/* 
   TRƯỜNG ĐẠI HỌC/CAO ĐẲNG ...
   MÔN: NHẬP MÔN CSDL MYSQL - ĐỀ 011
   CHỦ ĐỀ: CAR RENTAL MANAGEMENT
   NGƯỜI THỰC HIỆN: [Tên của bạn]
*/

-- ==========================================================
-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
-- ==========================================================

-- 1. Tạo Database
DROP DATABASE IF EXISTS CarRentalManagement;
CREATE DATABASE CarRentalManagement;
USE CarRentalManagement;

-- 2. Tạo Bảng (Đúng thứ tự để tránh lỗi Foreign Key)

-- Bảng 1: Vehicles
CREATE TABLE Vehicles (
    vehicle_id VARCHAR(10) PRIMARY KEY,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_type ENUM('Sedan', 'SUV', 'Van', 'Hatchback') NOT NULL,
    daily_rate DECIMAL(15, 2) NOT NULL CHECK (daily_rate > 0),
    status ENUM('Available', 'Rented', 'Maintenance') DEFAULT 'Available'
);

-- Bảng 2: Clients
CREATE TABLE Clients (
    client_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    citizen_id VARCHAR(20) UNIQUE NOT NULL,
    phone_number VARCHAR(15),
    register_date DATE DEFAULT (CURRENT_DATE)
);

-- Bảng 3: Rentals
CREATE TABLE Rentals (
    rental_id VARCHAR(10) PRIMARY KEY,
    client_id VARCHAR(10),
    vehicle_id VARCHAR(10),
    start_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    total_amount DECIMAL(15, 2) DEFAULT 0 CHECK (total_amount >= 0),
    status ENUM('Active', 'Completed', 'Cancelled') DEFAULT 'Active',
    FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

-- Bảng 4: Payments
CREATE TABLE Payments (
    payment_id VARCHAR(10) PRIMARY KEY,
    rental_id VARCHAR(10),
    payment_date DATE NOT NULL,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    method ENUM('Cash', 'Card', 'Transfer') NOT NULL,
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id)
);

-- Bảng 5: Maintenance_Logs
CREATE TABLE Maintenance_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id VARCHAR(10),
    description TEXT,
    maintenance_date DATE,
    cost DECIMAL(15, 2) DEFAULT 0 CHECK (cost >= 0),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

-- 3. Chèn Dữ Liệu Mẫu (DML)

INSERT INTO Vehicles VALUES 
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

INSERT INTO Clients (client_id, full_name, citizen_id, phone_number, register_date) VALUES 
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals VALUES 
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments VALUES 
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs (vehicle_id, description, maintenance_date, cost) VALUES 
('V004', 'Bao duong dong co', '2025-12-01', 1500000),
('V001', 'Thay dau may', '2023-11-15', 300000),
('V003', 'Kiem tra phanh', '2024-05-20', 700000),
('V005', 'Ve sinh noi that', '2023-10-10', 200000),
('V002', 'Sua dieu hoa', '2025-01-05', 900000);

-- 4. Câu Update: Tăng giá thuê SUV thêm 10%
UPDATE Vehicles 
SET daily_rate = daily_rate * 1.1 
WHERE vehicle_type = 'SUV';

-- 5. Câu Delete: Xóa bảo trì chi phí < 500k và trước 2024
DELETE FROM Maintenance_Logs 
WHERE cost < 500000 AND maintenance_date < '2024-01-01';

-- ==========================================================
-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- ==========================================================

-- Câu 1: Đơn thuê trong Quý 1/2025
SELECT * FROM Rentals 
WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';

-- Câu 2: Khách hàng họ 'Nguyen' đăng ký trước 2025
SELECT full_name, phone_number 
FROM Clients 
WHERE full_name LIKE 'Nguyen %' AND register_date < '2025-01-01';

-- Câu 3: Phân trang Payments (Bỏ qua 2, lấy 4)
SELECT * FROM Payments 
ORDER BY amount DESC 
LIMIT 4 OFFSET 2;

-- ==========================================================
-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- ==========================================================

-- Câu 1: LEFT JOIN xe và thông tin thuê
SELECT v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id;

-- Câu 2: Thống kê khách hàng chi trả > 20tr (Dữ liệu mẫu hơi ít nên kết quả có thể rỗng)
SELECT c.full_name, SUM(p.amount) AS total_paid
FROM Clients c
JOIN Rentals r ON c.client_id = r.client_id
JOIN Payments p ON r.rental_id = p.rental_id
GROUP BY c.client_id
HAVING total_paid > 20000000;

-- Câu 3: Loại xe được thuê nhiều nhất
SELECT v.vehicle_type, COUNT(r.rental_id) AS rental_count
FROM Vehicles v
JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_type
ORDER BY rental_count DESC
LIMIT 1;

-- ==========================================================
-- PHẦN 4: INDEX VÀ VIEW
-- ==========================================================

-- Câu 1: Composite Index
CREATE INDEX idx_rental_dates ON Rentals(start_date, expected_return_date);

-- Câu 2: View tổng hợp trạng thái xe
CREATE VIEW vw_vehicle_status_summary AS
SELECT 
    v.vehicle_name, 
    v.vehicle_type, 
    COUNT(r.rental_id) AS total_rentals,
    IFNULL(SUM(r.total_amount), 0) AS total_revenue
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id;

-- ==========================================================
-- PHẦN 5: TRIGGER
-- ==========================================================

-- Câu 1: Sau khi thanh toán -> Cập nhật trạng thái xe và đơn thuê
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    -- Cập nhật đơn thuê thành Completed
    UPDATE Rentals SET status = 'Completed' WHERE rental_id = NEW.rental_id;
    -- Cập nhật xe thành Available
    UPDATE Vehicles SET status = 'Available' 
    WHERE vehicle_id = (SELECT vehicle_id FROM Rentals WHERE rental_id = NEW.rental_id);
END //
DELIMITER ;

-- Câu 2: Chặn xóa khách hàng đang có đơn 'Active'
DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_client
BEFORE DELETE ON Clients
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Rentals WHERE client_id = OLD.client_id AND status = 'Active') THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Khong the xoa khach hang dang co don thue dang hoat dong!';
    END IF;
END //
DELIMITER ;

-- ==========================================================
-- PHẦN 6: STORED PROCEDURE & TRANSACTION
-- ==========================================================

-- Câu 1: Kiểm tra xe trống
DELIMITER //
CREATE PROCEDURE sp_get_vehicle_availability(
    IN p_vehicle_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Vehicles WHERE vehicle_id = p_vehicle_id) THEN
        SET p_message = 'Vehicle not found';
    ELSEIF EXISTS (SELECT 1 FROM Rentals WHERE vehicle_id = p_vehicle_id AND status = 'Active') THEN
        SET p_message = 'Busy';
    ELSE
        SET p_message = 'Ready';
    END IF;
END //
DELIMITER ;

-- Câu 2: Giao dịch thuê xe (Transaction)
DELIMITER //
CREATE PROCEDURE sp_create_rental_transaction(
    IN p_rental_id VARCHAR(10),
    IN p_client_id VARCHAR(10),
    IN p_vehicle_id VARCHAR(10),
    IN p_rental_days INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_daily_rate DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);
    
    -- Bắt đầu Transaction
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SET p_message = 'Failed';
    END;

    START TRANSACTION;

    -- 1. Kiểm tra ngày
    IF p_rental_days <= 0 THEN
        SET p_message = 'Invalid rental days';
        ROLLBACK;
    -- 2. Kiểm tra khách hàng
    ELSEIF NOT EXISTS (SELECT 1 FROM Clients WHERE client_id = p_client_id) THEN
        SET p_message = 'Client not found';
        ROLLBACK;
    -- 3. Kiểm tra xe
    ELSEIF NOT EXISTS (SELECT 1 FROM Vehicles WHERE vehicle_id = p_vehicle_id) THEN
        SET p_message = 'Vehicle not found';
        ROLLBACK;
    ELSE
        -- Lấy thông tin xe
        SELECT daily_rate, status INTO v_daily_rate, v_status 
        FROM Vehicles WHERE vehicle_id = p_vehicle_id;

        -- 4. Kiểm tra xe có sẵn không
        IF v_status != 'Available' THEN
            SET p_message = 'Vehicle not available';
            ROLLBACK;
        ELSE
            -- 5. Thực hiện thêm đơn và cập nhật
            INSERT INTO Rentals (rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status)
            VALUES (p_rental_id, p_client_id, p_vehicle_id, CURRENT_DATE, DATE_ADD(CURRENT_DATE, INTERVAL p_rental_days DAY), v_daily_rate * p_rental_days, 'Active');

            UPDATE Vehicles SET status = 'Rented' WHERE vehicle_id = p_vehicle_id;
            
            SET p_message = 'Success';
            COMMIT;
        END IF;
    END IF;
END //
DELIMITER ;

-- ==========================================================
-- KIỂM TRA (TESTING)
-- ==========================================================
-- Test Procedure Câu 1
-- CALL sp_get_vehicle_availability('V001', @msg); SELECT @msg;

-- Test Procedure Câu 2
-- CALL sp_create_rental_transaction('R999', 'C001', 'V003', 5, @res); SELECT @res;