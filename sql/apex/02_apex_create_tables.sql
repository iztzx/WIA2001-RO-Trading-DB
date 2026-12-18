-- [APEX-READY] Upload to Oracle APEX -> SQL Workshop -> SQL Scripts (or paste into SQL Commands)
-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 02_create_tables.sql
-- Purpose      : DDL (CREATE) - Create all 12 normalized (3NF) tables matching
--                the Assignment 1 Implementable ERD (Section 5 and Section 8)
--                with named PK, FK, UK, NOT NULL, DEFAULT, and CHECK rules.
-- RDBMS        : Oracle Database 11g Express Edition (11.2.0.2.0)
-- Run As       : RO_TRADING
-- =============================================================================


-- =============================================================================
-- MODULE 1 : STAFF and FLEET (STAFF, LORRY, COLLECTION_TRIP)
-- =============================================================================

-- Table 5.1: STAFF (Strong entity with recursive 1:M supervision relationship)
CREATE TABLE STAFF (
    Staff_ID         VARCHAR2(8)   CONSTRAINT pk_staff PRIMARY KEY,
    Full_Name        VARCHAR2(100) CONSTRAINT nn_staff_name NOT NULL,
    IC_No            CHAR(12)      CONSTRAINT nn_staff_ic NOT NULL
                                   CONSTRAINT uk_staff_ic UNIQUE,
    Phone_No         VARCHAR2(15)  CONSTRAINT nn_staff_phone NOT NULL,
    Role             VARCHAR2(20)  CONSTRAINT nn_staff_role NOT NULL,
    GDL_Expiry_Date  DATE,
    Supervisor_ID    VARCHAR2(8)   CONSTRAINT fk_staff_supervisor
                                   REFERENCES STAFF(Staff_ID),
    CONSTRAINT ck_staff_role       CHECK (Role IN ('Manager', 'Supervisor', 'Admin', 'Driver')),
    CONSTRAINT ck_staff_ic_digits  CHECK (REGEXP_LIKE(IC_No, '^[0-9]{12}$')),
    CONSTRAINT ck_staff_supervisor CHECK (
        (Role = 'Manager'  AND Supervisor_ID IS NULL) OR
        (Role <> 'Manager' AND Supervisor_ID IS NOT NULL)
    ),
    CONSTRAINT ck_staff_driver_gdl CHECK (
        Role <> 'Driver' OR GDL_Expiry_Date IS NOT NULL
    )
);

-- Table 5.2: LORRY
CREATE TABLE LORRY (
    Lorry_ID         VARCHAR2(8)   CONSTRAINT pk_lorry PRIMARY KEY,
    Plate_No         VARCHAR2(10)  CONSTRAINT nn_lorry_plate NOT NULL
                                   CONSTRAINT uk_lorry_plate UNIQUE,
    Capacity_Liters  NUMBER(6)     CONSTRAINT nn_lorry_cap NOT NULL
                                   CONSTRAINT ck_lorry_cap CHECK (Capacity_Liters > 0),
    Lorry_Status     VARCHAR2(15)  DEFAULT 'Available'
                                   CONSTRAINT nn_lorry_status NOT NULL
                                   CONSTRAINT ck_lorry_status CHECK (
                                       Lorry_Status IN ('Available', 'On Trip', 'Maintenance')
                                   )
);

-- Table 5.3: COLLECTION_TRIP
CREATE TABLE COLLECTION_TRIP (
    Trip_ID          VARCHAR2(10)  CONSTRAINT pk_collection_trip PRIMARY KEY,
    Driver_ID        VARCHAR2(8)   CONSTRAINT nn_trip_driver NOT NULL
                                   CONSTRAINT fk_trip_driver REFERENCES STAFF(Staff_ID),
    Lorry_ID         VARCHAR2(8)   CONSTRAINT nn_trip_lorry NOT NULL
                                   CONSTRAINT fk_trip_lorry REFERENCES LORRY(Lorry_ID),
    Trip_Date        DATE          CONSTRAINT nn_trip_date NOT NULL,
    Cash_Float_Given NUMBER(10,2)  DEFAULT 0
                                   CONSTRAINT nn_trip_float NOT NULL
                                   CONSTRAINT ck_trip_float CHECK (Cash_Float_Given >= 0),
    Trip_Status      VARCHAR2(15)  DEFAULT 'Scheduled'
                                   CONSTRAINT nn_trip_status NOT NULL
                                   CONSTRAINT ck_trip_status CHECK (
                                       Trip_Status IN ('Scheduled', 'In Progress', 'Completed')
                                   )
);

-- =============================================================================
-- MODULE 3 : INVENTORY (OIL_GRADE, STORAGE_TANK)
-- Created before VOUCHER_ITEM and SALES_ITEM which reference them.
-- =============================================================================

-- Table 5.8: OIL_GRADE
CREATE TABLE OIL_GRADE (
    Grade_ID          VARCHAR2(4)   CONSTRAINT pk_oil_grade PRIMARY KEY,
    Grade_Name        CHAR(1)       CONSTRAINT nn_grade_name NOT NULL
                                    CONSTRAINT uk_grade_name UNIQUE
                                    CONSTRAINT ck_grade_name CHECK (Grade_Name IN ('A', 'B', 'C')),
    Description       VARCHAR2(100) CONSTRAINT nn_grade_desc NOT NULL,
    Current_Buy_Rate  NUMBER(6,2)   CONSTRAINT nn_grade_buy NOT NULL
                                    CONSTRAINT ck_grade_buy CHECK (Current_Buy_Rate > 0),
    Current_Sell_Rate NUMBER(6,2)   CONSTRAINT nn_grade_sell NOT NULL,
    CONSTRAINT ck_grade_margin      CHECK (Current_Sell_Rate > Current_Buy_Rate)
);

-- Table 5.9: STORAGE_TANK
CREATE TABLE STORAGE_TANK (
    Tank_ID          VARCHAR2(4)   CONSTRAINT pk_storage_tank PRIMARY KEY,
    Grade_ID         VARCHAR2(4)   CONSTRAINT nn_tank_grade NOT NULL
                                   CONSTRAINT fk_tank_grade REFERENCES OIL_GRADE(Grade_ID),
    Max_Capacity     NUMBER(8)     CONSTRAINT nn_tank_maxcap NOT NULL
                                   CONSTRAINT ck_tank_maxcap CHECK (Max_Capacity > 0),
    Current_Volume   NUMBER(10,2)  DEFAULT 0
                                   CONSTRAINT nn_tank_vol NOT NULL,
    CONSTRAINT ck_tank_vol_range   CHECK (
        Current_Volume >= 0 AND Current_Volume <= Max_Capacity
    )
);

-- =============================================================================
-- MODULE 2 : INBOUND COLLECTION
-- (WORKSHOP, COLLECTION_REQUEST, COLLECTION_VOUCHER, VOUCHER_ITEM)
-- =============================================================================

-- Table 5.4: WORKSHOP
CREATE TABLE WORKSHOP (
    Workshop_ID      VARCHAR2(8)   CONSTRAINT pk_workshop PRIMARY KEY,
    Shop_Name        VARCHAR2(100) CONSTRAINT nn_workshop_name NOT NULL,
    SSM_No           VARCHAR2(20)  CONSTRAINT nn_workshop_ssm NOT NULL
                                   CONSTRAINT uk_workshop_ssm UNIQUE,
    Address          VARCHAR2(200) CONSTRAINT nn_workshop_addr NOT NULL,
    PIC_Phone        VARCHAR2(15)  CONSTRAINT nn_workshop_phone NOT NULL
);

-- Table 5.5: COLLECTION_REQUEST
CREATE TABLE COLLECTION_REQUEST (
    Request_ID       VARCHAR2(10)  CONSTRAINT pk_collection_req PRIMARY KEY,
    Workshop_ID      VARCHAR2(8)   CONSTRAINT nn_req_workshop NOT NULL
                                   CONSTRAINT fk_req_workshop REFERENCES WORKSHOP(Workshop_ID),
    Logged_By        VARCHAR2(8)   CONSTRAINT nn_req_logged_by NOT NULL
                                   CONSTRAINT fk_req_logged_by REFERENCES STAFF(Staff_ID),
    Trip_ID          VARCHAR2(10)  CONSTRAINT fk_req_trip REFERENCES COLLECTION_TRIP(Trip_ID),
    Request_Date     DATE          DEFAULT SYSDATE
                                   CONSTRAINT nn_req_date NOT NULL,
    Request_Status   VARCHAR2(15)  DEFAULT 'Pending'
                                   CONSTRAINT nn_req_status NOT NULL
                                   CONSTRAINT ck_req_status CHECK (
                                       Request_Status IN ('Pending', 'Assigned', 'Completed', 'Cancelled')
                                   ),
    CONSTRAINT ck_req_trip_rule    CHECK (
        (Request_Status = 'Pending' AND Trip_ID IS NULL) OR
        (Request_Status IN ('Assigned', 'Completed') AND Trip_ID IS NOT NULL) OR
        (Request_Status = 'Cancelled')
    )
);

-- Table 5.6: COLLECTION_VOUCHER (1:1 with COLLECTION_REQUEST via UNIQUE FK)
CREATE TABLE COLLECTION_VOUCHER (
    Voucher_ID       VARCHAR2(10)  CONSTRAINT pk_collection_vch PRIMARY KEY,
    Request_ID       VARCHAR2(10)  CONSTRAINT nn_vch_req NOT NULL
                                   CONSTRAINT uk_vch_req UNIQUE
                                   CONSTRAINT fk_vch_req REFERENCES COLLECTION_REQUEST(Request_ID),
    Collection_Date  DATE          CONSTRAINT nn_vch_date NOT NULL,
    Payment_Method   VARCHAR2(5)   CONSTRAINT nn_vch_method NOT NULL
                                   CONSTRAINT ck_vch_method CHECK (Payment_Method IN ('Cash', 'QR')),
    Payment_Ref      VARCHAR2(30),
    CONSTRAINT ck_vch_qr_ref       CHECK (
        Payment_Method = 'Cash' OR (Payment_Method = 'QR' AND Payment_Ref IS NOT NULL)
    )
);

-- Table 5.7: VOUCHER_ITEM (Associative table resolving COLLECTION_VOUCHER M:N OIL_GRADE)
CREATE TABLE VOUCHER_ITEM (
    Voucher_ID       VARCHAR2(10)  CONSTRAINT fk_vi_voucher REFERENCES COLLECTION_VOUCHER(Voucher_ID),
    Grade_ID         VARCHAR2(4)   CONSTRAINT fk_vi_grade REFERENCES OIL_GRADE(Grade_ID),
    Tank_ID          VARCHAR2(4)   CONSTRAINT nn_vi_tank NOT NULL
                                   CONSTRAINT fk_vi_tank REFERENCES STORAGE_TANK(Tank_ID),
    Volume_Liters    NUMBER(8,2)   CONSTRAINT nn_vi_vol NOT NULL
                                   CONSTRAINT ck_vi_vol CHECK (Volume_Liters > 0),
    Unit_Buy_Price   NUMBER(6,2)   CONSTRAINT nn_vi_price NOT NULL
                                   CONSTRAINT ck_vi_price CHECK (Unit_Buy_Price > 0),
    CONSTRAINT pk_voucher_item     PRIMARY KEY (Voucher_ID, Grade_ID)
);

-- =============================================================================
-- MODULE 4 : OUTBOUND SALES (BUYER, SALES_INVOICE, SALES_ITEM)
-- =============================================================================

-- Table 5.10: BUYER
CREATE TABLE BUYER (
    Buyer_ID         VARCHAR2(8)   CONSTRAINT pk_buyer PRIMARY KEY,
    Company_Name     VARCHAR2(100) CONSTRAINT nn_buyer_name NOT NULL,
    DOE_License_No   VARCHAR2(20)  CONSTRAINT nn_buyer_doe NOT NULL
                                   CONSTRAINT uk_buyer_doe UNIQUE,
    Phone_No         VARCHAR2(15)  CONSTRAINT nn_buyer_phone NOT NULL,
    Address          VARCHAR2(200) CONSTRAINT nn_buyer_addr NOT NULL,
    Credit_Term_Days NUMBER(2)     CONSTRAINT nn_buyer_term NOT NULL
                                   CONSTRAINT ck_buyer_term CHECK (Credit_Term_Days IN (14, 30))
);

-- Table 5.11: SALES_INVOICE
CREATE TABLE SALES_INVOICE (
    Invoice_ID       VARCHAR2(10)  CONSTRAINT pk_sales_invoice PRIMARY KEY,
    Buyer_ID         VARCHAR2(8)   CONSTRAINT nn_inv_buyer NOT NULL
                                   CONSTRAINT fk_inv_buyer REFERENCES BUYER(Buyer_ID),
    Staff_ID         VARCHAR2(8)   CONSTRAINT nn_inv_staff NOT NULL
                                   CONSTRAINT fk_inv_staff REFERENCES STAFF(Staff_ID),
    Invoice_Date     DATE          DEFAULT SYSDATE
                                   CONSTRAINT nn_inv_date NOT NULL,
    Due_Date         DATE          CONSTRAINT nn_inv_due NOT NULL,
    Amount_Paid      NUMBER(12,2)  DEFAULT 0
                                   CONSTRAINT nn_inv_paid NOT NULL
                                   CONSTRAINT ck_inv_paid CHECK (Amount_Paid >= 0),
    Payment_Status   VARCHAR2(15)  DEFAULT 'Unpaid'
                                   CONSTRAINT nn_inv_status NOT NULL
                                   CONSTRAINT ck_inv_status CHECK (
                                       Payment_Status IN ('Unpaid', 'Partially Paid', 'Paid')
                                   ),
    CONSTRAINT ck_inv_due_after    CHECK (Due_Date > Invoice_Date)
);

-- Table 5.12: SALES_ITEM (Associative table resolving SALES_INVOICE M:N STORAGE_TANK)
CREATE TABLE SALES_ITEM (
    Invoice_ID       VARCHAR2(10)  CONSTRAINT fk_si_invoice REFERENCES SALES_INVOICE(Invoice_ID),
    Tank_ID          VARCHAR2(4)   CONSTRAINT fk_si_tank REFERENCES STORAGE_TANK(Tank_ID),
    Sold_Liters      NUMBER(10,2)  CONSTRAINT nn_si_liters NOT NULL
                                   CONSTRAINT ck_si_liters CHECK (Sold_Liters > 0),
    Unit_Sell_Price  NUMBER(6,2)   CONSTRAINT nn_si_price NOT NULL
                                   CONSTRAINT ck_si_price CHECK (Unit_Sell_Price > 0),
    CONSTRAINT pk_sales_item       PRIMARY KEY (Invoice_ID, Tank_ID)
);


-- === Verifying All 12 Created Tables ===
SELECT table_name, status
FROM   user_tables
ORDER BY table_name;
