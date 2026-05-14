DROP PROCEDURE IF EXISTS getPatientDebt;

DELIMITER //

CREATE PROCEDURE getPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_found_id INT DEFAULT NULL;

    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu';
    ELSE
        IF p_patient_id IS NOT NULL THEN
            SELECT patient_id INTO v_found_id FROM Patients WHERE patient_id = p_patient_id;
        ELSE
            SELECT patient_id INTO v_found_id FROM Patients WHERE phone = p_phone;
        END IF;

        IF v_found_id IS NOT NULL THEN
            SELECT total_due INTO p_total_debt 
            FROM Patient_Invoices 
            WHERE patient_id = v_found_id;
            
            IF p_total_debt IS NULL THEN SET p_total_debt = 0; END IF;
            SET p_message = 'Tra cứu thành công';
        ELSE
            SET p_total_debt = 0;
            SET p_message = 'Không tìm thấy thông tin bệnh nhân';
        END IF;
    END IF;
END //

DELIMITER ;

-- 1. Chỉ truyền ID
CALL getPatientDebt(1, NULL, @debt1, @msg1);
SELECT @debt1 AS Debt, @msg1 AS Message;

-- 2. Chỉ truyền Phone
CALL getPatientDebt(NULL, '0912222333', @debt2, @msg2);
SELECT @debt2 AS Debt, @msg2 AS Message;

-- 3. Truyền NULL cả 2 (Trường hợp tiếp tân lười biếng)
CALL getPatientDebt(NULL, NULL, @debt3, @msg3);
SELECT @debt3 AS Debt, @msg3 AS Message;

-- 4. Truyền dữ liệu không tồn tại
CALL getPatientDebt(999, '000000000', @debt4, @msg4);
SELECT @debt4 AS Debt, @msg4 AS Message;