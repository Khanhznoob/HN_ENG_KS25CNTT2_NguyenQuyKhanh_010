CREATE DATABASE  insurance_management;
USE insurance_management;

-- p1
CREATE TABLE Customers(
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(50) NOT NULL,
    join_date VARCHAR(20) NOT NULL DEFAULT (CURRENT_DATE())
);

CREATE TABLE Insurance_Packages(
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(50) NOT NULL 
    CHECK (package_name LIKE '%Sức khỏe%' OR package_name LIKE '%Ô tô%' OR package_name LIKE '%Nhân thọ%' OR package_name LIKE '%Du lịch%' OR package_name LIKE '%Tai nạn%'),
    max_limit DECIMAL(12,2) NOT NULL CHECK(max_limit > 0),
    base_premium DECIMAL(12,2) NOT NULL CHECK(base_premium > 0)
);

CREATE TABLE Policies(
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    package_id VARCHAR(10) NOT NULL,
    start_date VARCHAR(20) NOT NULL,
    end_date VARCHAR(20) NOT NULL CHECK(end_date > '2026-01-01'),
    status VARCHAR(20) NOT NULL, CHECK (status IN ('Active', 'Expired', 'Cancelled')),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (package_id) REFERENCES Insurance_Packages(package_id)
);

CREATE TABLE Claims(
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date VARCHAR(20) NOT NULL DEFAULT (CURRENT_DATE()),
    claim_amount DECIMAL(12,2) NOT NULL, CHECK (claim_amount > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'Pending', CHECK (status IN ('Pending','Approved','Rejected')),
    FOREIGN KEY (policy_id) REFERENCES Policies(policy_id)
);

CREATE TABLE Claim_Processing_Log(
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10),
    action_detail TEXT NOT NULL,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processor VARCHAR(20) NOT NULL,
    FOREIGN KEY (claim_id) REFERENCES Claims(claim_id)
);

INSERT INTO Customers
VALUES
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

INSERT INTO Insurance_Packages
VALUES
('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

INSERT INTO Policies
VALUES
('POL101', 'C001', 'PKG01', '2024-01-15', '2027-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2027-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

INSERT INTO Claims
VALUES
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 	2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

INSERT INTO Claim_Processing_Log
VALUES
('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2025-10-21 10:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoả', '2025-02-15 08:30', 'Accountant_01');

-- Câu 1: Viết câu lệnh tăng phí bảo hiểm cơ bản (base_premium) thêm 15% cho các gói bảo hiểm có hạn mức chi trả (max_limit) trên 500.000.000 VNĐ.
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- Câu 2: Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày '2025-06-20'.
DELETE FROM Claim_Processing_Log
WHERE Recorded_At < '2025-06-20';

-- p2
-- Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc (end_date) trong năm 2026.
SELECT * 
FROM Policies
WHERE status = 'Active' AND YEAR(end_date) = 2026;

-- Câu 2: Lấy thông tin khách hàng (họ tên, email) có tên chứa chữ 'Hoang' và tham gia bảo hiểm từ năm 2025 trở lại đây.
SELECT full_name, email
FROM Customers 
WHERE full_name LIKE '%HOANG%' AND YEAR(Join_Date) >= 2025;

-- Câu 3: Sắp xếp claim_amount giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
SELECT *
FROM Claims
ORDER BY Claim_Amount DESC
LIMIT 3 OFFSET 1;

-- p3
-- Câu 1: (7đ)  Sử dụng LEFT JOIN để hiển thị cả hợp đồng chưa có yêu cầu bồi thường. 
-- Kết quả gồm: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng, Số tiền bồi thường (NULL nếu chưa có).
SELECT c.full_name, ip.package_name, p.start_date, cl.claim_amount
FROM Customers c
LEFT JOIN Policies p ON p.customer_id = c.customer_id
LEFT JOIN Insurance_Packages ip ON ip.package_id = p.package_id
LEFT JOIN Claims cl on cl.policy_id = p.policy_id;

-- Câu 2: (7đ)  Thống kê tổng số tiền bồi thường đã chi trả (status = 'Approved') cho từng khách hàng. 
-- Chỉ hiển thị những người có tổng chi trả > 50.000.000 VNĐ
SELECT c.full_name, SUM(cl.Claim_Amount) AS total_claim
FROM Customers c
JOIN Policies p ON p.customer_id = c.customer_id
JOIN Claims cl ON cl.policy_id = p.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id
HAVING total_claim > 50000000;

-- Câu 3: (6đ)  Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
SELECT ip.package_name, COUNT(p.package_id) as total_policy
FROM Policies p
JOIN Insurance_Packages ip ON p.package_id = ip.package_id
GROUP BY ip.package_id
ORDER BY total_policy DESC
LIMIT 1;

-- p4
-- Câu 1: (4đ)  Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
CREATE INDEX idx_policy_status_date ON Policies(status, start_date);

-- Câu 2: (6đ)  Tạo View tên vw_customer_summary hiển thị: 
-- Tên khách hàng, Số lượng hợp đồng đang sở hữu, Tổng phí bảo hiểm định kỳ phải trả.
CREATE VIEW vw_customer_summary AS
SELECT c.full_name, COUNT(p.policy_id) AS policies_amount, SUM(ip.base_premium) AS total_fee
FROM Customers c
JOIN Policies p ON p.customer_id = c.customer_id
JOIN Insurance_Packages ip ON ip.package_id = p.package_id
GROUP BY c.customer_id;

-- p5
-- Câu 1: (5đ)  Viết Trigger tên trg_after_claim_approved.
DELIMITER //
CREATE TRIGGER trg_after_claim_approved
BEFORE UPDATE
ON Claims
FOR EACH ROW
BEGIN
	IF NEW.status = 'Approved'
    THEN
		INSERT INTO Claim_Processing_Log (Action_Detail)
        VALUES ('Payment processed to customer');
    END IF;  
END // 
DELIMITER ;
-- Câu 2: (5đ)  Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'.