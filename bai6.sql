CREATE DATABASE bai6_ss14_db;

USE bai6_ss14_db;

-- 1. Bảng Bệnh nhân (Patients)
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

-- 9. Bảng Sản phẩm (Products)
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 11. Bảng Ví điện tử (Wallets) 
CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active', -- 'Active', 'Inactive'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- Chèn Bệnh nhân
INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

-- Chèn Sản phẩm E-commerce 
INSERT INTO Products (name, price, stock) VALUES
('May do huyet ap Omron', 850000.00, 20),
('May do duong huyet', 450000.00, 15);

-- Chèn Ví điện tử
INSERT INTO Wallets (patient_id, balance, status) VALUES
(1, 500000.00, 'Active'),    -- Test Case 1: Đủ tiền thanh toán
(2, 50000.00, 'Active'),     -- Test Case 3: Cháy ví (Chỉ có 50k, không đủ khám 200k)
(3, 1000000.00, 'Inactive'); -- Test Case 2: Nhiều tiền nhưng thẻ bị khóa

DELIMITER \\
CREATE PROCEDURE ProcessEquipmentPurchase(p_patient_id INT, p_product_id INT, p_quantity INT,
										OUT p_message VARCHAR(255))
BEGIN
	DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_total DECIMAL(18,2);
    
    SELECT stock, price
    INTO v_stock, v_price
    FROM Products
    WHERE product_id = p_product_id;
    
    SELECT balance, status
    INTO v_balance, v_status
    FROM Wallets
    WHERE patient_id = p_patient_id;
    
    SET v_total = p_quantity * v_price;
    
    START TRANSACTION;
    
    IF p_quantity > v_stock THEN
		ROLLBACK;
		SET p_message = 'Thất bại: Kho không đủ sản phẩm';
    
	ELSEIF v_total > v_balance THEN
        ROLLBACK;
        SET p_message = 'Thất bại: Số dư ví không đủ';
        
    ELSEIF v_status = 'Inactive' THEN
		ROLLBACK;
        SET p_message = 'Thất bại: Ví đang bị khóa';
    
    ELSE

        UPDATE Products
        SET stock = stock - p_quantity
        WHERE product_id = p_product_id;

        UPDATE Wallets
        SET balance = balance - v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Thành công: Đã xử lý đơn hàng';

    END IF;
END \\
DELIMITER ;

CALL ProcessEquipmentPurchase(1, 1, 2, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(1, 1, 999, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(2, 1, 10, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(3, 1, 1, @msg);
SELECT @msg;