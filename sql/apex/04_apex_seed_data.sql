-- [APEX-READY] Upload to Oracle APEX -> SQL Workshop -> SQL Scripts (or paste into SQL Commands)
-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 04_seed_data.sql
-- Purpose      : DML (INSERT) - Populate all 12 tables with realistic Pahang
--                operational data (Oct-Dec 2026). All tank stock inflows and
--                outflows, request completions, due dates, and invoice payment
--                statuses are automatically maintained by our Oracle triggers.
-- Run As       : RO_TRADING
-- =============================================================================


-- === 1. Seeding STAFF (1 Manager, 2 Supervisors, 3 Admins, 6 Drivers) ===
-- Manager inserted first (Supervisor_ID IS NULL per BR1)
INSERT INTO STAFF VALUES ('ST001', 'Ahmad Faizal bin Ramli',     '780514065123', '019-9124501', 'Manager',    NULL,                      NULL);

-- Dispatch Supervisors reporting to Manager (ST001)
INSERT INTO STAFF VALUES ('ST002', 'Lim Wei Keong',              '840922065341', '012-9512834', 'Supervisor', NULL,                      'ST001');
INSERT INTO STAFF VALUES ('ST003', 'Nurul Huda binti Aziz',      '861105065612', '013-9347120', 'Supervisor', NULL,                      'ST001');

-- Administrators reporting to Dispatch Supervisors
INSERT INTO STAFF VALUES ('ST004', 'Siti Aisyah binti Hassan',   '950318065204', '017-9214458', 'Admin',      NULL,                      'ST002');
INSERT INTO STAFF VALUES ('ST005', 'Tan Mei Ling',               '970724065816', '016-9482311', 'Admin',      NULL,                      'ST002');
INSERT INTO STAFF VALUES ('ST006', 'Kavitha a/p Subramaniam',    '960211065448', '014-9653209', 'Admin',      NULL,                      'ST003');

-- Drivers reporting to Dispatch Supervisors (each with GDL_Expiry_Date)
INSERT INTO STAFF VALUES ('ST007', 'Mohd Hafiz bin Ismail',      '900403065771', '019-9801122', 'Driver',     DATE '2028-06-30',         'ST002');
INSERT INTO STAFF VALUES ('ST008', 'Wong Jun Hao',               '920819065335', '012-9745510', 'Driver',     DATE '2027-11-15',         'ST002');
INSERT INTO STAFF VALUES ('ST009', 'Rajesh a/l Krishnan',        '910627065909', '016-9338045', 'Driver',     DATE '2028-03-20',         'ST002');
INSERT INTO STAFF VALUES ('ST010', 'Amirul Hakim bin Yusof',     '941210065117', '013-9116784', 'Driver',     DATE '2027-09-10',         'ST003');
INSERT INTO STAFF VALUES ('ST011', 'Lee Chee Seng',              '890125065623', '018-9423098', 'Driver',     DATE '2028-01-31',         'ST003');
-- ST012 had a valid GDL in Oct 2026 (expired 2026-10-31; used to test BR4 expiry rule)
INSERT INTO STAFF VALUES ('ST012', 'Khairul Nizam bin Omar',     '880715065489', '019-9552217', 'Driver',     DATE '2026-10-31',         'ST003');

-- === 2. Seeding LORRY (8 Pahang Collection Lorries, 1 in Maintenance) ===
INSERT INTO LORRY VALUES ('LR01', 'CBB 4128',  5000, 'Available');
INSERT INTO LORRY VALUES ('LR02', 'CBD 7390',  5000, 'Available');
INSERT INTO LORRY VALUES ('LR03', 'CBF 2051',  8000, 'Available');
INSERT INTO LORRY VALUES ('LR04', 'CBH 8814',  8000, 'Available');
INSERT INTO LORRY VALUES ('LR05', 'CBK 3362',  6000, 'Available');
INSERT INTO LORRY VALUES ('LR06', 'CBM 5904',  6000, 'Available');
INSERT INTO LORRY VALUES ('LR07', 'CBP 1147', 10000, 'Available');
INSERT INTO LORRY VALUES ('LR08', 'CBR 6720',  5000, 'Maintenance');

-- === 3. Seeding OIL_GRADE (Grades A, B, C with Current Buy/Sell Rates) ===
INSERT INTO OIL_GRADE VALUES ('G01', 'A', 'Clean used synthetic or mineral engine oil', 1.80, 2.60);
INSERT INTO OIL_GRADE VALUES ('G02', 'B', 'Used gearbox and hydraulic oil',             1.30, 2.00);
INSERT INTO OIL_GRADE VALUES ('G03', 'C', 'Mixed or slightly contaminated used oil',    0.85, 1.40);

-- === 4. Seeding STORAGE_TANK (6 Grade-Dedicated Tanks, starting at 0 L) ===
INSERT INTO STORAGE_TANK VALUES ('T1', 'G01', 8000, 0);
INSERT INTO STORAGE_TANK VALUES ('T2', 'G01', 6000, 0);
INSERT INTO STORAGE_TANK VALUES ('T3', 'G02', 5000, 0);
INSERT INTO STORAGE_TANK VALUES ('T4', 'G02', 5000, 0);
INSERT INTO STORAGE_TANK VALUES ('T5', 'G03', 4000, 0);
INSERT INTO STORAGE_TANK VALUES ('T6', 'G03', 4000, 0);

-- === 5. Seeding WORKSHOP (12 Registered Partner Workshops across Pahang) ===
INSERT INTO WORKSHOP VALUES ('WS001', 'Kuantan Jaya Auto Services',       '201801021455', 'Lot 14, Jalan Beserah, 25300 Kuantan, Pahang',               '09-5662310');
INSERT INTO WORKSHOP VALUES ('WS002', 'Indera Mahkota Motor Works',       '201903044812', 'No. 28, IM 8/2, Bandar Indera Mahkota, 25200 Kuantan',       '09-5738912');
INSERT INTO WORKSHOP VALUES ('WS003', 'Gebeng Heavy Vehicle Workshop',    '201701019034', 'Kawasan Perindustrian Gebeng, 26080 Kuantan, Pahang',        '09-5834120');
INSERT INTO WORKSHOP VALUES ('WS004', 'Semambu Speed Auto Care',          '202003051129', 'Lot 72, Kawasan Perindustrian Semambu, 25350 Kuantan',       '09-5679045');
INSERT INTO WORKSHOP VALUES ('WS005', 'Temerloh Maju Workshop Sdn. Bhd.', '201601033781', 'No. 5, Jalan Ahmad Shah, 28000 Temerloh, Pahang',            '09-2964418');
INSERT INTO WORKSHOP VALUES ('WS006', 'Pekan Diraja Auto Repair',         '202103018842', 'No. 19, Jalan Tengku Arif Bendahara, 26600 Pekan, Pahang',   '09-4221933');
INSERT INTO WORKSHOP VALUES ('WS007', 'Gambang Highway Service Centre',   '201901028760', 'Batu 18, Jalan Gambang, 26300 Kuantan, Pahang',              '09-5487721');
INSERT INTO WORKSHOP VALUES ('WS008', 'Bentong Highland Auto Garage',     '201803062214', 'No. 42, Jalan Loke Yew, 28700 Bentong, Pahang',              '09-2225619');
INSERT INTO WORKSHOP VALUES ('WS009', 'Mentakab Star Motor Enterprise',   '202203014590', 'Lot 9, Jalan Temerloh, 28400 Mentakab, Pahang',              '09-2773108');
INSERT INTO WORKSHOP VALUES ('WS010', 'Beserah Coastal Auto Sdn. Bhd.',   '201701041203', 'No. 63, Jalan Kuantan-Kemaman, 26100 Beserah, Pahang',       '09-5448215');
INSERT INTO WORKSHOP VALUES ('WS011', 'Raub Valley Mechanical Works',     '202003039901', 'No. 11, Jalan Tun Razak, 27600 Raub, Pahang',                '09-3554022');
INSERT INTO WORKSHOP VALUES ('WS012', 'Jerantut Putra Auto Clinic',       '202103027651', 'No. 8, Jalan Inderapura, 27000 Jerantut, Pahang',            '09-2663890');

-- === 6. Seeding BUYER (6 DOE-Licensed Recycling Plants) ===
INSERT INTO BUYER VALUES ('BY01', 'EcoLube Refining Sdn. Bhd.',           'DOE-PHG-2024-0011', '09-5831100', 'Lot 45, Gebeng Industrial Estate, 26080 Kuantan, Pahang',     30);
INSERT INTO BUYER VALUES ('BY02', 'Pahang Green Petrochem Sdn. Bhd.',     'DOE-PHG-2024-0024', '09-5839022', 'Plot 12, Kuantan Port Industrial Zone, 26080 Kuantan',        14);
INSERT INTO BUYER VALUES ('BY03', 'Pantai Timur Oil Recovery Sdn. Bhd.',  'DOE-TRG-2023-0089', '09-8594411', 'Kawasan Perindustrian Telok Kalong, 24007 Kemaman',           30);
INSERT INTO BUYER VALUES ('BY04', 'Gebeng Industrial Recycling Sdn. Bhd.','DOE-PHG-2025-0042', '09-5836745', 'Lot 88, Jalan Gebeng 2/6, 26080 Kuantan, Pahang',             14);
INSERT INTO BUYER VALUES ('BY05', 'Nusantara Re-Refinery Sdn. Bhd.',      'DOE-SLG-2024-0108', '03-31762280','Lot 21, Pulau Indah Industrial Park, 42920 Port Klang',       30);
INSERT INTO BUYER VALUES ('BY06', 'Kuantan BioFuel Resources Sdn. Bhd.',  'DOE-PHG-2025-0055', '09-5682190', 'Lot 30, Semambu Industrial Park, 25350 Kuantan, Pahang',      14);

-- =============================================================================
-- OCTOBER 2026 OPERATIONS (Historical buy prices: A=1.70, B=1.25, C=0.80;
-- Historical sell prices: A=2.50, B=1.95, C=1.35 -- demonstrates BR15!)
-- =============================================================================
-- === 7. Seeding October 2026 Trips, Requests, Vouchers and Sales ===

INSERT INTO COLLECTION_TRIP VALUES ('TR0001', 'ST007', 'LR01', DATE '2026-10-05', 3000.00, 'In Progress');
INSERT INTO COLLECTION_TRIP VALUES ('TR0002', 'ST008', 'LR02', DATE '2026-10-12', 2500.00, 'In Progress');
INSERT INTO COLLECTION_TRIP VALUES ('TR0003', 'ST012', 'LR03', DATE '2026-10-20', 3500.00, 'In Progress');

-- Requests start as Assigned; inserting COLLECTION_VOUCHER auto-marks them Completed (BR10)
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0001', 'WS001', 'ST004', 'TR0001', DATE '2026-10-03', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0002', 'WS002', 'ST004', 'TR0001', DATE '2026-10-04', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0003', 'WS003', 'ST005', 'TR0002', DATE '2026-10-10', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0004', 'WS004', 'ST005', 'TR0002', DATE '2026-10-11', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0005', 'WS005', 'ST006', 'TR0003', DATE '2026-10-18', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0006', 'WS006', 'ST006', 'TR0003', DATE '2026-10-19', 'Assigned');

INSERT INTO COLLECTION_VOUCHER VALUES ('CV0001', 'RQ0001', DATE '2026-10-05', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0002', 'RQ0002', DATE '2026-10-05', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0003', 'RQ0003', DATE '2026-10-12', 'QR',   'DNQR-20261012-1041');
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0004', 'RQ0004', DATE '2026-10-12', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0005', 'RQ0005', DATE '2026-10-20', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0006', 'RQ0006', DATE '2026-10-20', 'QR',   'DNQR-20261020-3319');

INSERT INTO VOUCHER_ITEM VALUES ('CV0001', 'G01', 'T1',  800.00, 1.70);
INSERT INTO VOUCHER_ITEM VALUES ('CV0001', 'G02', 'T3',  400.00, 1.25);
INSERT INTO VOUCHER_ITEM VALUES ('CV0002', 'G01', 'T1',  500.00, 1.70);
INSERT INTO VOUCHER_ITEM VALUES ('CV0003', 'G01', 'T2', 1200.00, 1.70);
INSERT INTO VOUCHER_ITEM VALUES ('CV0003', 'G03', 'T5',  600.00, 0.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0004', 'G02', 'T3',  900.00, 1.25);
INSERT INTO VOUCHER_ITEM VALUES ('CV0004', 'G03', 'T5',  500.00, 0.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0005', 'G01', 'T1', 1100.00, 1.70);
INSERT INTO VOUCHER_ITEM VALUES ('CV0005', 'G02', 'T4',  700.00, 1.25);
INSERT INTO VOUCHER_ITEM VALUES ('CV0006', 'G01', 'T2',  950.00, 1.70);
INSERT INTO VOUCHER_ITEM VALUES ('CV0006', 'G03', 'T6',  800.00, 0.80);

-- Complete Oct trips -> trg_trip_complete_unload adds oil into tanks T1-T6 (BR17)
UPDATE COLLECTION_TRIP SET Trip_Status = 'Completed' WHERE Trip_ID IN ('TR0001', 'TR0002', 'TR0003');

-- October Sales Invoices (Due_Date auto-calculated by trg_inv_admin_and_due per BR21)
INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0001', 'BY01', 'ST004', DATE '2026-10-24', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0001', 'T1', 2000.00, 2.50);
INSERT INTO SALES_ITEM VALUES ('SI0001', 'T3', 1000.00, 1.95);
UPDATE SALES_INVOICE SET Amount_Paid = 6950.00 WHERE Invoice_ID = 'SI0001';

INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0002', 'BY02', 'ST005', DATE '2026-10-28', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0002', 'T2', 1800.00, 2.50);
INSERT INTO SALES_ITEM VALUES ('SI0002', 'T5',  900.00, 1.35);
INSERT INTO SALES_ITEM VALUES ('SI0002', 'T6',  600.00, 1.35);
UPDATE SALES_INVOICE SET Amount_Paid = 6525.00 WHERE Invoice_ID = 'SI0002';

-- =============================================================================
-- NOVEMBER 2026 OPERATIONS (Current rates: Buy 1.80/1.30/0.85, Sell 2.60/2.00/1.40)
-- =============================================================================
-- === 8. Seeding November 2026 Trips, Requests, Vouchers and Sales ===

INSERT INTO COLLECTION_TRIP VALUES ('TR0004', 'ST009', 'LR04', DATE '2026-11-04', 4000.00, 'In Progress');
INSERT INTO COLLECTION_TRIP VALUES ('TR0005', 'ST010', 'LR01', DATE '2026-11-11', 3500.00, 'In Progress');
INSERT INTO COLLECTION_TRIP VALUES ('TR0006', 'ST011', 'LR07', DATE '2026-11-19', 4500.00, 'In Progress');

INSERT INTO COLLECTION_REQUEST VALUES ('RQ0007', 'WS001', 'ST004', 'TR0004', DATE '2026-11-02', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0008', 'WS007', 'ST005', 'TR0004', DATE '2026-11-03', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0009', 'WS008', 'ST004', 'TR0005', DATE '2026-11-09', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0010', 'WS009', 'ST006', 'TR0005', DATE '2026-11-10', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0011', 'WS003', 'ST005', 'TR0006', DATE '2026-11-17', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0012', 'WS010', 'ST006', 'TR0006', DATE '2026-11-18', 'Assigned');

INSERT INTO COLLECTION_VOUCHER VALUES ('CV0007', 'RQ0007', DATE '2026-11-04', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0008', 'RQ0008', DATE '2026-11-04', 'QR',   'DNQR-20261104-5520');
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0009', 'RQ0009', DATE '2026-11-11', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0010', 'RQ0010', DATE '2026-11-11', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0011', 'RQ0011', DATE '2026-11-19', 'QR',   'DNQR-20261119-7192');
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0012', 'RQ0012', DATE '2026-11-19', 'Cash', NULL);

INSERT INTO VOUCHER_ITEM VALUES ('CV0007', 'G01', 'T1', 1400.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0007', 'G02', 'T3',  600.00, 1.30);
INSERT INTO VOUCHER_ITEM VALUES ('CV0008', 'G01', 'T2', 1100.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0008', 'G03', 'T5',  900.00, 0.85);
INSERT INTO VOUCHER_ITEM VALUES ('CV0009', 'G01', 'T1', 1000.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0009', 'G03', 'T6',  700.00, 0.85);
INSERT INTO VOUCHER_ITEM VALUES ('CV0010', 'G02', 'T4',  800.00, 1.30);
INSERT INTO VOUCHER_ITEM VALUES ('CV0011', 'G01', 'T1', 1800.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0011', 'G02', 'T3', 1000.00, 1.30);
INSERT INTO VOUCHER_ITEM VALUES ('CV0012', 'G01', 'T2', 1300.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0012', 'G02', 'T4',  900.00, 1.30);
INSERT INTO VOUCHER_ITEM VALUES ('CV0012', 'G03', 'T5',  600.00, 0.85);

UPDATE COLLECTION_TRIP SET Trip_Status = 'Completed' WHERE Trip_ID IN ('TR0004', 'TR0005', 'TR0006');

-- November Sales Invoices
INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0003', 'BY03', 'ST004', DATE '2026-11-15', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0003', 'T1', 2600.00, 2.60);
INSERT INTO SALES_ITEM VALUES ('SI0003', 'T4', 1400.00, 2.00);
UPDATE SALES_INVOICE SET Amount_Paid = 9560.00 WHERE Invoice_ID = 'SI0003';

INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0004', 'BY04', 'ST006', DATE '2026-11-22', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0004', 'T2', 1900.00, 2.60);
INSERT INTO SALES_ITEM VALUES ('SI0004', 'T3', 1300.00, 2.00);
UPDATE SALES_INVOICE SET Amount_Paid = 7540.00 WHERE Invoice_ID = 'SI0004';

INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0005', 'BY05', 'ST005', DATE '2026-11-27', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0005', 'T5', 1100.00, 1.40);
INSERT INTO SALES_ITEM VALUES ('SI0005', 'T6',  600.00, 1.40);
UPDATE SALES_INVOICE SET Amount_Paid = 1500.00 WHERE Invoice_ID = 'SI0005';

-- =============================================================================
-- DECEMBER 2026 OPERATIONS (Completed, Active In-Progress, Scheduled and Pending)
-- =============================================================================
-- === 9. Seeding December 2026 Trips, Requests, Vouchers and Sales ===

INSERT INTO COLLECTION_TRIP VALUES ('TR0007', 'ST007', 'LR03', DATE '2026-12-03', 4000.00, 'In Progress');
INSERT INTO COLLECTION_TRIP VALUES ('TR0008', 'ST008', 'LR04', DATE '2026-12-10', 5000.00, 'In Progress');

INSERT INTO COLLECTION_REQUEST VALUES ('RQ0013', 'WS002', 'ST004', 'TR0007', DATE '2026-12-01', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0014', 'WS011', 'ST005', 'TR0007', DATE '2026-12-02', 'Assigned');
-- Cancelled request keeping its earlier trip link (demonstrates BR9)
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0015', 'WS012', 'ST006', 'TR0007', DATE '2026-12-02', 'Cancelled');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0016', 'WS001', 'ST004', 'TR0008', DATE '2026-12-08', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0017', 'WS005', 'ST005', 'TR0008', DATE '2026-12-09', 'Assigned');

INSERT INTO COLLECTION_VOUCHER VALUES ('CV0013', 'RQ0013', DATE '2026-12-03', 'Cash', NULL);
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0014', 'RQ0014', DATE '2026-12-03', 'QR',   'DNQR-20261203-9044');
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0015', 'RQ0016', DATE '2026-12-10', 'QR',   'DNQR-20261210-4412');
INSERT INTO COLLECTION_VOUCHER VALUES ('CV0016', 'RQ0017', DATE '2026-12-10', 'Cash', NULL);

INSERT INTO VOUCHER_ITEM VALUES ('CV0013', 'G01', 'T1', 1600.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0013', 'G03', 'T5',  800.00, 0.85);
INSERT INTO VOUCHER_ITEM VALUES ('CV0014', 'G02', 'T3',  950.00, 1.30);
INSERT INTO VOUCHER_ITEM VALUES ('CV0014', 'G03', 'T6',  650.00, 0.85);
INSERT INTO VOUCHER_ITEM VALUES ('CV0015', 'G01', 'T1', 2200.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0015', 'G02', 'T4', 1100.00, 1.30);
INSERT INTO VOUCHER_ITEM VALUES ('CV0016', 'G01', 'T2', 1900.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0016', 'G02', 'T3',  850.00, 1.30);

UPDATE COLLECTION_TRIP SET Trip_Status = 'Completed' WHERE Trip_ID IN ('TR0007', 'TR0008');

-- December Sales Invoices (Partially Paid and Unpaid receivables for tracking)
INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0006', 'BY06', 'ST004', DATE '2026-12-08', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0006', 'T1', 2400.00, 2.60);
INSERT INTO SALES_ITEM VALUES ('SI0006', 'T3', 1200.00, 2.00);
UPDATE SALES_INVOICE SET Amount_Paid = 4000.00 WHERE Invoice_ID = 'SI0006';

INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0007', 'BY01', 'ST006', DATE '2026-12-14', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0007', 'T2', 1700.00, 2.60);
INSERT INTO SALES_ITEM VALUES ('SI0007', 'T4', 1100.00, 2.00);

INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
VALUES ('SI0008', 'BY02', 'ST005', DATE '2026-12-16', NULL, 0, 'Unpaid');
INSERT INTO SALES_ITEM VALUES ('SI0008', 'T1', 1200.00, 2.60);
INSERT INTO SALES_ITEM VALUES ('SI0008', 'T5',  700.00, 1.40);
INSERT INTO SALES_ITEM VALUES ('SI0008', 'T6',  450.00, 1.40);

-- Active In-Progress Trip (TR0009) and Scheduled Trip (TR0010) + Pending Requests
INSERT INTO COLLECTION_TRIP VALUES ('TR0009', 'ST009', 'LR05', DATE '2026-12-18', 3000.00, 'In Progress');
UPDATE LORRY SET Lorry_Status = 'On Trip' WHERE Lorry_ID = 'LR05';

INSERT INTO COLLECTION_REQUEST VALUES ('RQ0018', 'WS004', 'ST004', 'TR0009', DATE '2026-12-17', 'Assigned');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0019', 'WS006', 'ST005', 'TR0009', DATE '2026-12-17', 'Assigned');

INSERT INTO COLLECTION_VOUCHER VALUES ('CV0017', 'RQ0018', DATE '2026-12-18', 'Cash', NULL);
INSERT INTO VOUCHER_ITEM VALUES ('CV0017', 'G01', 'T1', 600.00, 1.80);
INSERT INTO VOUCHER_ITEM VALUES ('CV0017', 'G02', 'T3', 300.00, 1.30);

INSERT INTO COLLECTION_TRIP VALUES ('TR0010', 'ST010', 'LR06', DATE '2026-12-19', 2500.00, 'Scheduled');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0020', 'WS012', 'ST006', 'TR0010', DATE '2026-12-18', 'Assigned');

-- Pending requests waiting for dispatch (Trip_ID IS NULL per BR9)
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0021', 'WS007', 'ST004', NULL, DATE '2026-12-18', 'Pending');
INSERT INTO COLLECTION_REQUEST VALUES ('RQ0022', 'WS008', 'ST005', NULL, DATE '2026-12-18', 'Pending');

COMMIT;

-- === Verifying Row Counts Across All 12 Tables ===
SELECT 'STAFF'              AS Table_Name, COUNT(*) AS Row_Count FROM STAFF              UNION ALL
SELECT 'LORRY',              COUNT(*) FROM LORRY              UNION ALL
SELECT 'OIL_GRADE',          COUNT(*) FROM OIL_GRADE          UNION ALL
SELECT 'STORAGE_TANK',       COUNT(*) FROM STORAGE_TANK       UNION ALL
SELECT 'WORKSHOP',           COUNT(*) FROM WORKSHOP           UNION ALL
SELECT 'BUYER',              COUNT(*) FROM BUYER              UNION ALL
SELECT 'COLLECTION_TRIP',    COUNT(*) FROM COLLECTION_TRIP    UNION ALL
SELECT 'COLLECTION_REQUEST', COUNT(*) FROM COLLECTION_REQUEST UNION ALL
SELECT 'COLLECTION_VOUCHER', COUNT(*) FROM COLLECTION_VOUCHER UNION ALL
SELECT 'VOUCHER_ITEM',       COUNT(*) FROM VOUCHER_ITEM       UNION ALL
SELECT 'SALES_INVOICE',      COUNT(*) FROM SALES_INVOICE      UNION ALL
SELECT 'SALES_ITEM',         COUNT(*) FROM SALES_ITEM;

-- === Verifying Auto-Reconciled Tank Stock ===
SELECT * FROM VW_TANK_FILL_STATUS ORDER BY Tank_ID;
