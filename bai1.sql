Phần A: Phân tích lỗi
1. Câu lệnh UPDATE để tái hiện lỗi
UPDATE Appointments
SET appointment_date = '2025-01-10 08:00:00'
WHERE appointment_id = 104;

Với trigger cũ, hệ thống vẫn cho phép cập nhật dù ngày mới nằm trong quá khứ

2. Giải thích lỗi
OLD.appointment_date là giá trị ngày khám cũ đang tồn tại trước khi UPDATE
NEW.appointment_date là giá trị ngày khám mới mà người dùng muốn cập nhật
Trigger hiện tại đang kiểm tra OLD.appointment_date < NOW() thay vì kiểm tra NEW.appointment_date < NOW()
Vì lịch cũ của appointment_id = 104 vẫn là ngày tương lai nên điều kiện không xảy ra, dẫn đến hệ thống không chặn được việc dời lịch về quá khứ

Phần B: Sửa chữa mã nguồn
1. Xóa trigger cũ
DROP TRIGGER IF EXISTS PreventPastAppointments;

2. Tạo lại trigger đúng logic
DELIMITER //
CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT ='Lỗi: Không thể dời lịch khám về thời điểm trong quá khứ';
    END IF;
END //
DELIMITER ;
Kết quả sau khi sửa

Khi chạy:
UPDATE Appointments
SET appointment_date = '2025-01-10 08:00:00'
WHERE appointment_id = 104;

Hệ thống sẽ báo lỗi:
ERROR 1644 (45000):
Lỗi: Không thể dời lịch khám về thời điểm trong quá khứ