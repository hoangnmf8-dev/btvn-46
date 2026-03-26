--Tạo bảng wallets
CREATE TABLE wallets (
    id SERIAL PRIMARY KEY,
    owner_name VARCHAR(30) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    balance NUMERIC(18, 2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

--Tạo bảng transaction_types
CREATE TABLE transaction_types (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

INSERT INTO transaction_types (name) VALUES
('deposit'),
('withdraw'),
('transfer');

--Tạo bảng transactions, có thể tạo thêm 2 cột meta data của sender và receiver, vì có thể người đó qua đời, ví sẽ bị xóa khỏi hệ thống nhưng vẫn cần tra soát giao dịch đã xảy ra giữa người đó và 1 ví của người khác đang hoạt động
CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    sender_wallet_id INT REFERENCES wallets(id),
    receiver_wallet_id INT REFERENCES wallets(id),
    type_id INT REFERENCES transaction_types(id) NOT NULL,
    amount NUMERIC(18, 2) NOT NULL CHECK (amount > 0),
    note TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

--Tạo bảng transaction_logs
CREATE TABLE transaction_logs (
    id SERIAL PRIMARY KEY,
    transaction_id INT NOT NULL REFERENCES transactions(id) ON DELETE CASCADE, --khi giao dịch có thể bị xóa thì các log cũng xóa theo tránh rác dữ liệu
    step VARCHAR(255) NOT NULL,
    status VARCHAR(200) NOT NULL CHECK (status IN ('success', 'failed')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

--Tại sao dùng NUMERIC(18,2) cho cột tiền tệ:
--1. Vì NUMERIC là kiểu "Fixed-point" lưu trữ số dưới dạng thập phân chính xác, còn float, double lưu dạng nhị phân xấp xỉ, 
-- dẫn đến sai số làm tròn, do vậy không tốt việc tính toán và gây thất thoát trong quá trình kế toán của đơn vị sử dụng và
-- quyền lợi của người sử dụng dịch vụ(sai lệch nhỏ nhưng cộng dồn lại trong 1 thời gian dài với nhiều giao dịch cũng gây tổn thất lớn)
--2. Trong kiến trúc máy tính hiện nay, các thanh xử lý thường là 64 bit(có thể biểu lưu giá trị đến 19 chữ số), do vậy lưu giá trị 18 chữ số kiểu NUMERIC là phù hợp và 18 chữ số có thể lên đến hơn 9 trăm triệu tỷ nên quá dư dả để lưu trữ.
--3. Hầu hết các đơn vị tiền tệ trên thế giới đều tuân theo tiêu chuẩn ISO 4217: chia nhỏ đến 2 chữ số thập phân do vậy dùng số 2 cho hàng thập phân là phù hợp.

--Tại sao phải có cột balance
--1. Đảm bảo hiệu năng: truy vấn nhanh hơn với số tiền đã lưu sẵn thay vì thực hiện truy vấn lại các giao dịch rồi tính toán
--2. Trải nghiệm người dùng: người dùng có thể xem số dư ngay thay vì phải đợi load vì quá trình tính toán
--3. Kiểm tra tính toàn vẹn: có số dư cùng với các transaction, người dùng có thể tra soát lại các giao dịch, tránh sai sót