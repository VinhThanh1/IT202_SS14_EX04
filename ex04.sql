create database rikkeiclinicdb04; 
use rikkeiclinicdb04; 

create table patients (
    patient_id int primary key,
    full_name varchar(100)
);

create table wallets (
    patient_id int primary key,
    balance decimal(18,2),
    foreign key (patient_id) references patients(patient_id)
);

create table patient_invoices (
    patient_id int primary key,
    total_due decimal(18,2),
    foreign key (patient_id) references patients(patient_id)
);

insert into patients values  (1, 'nguyen van an'); 
insert into wallets values  (1, 500000); 
insert into patient_invoices values  (1, 300000);

-- phần a: phân tích và đề xuất giải pháp 
-- input:
-- p_patient_id : mã bệnh nhân
-- p_amount : số tiền thanh toán

-- output:
-- p_message : thông báo trạng thái

-- loại tham số:
-- in : nhận dữ liệu đầu vào
-- out : trả về thông báo trạng thái

-- bảng so sánh

-- chiến lược 1:
-- ưu điểm: đơn giản
-- nhược điểm: không kiểm tra dữ liệu, dễ sai

-- chiến lược 2:
-- ưu điểm: an toàn, đúng nghiệp vụ
-- nhược điểm: xử lý phức tạp hơn

-- lựa chọn:
-- chọn chiến lược 2 vì đảm bảo toàn vẹn dữ liệu và đúng yêu cầu.

-- phần b: thiết kế và triển khai

-- luồng xử lý:
-- 1. start transaction
-- 2. kiểm tra số tiền có hợp lệ không
-- 3. lấy số dư ví hiện tại
-- 4. kiểm tra số dư có đủ không
-- 5. nếu không hợp lệ thì rollback
-- 6. nếu hợp lệ thì:
--    trừ tiền ví
--    giảm công nợ
--    commit
-- 7. trả về thông báo trạng thái

delimiter //
create procedure payhospitalfee(
    in p_patient_id int,
    in p_amount decimal(18,2),
    out p_message varchar(255)
)
begin
    declare v_balance decimal(18,2);
    start transaction;
    -- kiểm tra số tiền hợp lệ
    if p_amount <= 0 then rollback;
        set p_message = 'lỗi: số tiền thanh toán không hợp lệ';
    else
        -- lấy số dư ví
        select balance
        into v_balance
        from wallets
        where patient_id = p_patient_id;

        -- kiểm tra số dư
        if v_balance < p_amount then rollback;
            set p_message = 'lỗi: số dư ví không đủ';
        else
            -- trừ tiền ví
            update wallets
            set balance = balance - p_amount
            where patient_id = p_patient_id;

            -- giảm công nợ
            update patient_invoices
            set total_due = total_due - p_amount
            where patient_id = p_patient_id;

            commit;
            set p_message = 'thanh toán thành công';
        end if;
    end if;
end //
delimiter ;

-- phần kiểm thử

-- trường hợp 1: giao dịch hợp lệ
call payhospitalfee(1, 100000, @message);
select @message;
select * from wallets;
select * from patient_invoices;

-- trường hợp 2: số dư ví không đủ
call payhospitalfee(1, 1000000, @message);
select @message;
select * from wallets;
select * from patient_invoices;

-- trường hợp 3: số tiền âm
call payhospitalfee(1, -50000, @message);
select @message;
select * from wallets;
select * from patient_invoices;
