# Car-Taxi-Agency-SQL-Database

# Taxi Booking Database System

## Overview

This project implements a **Taxi Booking Database System** using SQL.
The system models the basic operations of a taxi service, including:

* Managing drivers and taxis
* Storing user information
* Recording trip details
* Generating bills for trips
* Collecting customer feedback
* Managing taxi ownership

The database also includes **stored procedures** and **triggers** to automate common operations such as booking taxis, ending trips, and updating driver ratings.

---

# Database Structure

The database consists of **11 tables**.

## 1. DRIVER

Stores information about taxi drivers.

Attributes:

* `Driver_id` – unique identifier for each driver
* `F_name`, `L_name` – driver name
* `Gender` – gender of the driver
* `Contact_no` – contact number
* `Rating` – performance rating of the driver
* `Age` – age of the driver

---

## 2. TAXI

Stores information about taxis.

Attributes:

* `Taxi_id` – unique taxi identifier
* `Registration_no` – vehicle registration number
* `Taxi_Model` – model of the taxi
* `Taxi_Year` – manufacturing year
* `Taxi_type` – type of taxi (SUV, Sedan, etc.)
* `Status` – availability status
* `Driver_id` – assigned driver

---

## 3. USER_TBL

Stores information about users who book taxis.

Attributes:

* `Usr_id` – unique user identifier
* `F_name`, `L_name` – user name
* `Contact_no` – contact number
* `Gender` – gender of the user
* `Address` – user address
* `Taxi_id` – taxi assigned to the user

---

## 4. TRIP_DETAILS

Stores information about trips taken by users.

Attributes:

* `Trip_id` – unique trip identifier
* `Trip_date` – date of trip
* `Trip_amt` – trip charge
* `Driver_id` – driver assigned to the trip
* `Usr_id` – user taking the trip
* `Taxi_id` – taxi used
* `Strt_time` – trip start time
* `End_time` – trip end time

---

## 5. BILL_DETAILS

Stores billing information for trips.

Attributes:

* `Bill_no` – unique bill number
* `Bill_date` – date of billing
* `Advance_amt` – advance payment
* `Discount_amt` – discount applied
* `Total_amt` – final amount to pay
* `Usr_id` – user identifier
* `Trip_id` – associated trip

---

## 6. CUSTOMER_SERVICE

Stores customer service employee details.

Attributes:

* `Emp_id` – employee identifier
* `F_name`, `L_name` – employee name

---

## 7. FEEDBACK

Stores feedback provided by users after trips.

Attributes:

* `Fbk_id` – feedback identifier
* `Message` – feedback message
* `Email` – user email
* `Emp_id` – customer service employee handling feedback
* `Usr_id` – user identifier
* `Trip_id` – related trip

---

## 8. OWNS

Stores owner information for taxis.

Attributes:

* `Owner_id` – owner identifier
* `No_Cars` – number of cars owned

---

## 9. OWNER_TAXI

Maps taxi owners to taxis.

Attributes:

* `Owner_id`
* `Taxi_id`

Primary key: `(Owner_id, Taxi_id)`

---

## 10. INDIVIDUAL

Stores information for individual taxi owners.

Attributes:

* `Ssn` – social security number
* `Name` – owner name
* `Owner_id` – associated owner record

---

## 11. TAXI_SERVICE_COMPANY

Stores taxi company owners.

Attributes:

* `Tsc_id` – company identifier
* `Tsc_name` – company name
* `Owner_id` – owner identifier

---

# Stored Procedures

## 1. BOOK_TAXI

This procedure handles the taxi booking process.

Steps performed:

1. Generates new user, trip, and bill IDs.
2. Finds an available taxi with the requested model.
3. Creates a new user record.
4. Creates a trip record.
5. Generates a billing record.

Parameters:

* User name
* Address
* Contact number
* Taxi model
* Gender
* Advance payment

---

## 2. TRIP_END

This procedure ends a trip and calculates the final bill.

Steps performed:

1. Calculates trip duration.
2. Updates trip end time.
3. Calculates the total bill using trip duration and discount.

---

# Triggers

## 1. UPDATE_DRIVER_RATING

This trigger executes **after feedback is inserted**.

If the feedback message contains **"Bad Driver"**, the trigger:

* Finds the driver associated with the trip
* Decreases the driver's rating by 1

---

## 2. ADD_NO_OF_CARS

This trigger runs **before insert or update on OWNS**.

It automatically updates the `No_Cars` attribute by counting the number of taxis owned by the owner.

---

# Key Features

* Relational schema with **foreign key constraints**
* Automated operations using **stored procedures**
* Event-driven updates using **triggers**
* Support for both **individual owners and taxi companies**
* Tracks **users, trips, billing, and feedback**

---

# Technologies Used

* SQL
* Oracle SQL / PL-SQL
* Relational Database Design
