CREATE DATABASE CarRentalManagement;

USE CarRentalManagement;

SET SQL_SAFE_UPDATES = 0;

CREATE TABLE Clients (
client_id VARCHAR(10) NOT NULL,
full_name VARCHAR(100) NOT NULL,
citizen_id VARCHAR(20) UNIQUE NOT NULL,
phone_number VARCHAR(15),
register_date DATE DEFAULT (CURRENT_DATE),
PRIMARY KEY (client_id)

);
CREATE TABLE Vehicles (
    vehicle_id VARCHAR(10) NOT NULL,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_type ENUM('Sedan', 'SUV', 'Van', 'Hatchback') NOT NULL,
    daily_rate DECIMAL(10 , 0 ) NOT NULL,
    status ENUM('Available', 'Rented', 'Maintenance') DEFAULT 'Available',
    PRIMARY KEY (vehicle_id),
    CHECK (daily_rate > 0)
);
CREATE TABLE Rentals (
    rental_id VARCHAR(10) NOT NULL,
    client_id VARCHAR(10) NOT NULL,
    vehicle_id VARCHAR(10) NOT NULL,
    start_date DATE NOT NULL,
    expected_return_date DATE,
    total_amount DECIMAL(12 , 0 ) NOT NULL,
    status ENUM('Active', 'Completed', 'Cancelled') DEFAULT 'Active',
    PRIMARY KEY (rental_id),
    FOREIGN KEY (client_id) REFERENCES Clients (client_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles (vehicle_id),
    CHECK (total_amount >= 0)
);
CREATE TABLE Payments (
    payment_id VARCHAR(10) NOT NULL,
    rental_id VARCHAR(10) NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(12 , 0 ) NOT NULL,
    method ENUM('Cash', 'Card', 'Transfer') NOT NULL,
    PRIMARY KEY (payment_id),
    FOREIGN KEY (rental_id)
        REFERENCES Rentals (rental_id),
    CHECK (amount > 0)
);

CREATE TABLE Maintenance_Logs (
    log_id INT AUTO_INCREMENT,
    vehicle_id VARCHAR(10) NOT NULL,
    description TEXT,
    maintenance_date DATE NOT NULL,
    cost DECIMAL(10 , 0 ) DEFAULT 0,
    PRIMARY KEY (log_id),
    FOREIGN KEY (vehicle_id)
        REFERENCES Vehicles (vehicle_id),
    CHECK (cost >= 0)
);

INSERT INTO Vehicles
VALUES
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');


INSERT INTO Clients 
VALUES

('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');


INSERT INTO Rentals
VALUES
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments
VALUES

('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs
VALUES
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);
-- UPDATE
UPDATE Vehicles 
SET 
    daily_rate = daily_rate * 1.1
WHERE
    vehicle_type = 'SUV';
    -- xoa
DELETE FROM Maintenance_Logs 
WHERE
    cost < 500000
    AND maintenance_date < '2024-01-01';
-- tv cb 1
SELECT 
    *
FROM
    Rentals
WHERE
    start_date BETWEEN '2025-01-01' AND '2025-03-31';
-- cau 2
SELECT 
    full_name, phone_number
FROM
    Clients
WHERE
    full_name LIKE 'Nguyen%'
        AND register_date < '2025-01-01';
-- cau 3
SELECT 
    *
FROM
    Payments
ORDER BY amount DESC
LIMIT 2 , 4;

-- tv nc cau 1
SELECT 
    V.vehicle_name, V.vehicle_type, R.start_date, R.total_amount
FROM
    Vehicles V
        LEFT JOIN
    Rentals R ON V.vehicle_id = R.vehicle_id;
-- cau 2
SELECT 
    C.full_name, SUM(P.amount) AS total_paid
FROM
    Clients C
        JOIN
    Rentals R ON C.client_id = R.client_id
        JOIN
    Payments P ON R.rental_id = P.rental_id
GROUP BY C.client_id , C.full_name
HAVING SUM(P.amount) > 20000000;
-- cau 3
SELECT 
    V.vehicle_type, COUNT(R.rental_id) AS rental_count
FROM
    Vehicles V
        JOIN
    Rentals R ON V.vehicle_id = R.vehicle_id
GROUP BY V.vehicle_type
ORDER BY rental_count DESC
LIMIT 1;
-- index view cau 1
CREATE INDEX idx_rental_dates ON Rentals (start_date, expected_return_date);
CREATE VIEW vw_vehicle_status_summary AS
    SELECT 
        V.vehicle_name,
        V.vehicle_type,
        COUNT(R.rental_id) AS total_rentals,
        IFNULL(SUM(R.total_amount), 0) AS total_revenue
    FROM
        Vehicles V
            LEFT JOIN
        Rentals R ON V.vehicle_id = R.vehicle_id
    GROUP BY V.vehicle_id , V.vehicle_name , V.vehicle_type;
-- cau 2
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
DECLARE v_vehicle_id VARCHAR(10);
UPDATE Rentals 
SET 
    status = 'Completed'
WHERE
    rental_id = NEW.rental_id;

SELECT 
    vehicle_id
INTO v_vehicle_id FROM
    Rentals
WHERE
    rental_id = NEW.rental_id;

UPDATE Vehicles 
SET 
    status = 'Available'
WHERE
    vehicle_id = v_vehicle_id;
END //
DELIMITER ;
