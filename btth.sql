USE rikkeiclinicdb;

DELIMITER //
CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN
	-- Tạo biến cục bộ
	DECLARE v_price DECIMAL(10,2);
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);
    -- Lấy giá từ bảng services
    SELECT price INTO v_price
    FROM services
    WHERE service_id = NEW.service_id;
    
    IF v_status = 'Inactive' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thất bại: Ví trả trước đang bị khóa';
    END IF;
    
    IF v_balance < v_price THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thất bại: Số dư ví không đủ để thanh toán';
    END IF;
    -- Đặt giá tiền trước khi insert
    SET NEW.actual_price = v_price;
    -- Lấy thông tin ví
    SELECT balance, status
    INTO v_balance, v_status
    FROM wallets
    WHERE patient_id = NEW.patient_id;
    -- Cập nhật ví của bệnh nhân
    UPDATE wallets
    SET balance = balance - actual_price
    WHERE patient_id = NEW.patient_id;
END //
DELIMITER ;