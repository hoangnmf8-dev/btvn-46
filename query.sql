-- Luồng chuyển tiền A -> B
DO $$
    DECLARE
        new_transaction_id INT;
    BEGIN
    UPDATE wallets SET balance = balance - 500 WHERE id = 4;
    UPDATE wallets SET balance = balance + 500 WHERE id = 5;
    INSERT INTO transactions(sender_wallet_id, receiver_wallet_id, type_id, amount, note)
    VALUES (4, 5, 3, 500, 'Chuyển tiền tự động')
    RETURNING id INTO new_transaction_id;

    INSERT INTO transaction_logs(transaction_id, step, status)
    VALUES (new_transaction_id, 'Chờ xử lý', 'success');
    INSERT INTO transaction_logs(transaction_id, step, status)
    VALUES (new_transaction_id, 'Đang xử lý', 'success');
    INSERT INTO transaction_logs(transaction_id, step, status)
    VALUES (new_transaction_id, 'Hoàn tất giao dịch', 'success');
END $$;

--Luồng nạp tiền
DO $$
    DECLARE new_transaction_id INT;
    BEGIN
        UPDATE wallets SET balance = balance + 500 WHERE id = 4;
        INSERT INTO transactions(receiver_wallet_id, type_id, amount, note)
        VALUES (4, 1, 500, 'Gửi tiền')
        RETURNING id INTO new_transaction_id;

        INSERT INTO transaction_logs(transaction_id, step, status)
        VALUES (new_transaction_id, 'Chở xử lý', 'success');
        INSERT INTO transaction_logs(transaction_id, step, status)
        VALUES (new_transaction_id, 'Đang xử lý', 'success');
        INSERT INTO transaction_logs(transaction_id, step, status)
        VALUES (new_transaction_id, 'Hoàn tất giao dịch', 'success');
END $$;


--Khi dùng lệnh update riêng lẻ, chương trình sẽ thực hiện 2 lệnh update 1 cách độc lập, lệnh nào thành công sẽ được ghi vĩnh viễn vào bộ nhớ kể cả khi lệnh còn lại bị hỏng, do vậy khi server bị crash khi trừ tiền ví A và cộng vào ví B thì có thể xảy ra sự cố trừ tiền A thành công nhưng không cộng vào B, như vậy lượng tiền đó biến mất khỏi hệ thống gây thất thoát cho đơn vị sử dụng và tổn thất cho người sử dụng