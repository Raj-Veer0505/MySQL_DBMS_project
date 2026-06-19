CREATE DATABASE tata_supply_chain_db;
USE tata_supply_chain_db;

CREATE TABLE part_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE parts (
    part_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    part_no VARCHAR(30) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL,
    unit_of_measure VARCHAR(30) NOT NULL,
    unit_rate DECIMAL(10,2) NOT NULL,
    opening_stock DECIMAL(12,2) DEFAULT 0,
    minimum_stock DECIMAL(12,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES part_categories(category_id)
);

CREATE TABLE vendors (
    vendor_id INT AUTO_INCREMENT PRIMARY KEY,
    vendor_code VARCHAR(30) NOT NULL UNIQUE,
    vendor_name VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    city VARCHAR(50),
    state VARCHAR(50),
    phone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE vendor_parts (
    vendor_part_id INT AUTO_INCREMENT PRIMARY KEY,
    vendor_id INT NOT NULL,
    part_id INT NOT NULL,
    supply_rate DECIMAL(10,2) NOT NULL,
    payment_terms VARCHAR(100),
    order_quantity DECIMAL(12,2),
    UNIQUE (vendor_id, part_id),
    FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id),
    FOREIGN KEY (part_id) REFERENCES parts(part_id)
);

CREATE TABLE transporters (
    transporter_id INT AUTO_INCREMENT PRIMARY KEY,
    transporter_name VARCHAR(100) NOT NULL,
    contact_no VARCHAR(20),
    address VARCHAR(255)
);

CREATE TABLE purchase_orders (
    po_id INT AUTO_INCREMENT PRIMARY KEY,
    po_no VARCHAR(30) NOT NULL UNIQUE,
    vendor_id INT NOT NULL,
    po_date DATE NOT NULL,
    status ENUM('OPEN', 'PARTIAL', 'CLOSED', 'CANCELLED') DEFAULT 'OPEN',
    remarks VARCHAR(255),
    FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
);

CREATE TABLE purchase_order_items (
    po_item_id INT AUTO_INCREMENT PRIMARY KEY,
    po_id INT NOT NULL,
    part_id INT NOT NULL,
    ordered_qty DECIMAL(12,2) NOT NULL,
    rate DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id),
    FOREIGN KEY (part_id) REFERENCES parts(part_id)
);

CREATE TABLE goods_received_reports (
    grr_id INT AUTO_INCREMENT PRIMARY KEY,
    grr_no INT NOT NULL UNIQUE,
    challan_no VARCHAR(50) NOT NULL,
    challan_date DATE NOT NULL,
    transporter_id INT NOT NULL,
    po_id INT NOT NULL,
    received_date DATE NOT NULL,
    remarks VARCHAR(255),
    FOREIGN KEY (transporter_id) REFERENCES transporters(transporter_id),
    FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id)
);

CREATE TABLE grr_items (
    grr_item_id INT AUTO_INCREMENT PRIMARY KEY,
    grr_id INT NOT NULL,
    part_id INT NOT NULL,
    challan_qty DECIMAL(12,2) NOT NULL,
    remarks VARCHAR(255),
    FOREIGN KEY (grr_id) REFERENCES goods_received_reports(grr_id),
    FOREIGN KEY (part_id) REFERENCES parts(part_id)
);

CREATE TABLE quality_inspections (
    inspection_id INT AUTO_INCREMENT PRIMARY KEY,
    grr_item_id INT NOT NULL,
    inspection_date DATE NOT NULL,
    accepted_qty DECIMAL(12,2) NOT NULL DEFAULT 0,
    rejected_qty DECIMAL(12,2) NOT NULL DEFAULT 0,
    test_result ENUM('PASS', 'FAIL', 'PARTIAL') NOT NULL,
    remarks VARCHAR(255),
    FOREIGN KEY (grr_item_id) REFERENCES grr_items(grr_item_id)
);

CREATE TABLE material_issue_requisitions (
    mir_id INT AUTO_INCREMENT PRIMARY KEY,
    mir_no VARCHAR(30) NOT NULL UNIQUE,
    mir_date DATE NOT NULL,
    department_name VARCHAR(100) NOT NULL,
    issued_by VARCHAR(100),
    remarks VARCHAR(255)
);

CREATE TABLE mir_items (
    mir_item_id INT AUTO_INCREMENT PRIMARY KEY,
    mir_id INT NOT NULL,
    part_id INT NOT NULL,
    qty_issued DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (mir_id) REFERENCES material_issue_requisitions(mir_id),
    FOREIGN KEY (part_id) REFERENCES parts(part_id)
);

INSERT INTO part_categories (category_name)
VALUES 
('Raw Material'),
('Finished Part');

CREATE VIEW current_stock_view AS
SELECT
    p.part_id,
    p.part_no,
    p.description,
    pc.category_name,
    p.unit_of_measure,
    p.opening_stock,
    IFNULL(SUM(qi.accepted_qty), 0) AS total_received,
    IFNULL(issued.total_issued, 0) AS total_issued,
    p.opening_stock + IFNULL(SUM(qi.accepted_qty), 0) - IFNULL(issued.total_issued, 0) AS current_stock,
    p.minimum_stock
FROM parts p
JOIN part_categories pc ON p.category_id = pc.category_id
LEFT JOIN grr_items gi ON p.part_id = gi.part_id
LEFT JOIN quality_inspections qi ON gi.grr_item_id = qi.grr_item_id
LEFT JOIN (
    SELECT part_id, SUM(qty_issued) AS total_issued
    FROM mir_items
    GROUP BY part_id
) issued ON p.part_id = issued.part_id
GROUP BY p.part_id, p.part_no, p.description, pc.category_name,
         p.unit_of_measure, p.opening_stock, issued.total_issued, p.minimum_stock;
         
SELECT *
FROM current_stock_view
WHERE current_stock <= minimum_stock;      