# MySQL_DBMS_project
MySQL DBMS project for Tata Supply Chain CO LTD to manage parts, vendors, purchase orders, challans, GRR, transporters, quality inspection, accepted/rejected quantities, and material issue requisitions.

# Tata Supply Chain DBMS Project

This project is a MySQL-based Database Management System designed for Tata Supply Chain CO LTD. The system helps manage procurement, storage, quality inspection, vendor details, transporter records, and material issue activities for an industrial organization.

The database is designed according to the given DBMS problem statement. It supports raw materials and finished parts, vendor-wise supply details, purchase orders, goods received reports, quality inspection records, and material issue requisitions.

## Project Objective

The main objective of this project is to computerize and streamline the procurement, storage, and supply of materials used in manufacturing activities. It helps maintain proper records of parts, vendors, challans, GRR, quality tests, and material issued to production departments.

## Main Features

- Manage part categories such as Raw Material and Finished Part
- Store part details including part number, description, unit, rate, opening stock, and minimum stock
- Maintain vendor details with vendor code, name, address, phone, and email
- Record which vendor supplies which part and at what rate
- Maintain transporter information
- Create and manage purchase orders
- Store purchase order item details
- Generate Goods Received Reports for received material
- Store challan details and transporter references
- Record quality inspection results with accepted and rejected quantities
- Manage Material Issue Requisition records
- Track material issued to production or assembly departments

## Tables Included

- `part_categories`
- `parts`
- `vendors`
- `vendor_parts`
- `transporters`
- `purchase_orders`
- `purchase_order_items`
- `goods_received_reports`
- `grr_items`
- `quality_inspections`
- `material_issue_requisitions`
- `mir_items`

## Database Concepts Used

- Database creation
- Table creation
- Primary keys
- Foreign keys
- Unique constraints
- One-to-many relationships
- Many-to-many relationships
- Auto increment fields
- ENUM data type
- Date fields
- Decimal fields for quantity and rates
- Normalized table structure

## Relationship Overview

One part belongs to one part category, but one category can have many parts.

One vendor can supply many parts, and one part can be supplied by many vendors. This many-to-many relationship is handled using the `vendor_parts` table.

One vendor can have many purchase orders. Each purchase order can contain many parts using the `purchase_order_items` table.

When material is received, a Goods Received Report is created. Each GRR is linked with a purchase order and transporter.

Each GRR can contain many received parts. These received parts are stored in the `grr_items` table.

After material is received, quality inspection is performed. The inspection table stores accepted quantity, rejected quantity, test result, and remarks.

Material is issued to departments using Material Issue Requisition. Each MIR can contain many issued parts using the `mir_items` table.

## Purpose

This project demonstrates how a real-world supply chain and procurement process can be represented using a relational database. It is useful for understanding database design, normalization, table relationships, and SQL constraints.
