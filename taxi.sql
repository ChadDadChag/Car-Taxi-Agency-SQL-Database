--TABLE CREATION


CREATE TABLE DRIVER (
    Driver_id INTEGER PRIMARY KEY,
    F_name VARCHAR(30),
    L_name VARCHAR(30),
    Gender VARCHAR(10),
    Contact_no VARCHAR(20),
    Rating INTEGER,
    Age INTEGER
);

CREATE TABLE TAXI (
    Taxi_id INTEGER PRIMARY KEY,
    Registration_no VARCHAR(20) UNIQUE,
    Taxi_Model VARCHAR(30),
    Taxi_Year DATE,
    Taxi_type VARCHAR(20),
    Status VARCHAR(20),
    Driver_id INTEGER
);

CREATE TABLE USER_TBL (
    Usr_id INTEGER PRIMARY KEY,
    F_name VARCHAR(30),
    L_name VARCHAR(30),
    Contact_no VARCHAR(20),
    Gender VARCHAR(10),
    Address VARCHAR(50),
    Taxi_id INTEGER
);

CREATE TABLE TRIP_DETAILS (
    Trip_id INTEGER PRIMARY KEY,
    Trip_date DATE,
    Trip_amt DECIMAL(10,2),
    Driver_id INTEGER,
    Usr_id INTEGER,
    Taxi_id INTEGER,
    Strt_time TIMESTAMP,
    End_time TIMESTAMP
);

CREATE TABLE BILL_DETAILS (
    Bill_no INTEGER PRIMARY KEY,
    Bill_date DATE,
    Advance_amt DECIMAL(10,2),
    Discount_amt DECIMAL(10,2),
    Total_amt DECIMAL(10,2),
    Usr_id INTEGER,
    Trip_id INTEGER UNIQUE
);

CREATE TABLE CUSTOMER_SERVICE (
    Emp_id INTEGER PRIMARY KEY,
    F_name VARCHAR(30),
    L_name VARCHAR(30)
);

CREATE TABLE FEEDBACK (
    Fbk_id INTEGER PRIMARY KEY,
    Message VARCHAR(140),
    Email VARCHAR(50),
    Emp_id INTEGER,
    Usr_id INTEGER,
    Trip_id INTEGER
);

CREATE TABLE OWNS (
    Owner_id INTEGER PRIMARY KEY,
    No_Cars INTEGER
);

CREATE TABLE OWNER_TAXI (
    Owner_id INTEGER,
    Taxi_id INTEGER,
    PRIMARY KEY (Owner_id, Taxi_id)
);

CREATE TABLE INDIVIDUAL (
    Ssn INTEGER PRIMARY KEY,
    Name VARCHAR(30),
    Owner_id INTEGER
);

CREATE TABLE TAXI_SERVICE_COMPANY (
    Tsc_id INTEGER PRIMARY KEY,
    Tsc_name VARCHAR(30),
    Owner_id INTEGER
);



--FOREIGN KEYS


ALTER TABLE TAXI
ADD CONSTRAINT fk_taxi_driver
FOREIGN KEY (Driver_id) REFERENCES DRIVER(Driver_id)
ON DELETE CASCADE;

ALTER TABLE USER_TBL
ADD CONSTRAINT fk_user_taxi
FOREIGN KEY (Taxi_id) REFERENCES TAXI(Taxi_id)
ON DELETE CASCADE;

ALTER TABLE TRIP_DETAILS
ADD CONSTRAINT fk_trip_driver
FOREIGN KEY (Driver_id) REFERENCES DRIVER(Driver_id)
ON DELETE CASCADE;

ALTER TABLE TRIP_DETAILS
ADD CONSTRAINT fk_trip_user
FOREIGN KEY (Usr_id) REFERENCES USER_TBL(Usr_id)
ON DELETE CASCADE;

ALTER TABLE TRIP_DETAILS
ADD CONSTRAINT fk_trip_taxi
FOREIGN KEY (Taxi_id) REFERENCES TAXI(Taxi_id)
ON DELETE CASCADE;

ALTER TABLE BILL_DETAILS
ADD CONSTRAINT fk_bill_trip
FOREIGN KEY (Trip_id) REFERENCES TRIP_DETAILS(Trip_id)
ON DELETE CASCADE;

ALTER TABLE BILL_DETAILS
ADD CONSTRAINT fk_bill_user
FOREIGN KEY (Usr_id) REFERENCES USER_TBL(Usr_id)
ON DELETE CASCADE;

ALTER TABLE FEEDBACK
ADD CONSTRAINT fk_feedback_emp
FOREIGN KEY (Emp_id) REFERENCES CUSTOMER_SERVICE(Emp_id);

ALTER TABLE FEEDBACK
ADD CONSTRAINT fk_feedback_trip
FOREIGN KEY (Trip_id) REFERENCES TRIP_DETAILS(Trip_id);

ALTER TABLE FEEDBACK
ADD CONSTRAINT fk_feedback_user
FOREIGN KEY (Usr_id) REFERENCES USER_TBL(Usr_id);

ALTER TABLE OWNER_TAXI
ADD CONSTRAINT fk_owner_taxi
FOREIGN KEY (Taxi_id) REFERENCES TAXI(Taxi_id);

ALTER TABLE OWNER_TAXI
ADD CONSTRAINT fk_owner
FOREIGN KEY (Owner_id) REFERENCES OWNS(Owner_id);

ALTER TABLE INDIVIDUAL
ADD CONSTRAINT fk_individual_owner
FOREIGN KEY (Owner_id) REFERENCES OWNS(Owner_id);

ALTER TABLE TAXI_SERVICE_COMPANY
ADD CONSTRAINT fk_company_owner
FOREIGN KEY (Owner_id) REFERENCES OWNS(Owner_id);



--SAMPLE DATA


INSERT INTO DRIVER VALUES (1,'Abhi','Gowda','Male','4693805870',5,25);

INSERT INTO TAXI
VALUES (1,'KA-15R-3367','BENZ 300',DATE '2026-01-01','SUV','Available',1);

INSERT INTO USER_TBL
VALUES (1,'User1','Lname','123456','Male','MCCallum',1);

INSERT INTO TRIP_DETAILS
VALUES (
1,
DATE '2026-01-01',
123,
1,
1,
1,
TIMESTAMP '2026-01-01 06:30:00',
TIMESTAMP '2026-01-01 08:30:00'
);

INSERT INTO BILL_DETAILS VALUES (1,DATE '2026-01-01',1000.10,20.11,NULL,1,1);

INSERT INTO CUSTOMER_SERVICE VALUES (1,'Prashuk','Ajmera');

INSERT INTO FEEDBACK VALUES (1,'Good service','prashuk@gmail.com',1,1,1);

INSERT INTO OWNS VALUES (1,1);

INSERT INTO OWNER_TAXI VALUES (1,1);

INSERT INTO INDIVIDUAL VALUES (123,'Abhi Owner',1);

INSERT INTO TAXI_SERVICE_COMPANY VALUES (1,'Abhi Taxi Company',1);



--PROCEDURE: BOOK TAXI


CREATE OR REPLACE PROCEDURE BOOK_TAXI
(
    p_name       IN VARCHAR2,
    p_address    IN VARCHAR2,
    p_contact    IN VARCHAR2,
    p_taxi_model IN VARCHAR2,
    p_gender     IN VARCHAR2,
    p_advance    IN NUMBER
)
AS
v_user_id NUMBER;
v_trip_id NUMBER;
v_bill_no NUMBER;
v_taxi_id NUMBER;
v_driver_id NUMBER;

BEGIN

--Generate new IDs
SELECT NVL(MAX(Usr_id),0)+1 INTO v_user_id FROM USER_TBL;
SELECT NVL(MAX(Trip_id),0)+1 INTO v_trip_id FROM TRIP_DETAILS;
SELECT NVL(MAX(Bill_no),0)+1 INTO v_bill_no FROM BILL_DETAILS;

--Find available taxi
SELECT Taxi_id,Driver_id INTO v_taxi_id,v_driver_id
FROM TAXI
WHERE Status='Available' AND Taxi_Model=p_taxi_model
FETCH FIRST 1 ROW ONLY;

--Insert user
INSERT INTO USER_TBL
VALUES(v_user_id,p_name,NULL,p_contact,p_gender,p_address,v_taxi_id);

--Insert trip
INSERT INTO TRIP_DETAILS
VALUES(v_trip_id,SYSDATE,50,v_driver_id,v_user_id,v_taxi_id,SYSDATE,NULL);

--Insert bill
INSERT INTO BILL_DETAILS
VALUES(v_bill_no,NULL,p_advance,NULL,NULL,v_user_id,v_trip_id);

END;
/
 


--PROCEDURE: END TRIP


CREATE OR REPLACE PROCEDURE TRIP_END
(
    p_trip_id IN NUMBER,
    p_discount IN NUMBER
)
AS
v_hours NUMBER;

BEGIN

--Calculate trip duration
SELECT (SYSDATE-Strt_time)*24
INTO v_hours
FROM TRIP_DETAILS WHERE Trip_id=p_trip_id;

--Update trip end
UPDATE TRIP_DETAILS
SET End_time=SYSDATE
WHERE Trip_id=p_trip_id;

--Update bill
UPDATE BILL_DETAILS
SET Bill_date=SYSDATE,
Discount_amt=p_discount,
Total_amt=(v_hours*15)-p_discount
WHERE Trip_id=p_trip_id;

END;
/
 


--TRIGGER: UPDATE DRIVER RATING


CREATE OR REPLACE TRIGGER UPDATE_DRIVER_RATING
AFTER INSERT ON FEEDBACK
FOR EACH ROW
WHEN (NEW.Message LIKE '%Bad Driver%')

DECLARE
v_driver_id NUMBER;

BEGIN

SELECT Driver_id
INTO v_driver_id
FROM TRIP_DETAILS WHERE Trip_id=:NEW.Trip_id;

UPDATE DRIVER
SET Rating=Rating-1
WHERE Driver_id=v_driver_id;

END;
/
 


--TRIGGER: UPDATE NUMBER OF CARS OWNED


CREATE OR REPLACE TRIGGER ADD_NO_OF_CARS
BEFORE INSERT OR UPDATE ON OWNS
FOR EACH ROW

DECLARE
v_count NUMBER;

BEGIN

SELECT COUNT(*)
INTO v_count
FROM OWNER_TAXI
WHERE Owner_id=:NEW.Owner_id;

:NEW.No_Cars:=v_count;

END;
/