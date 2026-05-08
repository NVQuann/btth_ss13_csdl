USE rikkeiclinicdb;


SET SQL_SAFE_UPDATES = 0;
DELETE FROM service_usages;

DELIMITER //

CREATE TRIGGER Beforre_insert_Service_Usages
	BEFORE INSERT 
    ON service_usages
    FOR EACH ROW
BEGIN
	DECLARE P_Price DECIMAL(18, 2);
    DECLARE p_Status_Wallet VARCHAR(20);
    DECLARE p_Balance_Wallet DECIMAL(18, 2);
	
    SELECT price INTO P_Price
    FROM services
    WHERE service_id = NEW.service_id;
    
    SELECT `status`,  balance
    INTO p_Status_Wallet, p_Balance_Wallet
    FROM wallets
    WHERE patient_id = NEW.patient_id;
    
    IF p_Status_Wallet = 'Inactive' THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Thất bại: Ví trả trước đang bị khóa';
	ELSEIF p_Balance_Wallet < P_Price THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Thất bại: Số dư ví không đủ để thanh toán';
	ELSE
		SET NEW.actual_price = P_Price;
	END IF;
    
END //
DELIMITER ;

DROP TRIGGER IF EXISTS Beforre_insert_Service_Usages;

-- SAU KHI INSERT
DELIMITER //
CREATE TRIGGER After_Insert_Service_Usages
	AFTER INSERT
    ON service_usages
    FOR EACH ROW
BEGIN
	UPDATE wallets
    SET balance = balance - NEW.actual_price
    WHERE patient_id = NEW.patient_id;
END //
DELIMITER ;




-- Viết 3 lệnh INSERT 
INSERT INTO service_usages(patient_id, service_id)
VALUES
	(1, 1);

SELECT * FROM wallets;
-- VÍ FAIL VÌ KHÓA
INSERT INTO service_usages(patient_id, service_id)
VALUES
	(3, 1);
    
-- VÍ CHÁY 
INSERT INTO service_usages(patient_id, service_id)
VALUES
	(2, 3);
    