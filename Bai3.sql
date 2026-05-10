create database BienDongGiaThuoc;
use BienDongGiaThuoc;

CREATE TABLE Medicines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(15, 2) NOT NULL,
    stock_quantity INT DEFAULT 0,
    unit VARCHAR(50) 
);

create table Price_Changes_Log(
	log_id int auto_increment primary key,
    medicine_id int not null,
    old_price decimal(15,2),
    new_price decimal(15,2),
    change_type varchar(20),
    price_diff decimal(15,2),
    changed_at timestamp default current_timestamp
);

INSERT INTO Medicines (name, price, stock_quantity, unit) VALUES
('Paracetamol 500mg', 10000, 100, 'Viên'),
('Amoxicillin 250mg', 25000, 50, 'Viên'),
('Vitamin C', 5000, 200, 'Viên');

DELIMITER //
create trigger trg_medicine_price
before update on Medicines
for each row
begin
	if new.price <= 0 then 
		signal sqlstate '45000'
		set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
    end if;
    
    if new.price <> old.price then
		if new.price > old.price then
			insert into Price_Changes_Log(medicine_id, old_price, new_price, change_type, price_diff)
			values (old.id, old.price, new.price, 'Tăng Giá', new.price - old.price);
		elseif new.price < old.price then 
			insert into Price_Changes_Log(medicine_id, old_price, new_price, change_type, price_diff)
			values (old.id, old.price, new.price, 'Giảm giá', new.price - old.price);
		end if ;
	end if ;
end //
DELIMITER ;

-- xử lý trigger
-- Thời điểm kích hoạt: BEFORE UPDATE trên bảng Medicines. 
-- Chúng ta chọn Before để có thể chặn (Abort) giao dịch ngay lập tức nếu giá trị 
-- không hợp lệ trước khi nó kịp ghi vào database.
-- new.price la giá mới mà người dùng nhập vào
-- old.price là giá hiện tại có sẵn trong cơ sở dữ liệu
-- nếu new.price < 0 thì nó sẽ log ra lỗi mà mình định nghĩa sẵn
-- so sánh 2 giá trị mới và cũ nếu bằng nhau thì kết thúc không làm j cảalter
-- dựa và so sánh lớn nhỏ để xác định sự thay đổi vào cột change_type và tính tăng hay giảm bao nhiêu
-- vào cột price_diff
-- test 1
update Medicines set price = 12000 where id = 1;
select * from Price_Changes_Log;

-- test 2
update Medicines set price = 9000 where id = 1;

-- test 3
update Medicines set stock_quantity = 100, name = 'Paracetamol 500mg' where id = 1;

-- test 4
update Medicines set price = -5000 where id = 1;