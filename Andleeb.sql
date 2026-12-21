IF DB_ID('AirlineReservationDB') IS NULL
    CREATE DATABASE AirlineReservationDB;
GO

USE AirlineReservationDB;
GO

CREATE TABLE Airline (
    AirlineID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    AirlineName          NVARCHAR(100) NOT NULL,
    IATACode             CHAR(2) NOT NULL UNIQUE,
    Country              NVARCHAR(50) NOT NULL,
    ContactEmail         NVARCHAR(100) NOT NULL CHECK (ContactEmail LIKE '%_@__%.__%')
);

CREATE TABLE Airport (
    AirportID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    AirportName          NVARCHAR(150) NOT NULL,
    IATACode             CHAR(3) NOT NULL UNIQUE,
    City                 NVARCHAR(100) NOT NULL,
    Country              NVARCHAR(100) NOT NULL
);
CREATE TABLE AircraftModel (
    ModelID              INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Manufacturer         NVARCHAR(100) NOT NULL,
    ModelName            NVARCHAR(100) NOT NULL,
    Capacity             INT NOT NULL CHECK (Capacity > 0)
);
CREATE TABLE Aircraft (
    AircraftID           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    AirlineID            INT NOT NULL REFERENCES Airline(AirlineID),
    ModelID              INT NOT NULL REFERENCES AircraftModel(ModelID),
    RegistrationNo       NVARCHAR(20) NOT NULL UNIQUE,
    AircraftStatus       NVARCHAR(20) NOT NULL CHECK (AircraftStatus IN ('Active', 'Maintenance', 'Grounded', 'Retired'))
);

CREATE TABLE Route (
    RouteID              INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DepartureAirportID   INT NOT NULL REFERENCES Airport(AirportID),
    ArrivalAirportID     INT NOT NULL REFERENCES Airport(AirportID),
    DistanceKM           DECIMAL(8,2) NOT NULL CHECK (DistanceKM > 0),
    CHECK (DepartureAirportID <> ArrivalAirportID),
    UNIQUE (DepartureAirportID, ArrivalAirportID)
);
CREATE TABLE Flight (
    FlightID             INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    AirlineID            INT NOT NULL REFERENCES Airline(AirlineID),
    RouteID              INT NOT NULL REFERENCES Route(RouteID),
    AircraftID           INT NOT NULL REFERENCES Aircraft(AircraftID),
    DepartureDateTime    DATETIME2(0) NOT NULL,
    ArrivalDateTime      DATETIME2(0) NOT NULL,
    FlightStatus         NVARCHAR(20) NOT NULL CHECK (FlightStatus IN ('Scheduled', 'Boarding', 'Departed', 'Arrived', 'Delayed', 'Cancelled')),
    CHECK (ArrivalDateTime > DepartureDateTime)
);
CREATE TABLE CrewMember (
    CrewID               INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    AirlineID            INT NOT NULL REFERENCES Airline(AirlineID),
    FullName             NVARCHAR(100) NOT NULL,
    Role                 NVARCHAR(50) NOT NULL CHECK (Role IN ('Captain', 'First Officer', 'Purser', 'Flight Attendant', 'Flight Engineer')),
    LicenseNumber        NVARCHAR(50) NOT NULL UNIQUE,
    EmploymentStatus     NVARCHAR(20) NOT NULL CHECK (EmploymentStatus IN ('Active', 'On Leave', 'Suspended', 'Terminated'))
);

CREATE TABLE FlightCrewAssignment (
    FlightID             INT NOT NULL REFERENCES Flight(FlightID),
    CrewID               INT NOT NULL REFERENCES CrewMember(CrewID),
    AssignedRole         NVARCHAR(50) NOT NULL,
    PRIMARY KEY (FlightID, CrewID)
);


CREATE TABLE Seat (
    SeatID               INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    AircraftID           INT NOT NULL REFERENCES Aircraft(AircraftID),
    SeatNumber           VARCHAR(10) NOT NULL,
    CabinClass           NVARCHAR(20) NOT NULL CHECK (CabinClass IN ('Economy', 'Business', 'First Class')),
    UNIQUE (AircraftID, SeatNumber)
);

CREATE TABLE FareClass (
    FareClassID          INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ClassName            NVARCHAR(50) NOT NULL UNIQUE,
    BaggageAllowance     INT NOT NULL CHECK (BaggageAllowance >= 0),
    Refundable           BIT NOT NULL
);


CREATE TABLE Passenger (
    PassengerID          INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FullName             NVARCHAR(100) NOT NULL,
    Email                NVARCHAR(100) NOT NULL,
    Phone                NVARCHAR(30) NOT NULL,
    PassportNumber       NVARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE Booking (
    BookingID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    BookingReference     VARCHAR(10) NOT NULL UNIQUE,
    BookingDate          DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    BookingStatus        NVARCHAR(20) NOT NULL CHECK (BookingStatus IN ('Confirmed', 'Pending', 'Cancelled', 'Completed')),
    ContactEmail         NVARCHAR(100) NOT NULL
);

CREATE TABLE BookingPassenger (
    BookingID            INT NOT NULL REFERENCES Booking(BookingID),
    PassengerID          INT NOT NULL REFERENCES Passenger(PassengerID),
    PRIMARY KEY (BookingID, PassengerID)
);

CREATE TABLE Ticket (
    TicketID             INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    BookingID            INT NOT NULL,
    PassengerID          INT NOT NULL,
    FlightID             INT NOT NULL REFERENCES Flight(FlightID),
    SeatID               INT NOT NULL REFERENCES Seat(SeatID),
    FareClassID          INT NOT NULL REFERENCES FareClass(FareClassID),
    TicketNumber         VARCHAR(20) NOT NULL UNIQUE,
    TicketPrice          DECIMAL(10,2) NOT NULL CHECK (TicketPrice >= 0),
    TicketStatus         NVARCHAR(20) NOT NULL CHECK (TicketStatus IN ('Issued', 'Confirmed', 'Checked-in', 'Boarded', 'Cancelled', 'Refunded')),
    FOREIGN KEY (BookingID, PassengerID) REFERENCES BookingPassenger (BookingID, PassengerID)
);

CREATE TABLE Payment (
    PaymentID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    BookingID            INT NOT NULL REFERENCES Booking(BookingID),
    Amount               DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentMethod        NVARCHAR(30) NOT NULL CHECK (PaymentMethod IN ('Credit Card', 'Debit Card', 'Bank Transfer', 'PayPal', 'Digital Wallet')),
    PaymentDate          DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    PaymentStatus        NVARCHAR(20) NOT NULL CHECK (PaymentStatus IN ('Pending', 'Completed', 'Failed', 'Refunded')),
    TransactionReference VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Cancellation (
    CancellationID       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TicketID             INT NOT NULL UNIQUE REFERENCES Ticket(TicketID),
    CancellationDate     DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    Reason               NVARCHAR(255) NOT NULL,
    CancellationStatus   NVARCHAR(20) NOT NULL CHECK (CancellationStatus IN ('Requested', 'Approved', 'Processed', 'Rejected'))
);
CREATE TABLE Refund (
    RefundID             INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CancellationID       INT NOT NULL UNIQUE REFERENCES Cancellation(CancellationID),
    RefundAmount         DECIMAL(10,2) NOT NULL CHECK (RefundAmount >= 0),
    RefundDate           DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    RefundStatus         NVARCHAR(20) NOT NULL CHECK (RefundStatus IN ('Pending', 'Processed', 'Failed'))
);

CREATE TABLE Baggage (
    BaggageID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TicketID             INT NOT NULL REFERENCES Ticket(TicketID),
    WeightKG             DECIMAL(5,2) NOT NULL CHECK (WeightKG > 0),
    BaggageType          NVARCHAR(30) NOT NULL CHECK (BaggageType IN ('Checked', 'Cabin', 'Oversized', 'Excess')),
    BaggageFee           DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (BaggageFee >= 0),
    BaggageStatus        NVARCHAR(20) NOT NULL CHECK (BaggageStatus IN ('Checked-in', 'Loaded', 'In Transit', 'Claimed', 'Lost'))
);

CREATE NONCLUSTERED INDEX IX_Flight_Route_Departure ON Flight (RouteID, DepartureDateTime) INCLUDE (FlightStatus, AircraftID);

CREATE NONCLUSTERED INDEX IX_Flight_Status ON Flight (FlightStatus) INCLUDE (FlightID, RouteID, DepartureDateTime);

CREATE NONCLUSTERED INDEX IX_Ticket_FlightID_Status ON Ticket (FlightID, TicketStatus) INCLUDE (TicketPrice, SeatID, PassengerID);

CREATE NONCLUSTERED INDEX IX_Ticket_BookingID ON Ticket (BookingID);

CREATE NONCLUSTERED INDEX IX_Ticket_PassengerID ON Ticket (PassengerID);

CREATE NONCLUSTERED INDEX IX_Payment_Booking_Status ON Payment (BookingID, PaymentStatus) INCLUDE (Amount);

CREATE NONCLUSTERED INDEX IX_Seat_AircraftID ON Seat (AircraftID);

CREATE NONCLUSTERED INDEX IX_FlightCrewAssignment_CrewID ON FlightCrewAssignment (CrewID);

CREATE NONCLUSTERED INDEX IX_Baggage_TicketID ON Baggage (TicketID);



ALTER TABLE Passenger ADD EmergencyContact NVARCHAR(50) NULL;
GO
ALTER TABLE Passenger ALTER COLUMN EmergencyContact NVARCHAR(100) NULL;
GO
ALTER TABLE Passenger DROP COLUMN EmergencyContact;

SET IDENTITY_INSERT Airline ON;

SELECT name
FROM sys.tables
ORDER BY name;







INSERT INTO Airline (AirlineID, AirlineName, IATACode, Country, ContactEmail) VALUES
    (1, 'Pakistan International Airlines', 'PK', 'Pakistan', 'support@piac.aero'),
    (2, 'Emirates', 'EK', 'United Arab Emirates', 'contact@emirates.com'),
    (3, 'Qatar Airways', 'QR', 'Qatar', 'care@qatarairways.com'),
    (4, 'British Airways', 'BA', 'United Kingdom', 'customer@britishairways.com'),
    (5, 'Saudia', 'SV', 'Saudi Arabia', 'guestrelations@saudia.com');

SET IDENTITY_INSERT Airline OFF;

SET IDENTITY_INSERT Airport ON;

INSERT INTO Airport (AirportID, AirportName, IATACode, City, Country) VALUES
    (1, 'Allama Iqbal International Airport', 'LHE', 'Lahore', 'Pakistan'),
    (2, 'Jinnah International Airport', 'KHI', 'Karachi', 'Pakistan'),
    (3, 'Islamabad International Airport', 'ISB', 'Islamabad', 'Pakistan'),
    (4, 'Bacha Khan International Airport', 'PEW', 'Peshawar', 'Pakistan'),
    (5, 'Multan International Airport', 'MUX', 'Multan', 'Pakistan'),
    (6, 'Dubai International Airport', 'DXB', 'Dubai', 'United Arab Emirates'),
    (7, 'Hamad International Airport', 'DOH', 'Doha', 'Qatar'),
    (8, 'King Abdulaziz International Airport', 'JED', 'Jeddah', 'Saudi Arabia'),
    (9, 'King Khalid International Airport', 'RUH', 'Riyadh', 'Saudi Arabia'),
    (10, 'London Heathrow Airport', 'LHR', 'London', 'United Kingdom'),
    (11, 'John F. Kennedy International Airport', 'JFK', 'New York', 'United States'),
    (12, 'Istanbul Airport', 'IST', 'Istanbul', 'Turkey'),
    (13, 'Singapore Changi Airport', 'SIN', 'Singapore', 'Singapore'),
    (14, 'Suvarnabhumi Airport', 'BKK', 'Bangkok', 'Thailand'),
    (15, 'Toronto Pearson International Airport', 'YYZ', 'Toronto', 'Canada'),
    (16, 'Frankfurt Airport', 'FRA', 'Frankfurt', 'Germany'),
    (17, 'Paris Charles de Gaulle Airport', 'CDG', 'Paris', 'France');


SET IDENTITY_INSERT Airport OFF;

SET IDENTITY_INSERT AircraftModel ON;


INSERT INTO AircraftModel (ModelID, Manufacturer, ModelName, Capacity) VALUES
    (1, 'Boeing', '777-300ER', 396),
    (2, 'Boeing', '737-800', 189),
    (3, 'Airbus', 'A320-200', 180),
    (4, 'Airbus', 'A350-900', 325),
    (5, 'Boeing', '787-9 Dreamliner', 290),
    (6, 'Airbus', 'A380-800', 525),
    (7, 'Embraer', 'E190', 114);


SET IDENTITY_INSERT AircraftModel OFF;

SET IDENTITY_INSERT Aircraft ON;


INSERT INTO Aircraft (AircraftID, AirlineID, ModelID, RegistrationNo, AircraftStatus) VALUES
    (1, 1, 1, 'AP-BAA1', 'Active'),
    (2, 1, 2, 'AP-BAB2', 'Active'),
    (3, 1, 3, 'AP-BAC3', 'Active'),
    (4, 1, 4, 'AP-BAD4', 'Active'),
    (5, 1, 5, 'AP-BAE5', 'Active'),
    (6, 2, 2, 'A6-EBA1', 'Active'),
    (7, 2, 3, 'A6-EBB2', 'Maintenance'),
    (8, 2, 4, 'A6-EBC3', 'Active'),
    (9, 2, 5, 'A6-EBD4', 'Active'),
    (10, 2, 6, 'A6-EBE5', 'Active'),
    (11, 3, 3, 'A7-BCA1', 'Active'),
    (12, 3, 4, 'A7-BCB2', 'Active'),
    (13, 3, 5, 'A7-BCC3', 'Active'),
    (14, 3, 6, 'A7-BCD4', 'Active'),
    (15, 3, 7, 'A7-BCE5', 'Maintenance'),
    (16, 4, 4, 'G-ZBDA1', 'Active'),
    (17, 4, 5, 'G-ZBDB2', 'Active'),
    (18, 4, 6, 'G-ZBDC3', 'Active'),
    (19, 4, 7, 'G-ZBDD4', 'Active'),
    (20, 4, 1, 'G-ZBDE5', 'Active'),
    (21, 5, 5, 'HZ-AEA1', 'Active'),
    (22, 5, 6, 'HZ-AEB2', 'Grounded'),
    (23, 5, 7, 'HZ-AEC3', 'Active'),
    (24, 5, 1, 'HZ-AED4', 'Active'),
    (25, 5, 2, 'HZ-AEE5', 'Active');

SET IDENTITY_INSERT Aircraft OFF;

SET IDENTITY_INSERT Route ON;

INSERT INTO Route (RouteID, DepartureAirportID, ArrivalAirportID, DistanceKM) VALUES
    (1, 1, 2, 1020.5),
    (2, 2, 1, 1020.5),
    (3, 3, 2, 1140.0),
    (4, 2, 3, 1140.0),
    (5, 1, 3, 270.25),
    (6, 3, 1, 270.25),
    (7, 4, 2, 1100.0),
    (8, 2, 4, 1100.0),
    (9, 5, 2, 730.0),
    (10, 2, 5, 730.0),
    (11, 1, 6, 1980.0),
    (12, 6, 1, 1980.0),
    (13, 2, 6, 1920.0),
    (14, 6, 2, 1920.0),
    (15, 3, 6, 1930.0),
    (16, 6, 3, 1930.0),
    (17, 1, 7, 2050.0),
    (18, 7, 1, 2050.0),
    (19, 2, 7, 2010.0),
    (20, 7, 2, 2010.0),
    (21, 1, 8, 3600.0),
    (22, 8, 1, 3600.0),
    (23, 3, 8, 3550.0),
    (24, 8, 3, 3550.0),
    (25, 1, 9, 3100.0),
    (26, 9, 1, 3100.0),
    (27, 3, 10, 6050.0),
    (28, 10, 3, 6050.0),
    (29, 1, 10, 6280.0),
    (30, 10, 1, 6280.0),
    (31, 6, 10, 5500.0),
    (32, 10, 6, 5500.0),
    (33, 10, 11, 5560.0),
    (34, 11, 10, 5560.0),
    (35, 6, 11, 11000.0),
    (36, 11, 6, 11000.0),
    (37, 7, 11, 10800.0),
    (38, 11, 7, 10800.0),
    (39, 1, 14, 3400.0),
    (40, 14, 1, 3400.0);

SET IDENTITY_INSERT Route OFF;

SET IDENTITY_INSERT FareClass ON;


INSERT INTO FareClass (FareClassID, ClassName, BaggageAllowance, Refundable) VALUES
    (1, 'Economy', 23, 0),
    (2, 'Premium Economy', 32, 1),
    (3, 'Business', 40, 1),
    (4, 'First Class', 50, 1);

SET IDENTITY_INSERT FareClass OFF;

SET IDENTITY_INSERT Seat ON;

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (1, 1, '1A', 'First Class'),
    (2, 1, '1B', 'First Class'),
    (3, 1, '2A', 'Business'),
    (4, 1, '2B', 'Business'),
    (5, 1, '2C', 'Business'),
    (6, 1, '2D', 'Business'),
    (7, 1, '3A', 'Business'),
    (8, 1, '3B', 'Business'),
    (9, 1, '3C', 'Business'),
    (10, 1, '3D', 'Business'),
    (11, 1, '4A', 'Business'),
    (12, 1, '4B', 'Business'),
    (13, 1, '4C', 'Business'),
    (14, 1, '4D', 'Business'),
    (15, 1, '5A', 'Economy'),
    (16, 1, '5B', 'Economy'),
    (17, 1, '5C', 'Economy'),
    (18, 1, '5D', 'Economy'),
    (19, 1, '5E', 'Economy'),
    (20, 1, '6A', 'Economy'),
    (21, 1, '6B', 'Economy'),
    (22, 1, '6C', 'Economy'),
    (23, 1, '6D', 'Economy'),
    (24, 1, '6E', 'Economy'),
    (25, 2, '1A', 'First Class'),
    (26, 2, '1B', 'First Class'),
    (27, 2, '2A', 'Business'),
    (28, 2, '2B', 'Business'),
    (29, 2, '2C', 'Business'),
    (30, 2, '2D', 'Business'),
    (31, 2, '3A', 'Business'),
    (32, 2, '3B', 'Business'),
    (33, 2, '3C', 'Business'),
    (34, 2, '3D', 'Business'),
    (35, 2, '4A', 'Business'),
    (36, 2, '4B', 'Business'),
    (37, 2, '4C', 'Business'),
    (38, 2, '4D', 'Business'),
    (39, 2, '5A', 'Economy'),
    (40, 2, '5B', 'Economy'),
    (41, 2, '5C', 'Economy'),
    (42, 2, '5D', 'Economy'),
    (43, 2, '5E', 'Economy'),
    (44, 2, '6A', 'Economy'),
    (45, 2, '6B', 'Economy'),
    (46, 2, '6C', 'Economy'),
    (47, 2, '6D', 'Economy'),
    (48, 2, '6E', 'Economy'),
    (49, 3, '1A', 'First Class'),
    (50, 3, '1B', 'First Class');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (51, 3, '2A', 'Business'),
    (52, 3, '2B', 'Business'),
    (53, 3, '2C', 'Business'),
    (54, 3, '2D', 'Business'),
    (55, 3, '3A', 'Business'),
    (56, 3, '3B', 'Business'),
    (57, 3, '3C', 'Business'),
    (58, 3, '3D', 'Business'),
    (59, 3, '4A', 'Business'),
    (60, 3, '4B', 'Business'),
    (61, 3, '4C', 'Business'),
    (62, 3, '4D', 'Business'),
    (63, 3, '5A', 'Economy'),
    (64, 3, '5B', 'Economy'),
    (65, 3, '5C', 'Economy'),
    (66, 3, '5D', 'Economy'),
    (67, 3, '5E', 'Economy'),
    (68, 3, '6A', 'Economy'),
    (69, 3, '6B', 'Economy'),
    (70, 3, '6C', 'Economy'),
    (71, 3, '6D', 'Economy'),
    (72, 3, '6E', 'Economy'),
    (73, 4, '1A', 'First Class'),
    (74, 4, '1B', 'First Class'),
    (75, 4, '2A', 'Business'),
    (76, 4, '2B', 'Business'),
    (77, 4, '2C', 'Business'),
    (78, 4, '2D', 'Business'),
    (79, 4, '3A', 'Business'),
    (80, 4, '3B', 'Business'),
    (81, 4, '3C', 'Business'),
    (82, 4, '3D', 'Business'),
    (83, 4, '4A', 'Business'),
    (84, 4, '4B', 'Business'),
    (85, 4, '4C', 'Business'),
    (86, 4, '4D', 'Business'),
    (87, 4, '5A', 'Economy'),
    (88, 4, '5B', 'Economy'),
    (89, 4, '5C', 'Economy'),
    (90, 4, '5D', 'Economy'),
    (91, 4, '5E', 'Economy'),
    (92, 4, '6A', 'Economy'),
    (93, 4, '6B', 'Economy'),
    (94, 4, '6C', 'Economy'),
    (95, 4, '6D', 'Economy'),
    (96, 4, '6E', 'Economy'),
    (97, 5, '1A', 'First Class'),
    (98, 5, '1B', 'First Class'),
    (99, 5, '2A', 'Business'),
    (100, 5, '2B', 'Business');


INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (101, 5, '2C', 'Business'),
    (102, 5, '2D', 'Business'),
    (103, 5, '3A', 'Business'),
    (104, 5, '3B', 'Business'),
    (105, 5, '3C', 'Business'),
    (106, 5, '3D', 'Business'),
    (107, 5, '4A', 'Business'),
    (108, 5, '4B', 'Business'),
    (109, 5, '4C', 'Business'),
    (110, 5, '4D', 'Business'),
    (111, 5, '5A', 'Economy'),
    (112, 5, '5B', 'Economy'),
    (113, 5, '5C', 'Economy'),
    (114, 5, '5D', 'Economy'),
    (115, 5, '5E', 'Economy'),
    (116, 5, '6A', 'Economy'),
    (117, 5, '6B', 'Economy'),
    (118, 5, '6C', 'Economy'),
    (119, 5, '6D', 'Economy'),
    (120, 5, '6E', 'Economy'),
    (121, 6, '1A', 'First Class'),
    (122, 6, '1B', 'First Class'),
    (123, 6, '2A', 'Business'),
    (124, 6, '2B', 'Business'),
    (125, 6, '2C', 'Business'),
    (126, 6, '2D', 'Business'),
    (127, 6, '3A', 'Business'),
    (128, 6, '3B', 'Business'),
    (129, 6, '3C', 'Business'),
    (130, 6, '3D', 'Business'),
    (131, 6, '4A', 'Business'),
    (132, 6, '4B', 'Business'),
    (133, 6, '4C', 'Business'),
    (134, 6, '4D', 'Business'),
    (135, 6, '5A', 'Economy'),
    (136, 6, '5B', 'Economy'),
    (137, 6, '5C', 'Economy'),
    (138, 6, '5D', 'Economy'),
    (139, 6, '5E', 'Economy'),
    (140, 6, '6A', 'Economy'),
    (141, 6, '6B', 'Economy'),
    (142, 6, '6C', 'Economy'),
    (143, 6, '6D', 'Economy'),
    (144, 6, '6E', 'Economy'),
    (145, 7, '1A', 'First Class'),
    (146, 7, '1B', 'First Class'),
    (147, 7, '2A', 'Business'),
    (148, 7, '2B', 'Business'),
    (149, 7, '2C', 'Business'),
    (150, 7, '2D', 'Business');


INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (151, 7, '3A', 'Business'),
    (152, 7, '3B', 'Business'),
    (153, 7, '3C', 'Business'),
    (154, 7, '3D', 'Business'),
    (155, 7, '4A', 'Business'),
    (156, 7, '4B', 'Business'),
    (157, 7, '4C', 'Business'),
    (158, 7, '4D', 'Business'),
    (159, 7, '5A', 'Economy'),
    (160, 7, '5B', 'Economy'),
    (161, 7, '5C', 'Economy'),
    (162, 7, '5D', 'Economy'),
    (163, 7, '5E', 'Economy'),
    (164, 7, '6A', 'Economy'),
    (165, 7, '6B', 'Economy'),
    (166, 7, '6C', 'Economy'),
    (167, 7, '6D', 'Economy'),
    (168, 7, '6E', 'Economy'),
    (169, 8, '1A', 'First Class'),
    (170, 8, '1B', 'First Class'),
    (171, 8, '2A', 'Business'),
    (172, 8, '2B', 'Business'),
    (173, 8, '2C', 'Business'),
    (174, 8, '2D', 'Business'),
    (175, 8, '3A', 'Business'),
    (176, 8, '3B', 'Business'),
    (177, 8, '3C', 'Business'),
    (178, 8, '3D', 'Business'),
    (179, 8, '4A', 'Business'),
    (180, 8, '4B', 'Business'),
    (181, 8, '4C', 'Business'),
    (182, 8, '4D', 'Business'),
    (183, 8, '5A', 'Economy'),
    (184, 8, '5B', 'Economy'),
    (185, 8, '5C', 'Economy'),
    (186, 8, '5D', 'Economy'),
    (187, 8, '5E', 'Economy'),
    (188, 8, '6A', 'Economy'),
    (189, 8, '6B', 'Economy'),
    (190, 8, '6C', 'Economy'),
    (191, 8, '6D', 'Economy'),
    (192, 8, '6E', 'Economy'),
    (193, 9, '1A', 'First Class'),
    (194, 9, '1B', 'First Class'),
    (195, 9, '2A', 'Business'),
    (196, 9, '2B', 'Business'),
    (197, 9, '2C', 'Business'),
    (198, 9, '2D', 'Business'),
    (199, 9, '3A', 'Business'),
    (200, 9, '3B', 'Business');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (201, 9, '3C', 'Business'),
    (202, 9, '3D', 'Business'),
    (203, 9, '4A', 'Business'),
    (204, 9, '4B', 'Business'),
    (205, 9, '4C', 'Business'),
    (206, 9, '4D', 'Business'),
    (207, 9, '5A', 'Economy'),
    (208, 9, '5B', 'Economy'),
    (209, 9, '5C', 'Economy'),
    (210, 9, '5D', 'Economy'),
    (211, 9, '5E', 'Economy'),
    (212, 9, '6A', 'Economy'),
    (213, 9, '6B', 'Economy'),
    (214, 9, '6C', 'Economy'),
    (215, 9, '6D', 'Economy'),
    (216, 9, '6E', 'Economy'),
    (217, 10, '1A', 'First Class'),
    (218, 10, '1B', 'First Class'),
    (219, 10, '2A', 'Business'),
    (220, 10, '2B', 'Business'),
    (221, 10, '2C', 'Business'),
    (222, 10, '2D', 'Business'),
    (223, 10, '3A', 'Business'),
    (224, 10, '3B', 'Business'),
    (225, 10, '3C', 'Business'),
    (226, 10, '3D', 'Business'),
    (227, 10, '4A', 'Business'),
    (228, 10, '4B', 'Business'),
    (229, 10, '4C', 'Business'),
    (230, 10, '4D', 'Business'),
    (231, 10, '5A', 'Economy'),
    (232, 10, '5B', 'Economy'),
    (233, 10, '5C', 'Economy'),
    (234, 10, '5D', 'Economy'),
    (235, 10, '5E', 'Economy'),
    (236, 10, '6A', 'Economy'),
    (237, 10, '6B', 'Economy'),
    (238, 10, '6C', 'Economy'),
    (239, 10, '6D', 'Economy'),
    (240, 10, '6E', 'Economy'),
    (241, 11, '1A', 'First Class'),
    (242, 11, '1B', 'First Class'),
    (243, 11, '2A', 'Business'),
    (244, 11, '2B', 'Business'),
    (245, 11, '2C', 'Business'),
    (246, 11, '2D', 'Business'),
    (247, 11, '3A', 'Business'),
    (248, 11, '3B', 'Business'),
    (249, 11, '3C', 'Business'),
    (250, 11, '3D', 'Business');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (251, 11, '4A', 'Business'),
    (252, 11, '4B', 'Business'),
    (253, 11, '4C', 'Business'),
    (254, 11, '4D', 'Business'),
    (255, 11, '5A', 'Economy'),
    (256, 11, '5B', 'Economy'),
    (257, 11, '5C', 'Economy'),
    (258, 11, '5D', 'Economy'),
    (259, 11, '5E', 'Economy'),
    (260, 11, '6A', 'Economy'),
    (261, 11, '6B', 'Economy'),
    (262, 11, '6C', 'Economy'),
    (263, 11, '6D', 'Economy'),
    (264, 11, '6E', 'Economy'),
    (265, 12, '1A', 'First Class'),
    (266, 12, '1B', 'First Class'),
    (267, 12, '2A', 'Business'),
    (268, 12, '2B', 'Business'),
    (269, 12, '2C', 'Business'),
    (270, 12, '2D', 'Business'),
    (271, 12, '3A', 'Business'),
    (272, 12, '3B', 'Business'),
    (273, 12, '3C', 'Business'),
    (274, 12, '3D', 'Business'),
    (275, 12, '4A', 'Business'),
    (276, 12, '4B', 'Business'),
    (277, 12, '4C', 'Business'),
    (278, 12, '4D', 'Business'),
    (279, 12, '5A', 'Economy'),
    (280, 12, '5B', 'Economy'),
    (281, 12, '5C', 'Economy'),
    (282, 12, '5D', 'Economy'),
    (283, 12, '5E', 'Economy'),
    (284, 12, '6A', 'Economy'),
    (285, 12, '6B', 'Economy'),
    (286, 12, '6C', 'Economy'),
    (287, 12, '6D', 'Economy'),
    (288, 12, '6E', 'Economy'),
    (289, 13, '1A', 'First Class'),
    (290, 13, '1B', 'First Class'),
    (291, 13, '2A', 'Business'),
    (292, 13, '2B', 'Business'),
    (293, 13, '2C', 'Business'),
    (294, 13, '2D', 'Business'),
    (295, 13, '3A', 'Business'),
    (296, 13, '3B', 'Business'),
    (297, 13, '3C', 'Business'),
    (298, 13, '3D', 'Business'),
    (299, 13, '4A', 'Business'),
    (300, 13, '4B', 'Business');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (301, 13, '4C', 'Business'),
    (302, 13, '4D', 'Business'),
    (303, 13, '5A', 'Economy'),
    (304, 13, '5B', 'Economy'),
    (305, 13, '5C', 'Economy'),
    (306, 13, '5D', 'Economy'),
    (307, 13, '5E', 'Economy'),
    (308, 13, '6A', 'Economy'),
    (309, 13, '6B', 'Economy'),
    (310, 13, '6C', 'Economy'),
    (311, 13, '6D', 'Economy'),
    (312, 13, '6E', 'Economy'),
    (313, 14, '1A', 'First Class'),
    (314, 14, '1B', 'First Class'),
    (315, 14, '2A', 'Business'),
    (316, 14, '2B', 'Business'),
    (317, 14, '2C', 'Business'),
    (318, 14, '2D', 'Business'),
    (319, 14, '3A', 'Business'),
    (320, 14, '3B', 'Business'),
    (321, 14, '3C', 'Business'),
    (322, 14, '3D', 'Business'),
    (323, 14, '4A', 'Business'),
    (324, 14, '4B', 'Business'),
    (325, 14, '4C', 'Business'),
    (326, 14, '4D', 'Business'),
    (327, 14, '5A', 'Economy'),
    (328, 14, '5B', 'Economy'),
    (329, 14, '5C', 'Economy'),
    (330, 14, '5D', 'Economy'),
    (331, 14, '5E', 'Economy'),
    (332, 14, '6A', 'Economy'),
    (333, 14, '6B', 'Economy'),
    (334, 14, '6C', 'Economy'),
    (335, 14, '6D', 'Economy'),
    (336, 14, '6E', 'Economy'),
    (337, 15, '1A', 'First Class'),
    (338, 15, '1B', 'First Class'),
    (339, 15, '2A', 'Business'),
    (340, 15, '2B', 'Business'),
    (341, 15, '2C', 'Business'),
    (342, 15, '2D', 'Business'),
    (343, 15, '3A', 'Business'),
    (344, 15, '3B', 'Business'),
    (345, 15, '3C', 'Business'),
    (346, 15, '3D', 'Business'),
    (347, 15, '4A', 'Business'),
    (348, 15, '4B', 'Business'),
    (349, 15, '4C', 'Business'),
    (350, 15, '4D', 'Business');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (351, 15, '5A', 'Economy'),
    (352, 15, '5B', 'Economy'),
    (353, 15, '5C', 'Economy'),
    (354, 15, '5D', 'Economy'),
    (355, 15, '5E', 'Economy'),
    (356, 15, '6A', 'Economy'),
    (357, 15, '6B', 'Economy'),
    (358, 15, '6C', 'Economy'),
    (359, 15, '6D', 'Economy'),
    (360, 15, '6E', 'Economy'),
    (361, 16, '1A', 'First Class'),
    (362, 16, '1B', 'First Class'),
    (363, 16, '2A', 'Business'),
    (364, 16, '2B', 'Business'),
    (365, 16, '2C', 'Business'),
    (366, 16, '2D', 'Business'),
    (367, 16, '3A', 'Business'),
    (368, 16, '3B', 'Business'),
    (369, 16, '3C', 'Business'),
    (370, 16, '3D', 'Business'),
    (371, 16, '4A', 'Business'),
    (372, 16, '4B', 'Business'),
    (373, 16, '4C', 'Business'),
    (374, 16, '4D', 'Business'),
    (375, 16, '5A', 'Economy'),
    (376, 16, '5B', 'Economy'),
    (377, 16, '5C', 'Economy'),
    (378, 16, '5D', 'Economy'),
    (379, 16, '5E', 'Economy'),
    (380, 16, '6A', 'Economy'),
    (381, 16, '6B', 'Economy'),
    (382, 16, '6C', 'Economy'),
    (383, 16, '6D', 'Economy'),
    (384, 16, '6E', 'Economy'),
    (385, 17, '1A', 'First Class'),
    (386, 17, '1B', 'First Class'),
    (387, 17, '2A', 'Business'),
    (388, 17, '2B', 'Business'),
    (389, 17, '2C', 'Business'),
    (390, 17, '2D', 'Business'),
    (391, 17, '3A', 'Business'),
    (392, 17, '3B', 'Business'),
    (393, 17, '3C', 'Business'),
    (394, 17, '3D', 'Business'),
    (395, 17, '4A', 'Business'),
    (396, 17, '4B', 'Business'),
    (397, 17, '4C', 'Business'),
    (398, 17, '4D', 'Business'),
    (399, 17, '5A', 'Economy'),
    (400, 17, '5B', 'Economy');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (401, 17, '5C', 'Economy'),
    (402, 17, '5D', 'Economy'),
    (403, 17, '5E', 'Economy'),
    (404, 17, '6A', 'Economy'),
    (405, 17, '6B', 'Economy'),
    (406, 17, '6C', 'Economy'),
    (407, 17, '6D', 'Economy'),
    (408, 17, '6E', 'Economy'),
    (409, 18, '1A', 'First Class'),
    (410, 18, '1B', 'First Class'),
    (411, 18, '2A', 'Business'),
    (412, 18, '2B', 'Business'),
    (413, 18, '2C', 'Business'),
    (414, 18, '2D', 'Business'),
    (415, 18, '3A', 'Business'),
    (416, 18, '3B', 'Business'),
    (417, 18, '3C', 'Business'),
    (418, 18, '3D', 'Business'),
    (419, 18, '4A', 'Business'),
    (420, 18, '4B', 'Business'),
    (421, 18, '4C', 'Business'),
    (422, 18, '4D', 'Business'),
    (423, 18, '5A', 'Economy'),
    (424, 18, '5B', 'Economy'),
    (425, 18, '5C', 'Economy'),
    (426, 18, '5D', 'Economy'),
    (427, 18, '5E', 'Economy'),
    (428, 18, '6A', 'Economy'),
    (429, 18, '6B', 'Economy'),
    (430, 18, '6C', 'Economy'),
    (431, 18, '6D', 'Economy'),
    (432, 18, '6E', 'Economy'),
    (433, 19, '1A', 'First Class'),
    (434, 19, '1B', 'First Class'),
    (435, 19, '2A', 'Business'),
    (436, 19, '2B', 'Business'),
    (437, 19, '2C', 'Business'),
    (438, 19, '2D', 'Business'),
    (439, 19, '3A', 'Business'),
    (440, 19, '3B', 'Business'),
    (441, 19, '3C', 'Business'),
    (442, 19, '3D', 'Business'),
    (443, 19, '4A', 'Business'),
    (444, 19, '4B', 'Business'),
    (445, 19, '4C', 'Business'),
    (446, 19, '4D', 'Business'),
    (447, 19, '5A', 'Economy'),
    (448, 19, '5B', 'Economy'),
    (449, 19, '5C', 'Economy'),
    (450, 19, '5D', 'Economy');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (451, 19, '5E', 'Economy'),
    (452, 19, '6A', 'Economy'),
    (453, 19, '6B', 'Economy'),
    (454, 19, '6C', 'Economy'),
    (455, 19, '6D', 'Economy'),
    (456, 19, '6E', 'Economy'),
    (457, 20, '1A', 'First Class'),
    (458, 20, '1B', 'First Class'),
    (459, 20, '2A', 'Business'),
    (460, 20, '2B', 'Business'),
    (461, 20, '2C', 'Business'),
    (462, 20, '2D', 'Business'),
    (463, 20, '3A', 'Business'),
    (464, 20, '3B', 'Business'),
    (465, 20, '3C', 'Business'),
    (466, 20, '3D', 'Business'),
    (467, 20, '4A', 'Business'),
    (468, 20, '4B', 'Business'),
    (469, 20, '4C', 'Business'),
    (470, 20, '4D', 'Business'),
    (471, 20, '5A', 'Economy'),
    (472, 20, '5B', 'Economy'),
    (473, 20, '5C', 'Economy'),
    (474, 20, '5D', 'Economy'),
    (475, 20, '5E', 'Economy'),
    (476, 20, '6A', 'Economy'),
    (477, 20, '6B', 'Economy'),
    (478, 20, '6C', 'Economy'),
    (479, 20, '6D', 'Economy'),
    (480, 20, '6E', 'Economy'),
    (481, 21, '1A', 'First Class'),
    (482, 21, '1B', 'First Class'),
    (483, 21, '2A', 'Business'),
    (484, 21, '2B', 'Business'),
    (485, 21, '2C', 'Business'),
    (486, 21, '2D', 'Business'),
    (487, 21, '3A', 'Business'),
    (488, 21, '3B', 'Business'),
    (489, 21, '3C', 'Business'),
    (490, 21, '3D', 'Business'),
    (491, 21, '4A', 'Business'),
    (492, 21, '4B', 'Business'),
    (493, 21, '4C', 'Business'),
    (494, 21, '4D', 'Business'),
    (495, 21, '5A', 'Economy'),
    (496, 21, '5B', 'Economy'),
    (497, 21, '5C', 'Economy'),
    (498, 21, '5D', 'Economy'),
    (499, 21, '5E', 'Economy'),
    (500, 21, '6A', 'Economy');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (501, 21, '6B', 'Economy'),
    (502, 21, '6C', 'Economy'),
    (503, 21, '6D', 'Economy'),
    (504, 21, '6E', 'Economy'),
    (505, 22, '1A', 'First Class'),
    (506, 22, '1B', 'First Class'),
    (507, 22, '2A', 'Business'),
    (508, 22, '2B', 'Business'),
    (509, 22, '2C', 'Business'),
    (510, 22, '2D', 'Business'),
    (511, 22, '3A', 'Business'),
    (512, 22, '3B', 'Business'),
    (513, 22, '3C', 'Business'),
    (514, 22, '3D', 'Business'),
    (515, 22, '4A', 'Business'),
    (516, 22, '4B', 'Business'),
    (517, 22, '4C', 'Business'),
    (518, 22, '4D', 'Business'),
    (519, 22, '5A', 'Economy'),
    (520, 22, '5B', 'Economy'),
    (521, 22, '5C', 'Economy'),
    (522, 22, '5D', 'Economy'),
    (523, 22, '5E', 'Economy'),
    (524, 22, '6A', 'Economy'),
    (525, 22, '6B', 'Economy'),
    (526, 22, '6C', 'Economy'),
    (527, 22, '6D', 'Economy'),
    (528, 22, '6E', 'Economy'),
    (529, 23, '1A', 'First Class'),
    (530, 23, '1B', 'First Class'),
    (531, 23, '2A', 'Business'),
    (532, 23, '2B', 'Business'),
    (533, 23, '2C', 'Business'),
    (534, 23, '2D', 'Business'),
    (535, 23, '3A', 'Business'),
    (536, 23, '3B', 'Business'),
    (537, 23, '3C', 'Business'),
    (538, 23, '3D', 'Business'),
    (539, 23, '4A', 'Business'),
    (540, 23, '4B', 'Business'),
    (541, 23, '4C', 'Business'),
    (542, 23, '4D', 'Business'),
    (543, 23, '5A', 'Economy'),
    (544, 23, '5B', 'Economy'),
    (545, 23, '5C', 'Economy'),
    (546, 23, '5D', 'Economy'),
    (547, 23, '5E', 'Economy'),
    (548, 23, '6A', 'Economy'),
    (549, 23, '6B', 'Economy'),
    (550, 23, '6C', 'Economy');

INSERT INTO Seat (SeatID, AircraftID, SeatNumber, CabinClass) VALUES
    (551, 23, '6D', 'Economy'),
    (552, 23, '6E', 'Economy'),
    (553, 24, '1A', 'First Class'),
    (554, 24, '1B', 'First Class'),
    (555, 24, '2A', 'Business'),
    (556, 24, '2B', 'Business'),
    (557, 24, '2C', 'Business'),
    (558, 24, '2D', 'Business'),
    (559, 24, '3A', 'Business'),
    (560, 24, '3B', 'Business'),
    (561, 24, '3C', 'Business'),
    (562, 24, '3D', 'Business'),
    (563, 24, '4A', 'Business'),
    (564, 24, '4B', 'Business'),
    (565, 24, '4C', 'Business'),
    (566, 24, '4D', 'Business'),
    (567, 24, '5A', 'Economy'),
    (568, 24, '5B', 'Economy'),
    (569, 24, '5C', 'Economy'),
    (570, 24, '5D', 'Economy'),
    (571, 24, '5E', 'Economy'),
    (572, 24, '6A', 'Economy'),
    (573, 24, '6B', 'Economy'),
    (574, 24, '6C', 'Economy'),
    (575, 24, '6D', 'Economy'),
    (576, 24, '6E', 'Economy'),
    (577, 25, '1A', 'First Class'),
    (578, 25, '1B', 'First Class'),
    (579, 25, '2A', 'Business'),
    (580, 25, '2B', 'Business'),
    (581, 25, '2C', 'Business'),
    (582, 25, '2D', 'Business'),
    (583, 25, '3A', 'Business'),
    (584, 25, '3B', 'Business'),
    (585, 25, '3C', 'Business'),
    (586, 25, '3D', 'Business'),
    (587, 25, '4A', 'Business'),
    (588, 25, '4B', 'Business'),
    (589, 25, '4C', 'Business'),
    (590, 25, '4D', 'Business'),
    (591, 25, '5A', 'Economy'),
    (592, 25, '5B', 'Economy'),
    (593, 25, '5C', 'Economy'),
    (594, 25, '5D', 'Economy'),
    (595, 25, '5E', 'Economy'),
    (596, 25, '6A', 'Economy'),
    (597, 25, '6B', 'Economy'),
    (598, 25, '6C', 'Economy'),
    (599, 25, '6D', 'Economy'),
    (600, 25, '6E', 'Economy');

SET IDENTITY_INSERT Seat OFF;

SET IDENTITY_INSERT CrewMember ON;


INSERT INTO CrewMember (CrewID, AirlineID, FullName, Role, LicenseNumber, EmploymentStatus) VALUES
    (1, 1, 'Hamza Abbasi', 'Captain', 'LIC-01-0001-CAP', 'Active'),
    (2, 1, 'Bilal Bhatti', 'Captain', 'LIC-01-0002-CAP', 'Active'),
    (3, 1, 'Zain Mirza', 'Captain', 'LIC-01-0003-CAP', 'Active'),
    (4, 1, 'Farhan Williams', 'First Officer', 'LIC-01-0004-FIR', 'Active'),
    (5, 1, 'Omar Miller', 'First Officer', 'LIC-01-0005-FIR', 'Active'),
    (6, 1, 'Usman Taylor', 'First Officer', 'LIC-01-0006-FIR', 'Active'),
    (7, 1, 'Saad Al-Ghamdi', 'Purser', 'LIC-01-0007-PUR', 'Active'),
    (8, 1, 'Ali Al-Dossari', 'Purser', 'LIC-01-0008-PUR', 'Active'),
    (9, 1, 'Hassan Al-Anzi', 'Purser', 'LIC-01-0009-PUR', 'Active'),
    (10, 1, 'Ahmed Chaudhry', 'Flight Attendant', 'LIC-01-0010-FLI', 'Active'),
    (11, 1, 'Tariq Siddiqui', 'Flight Attendant', 'LIC-01-0011-FLI', 'Active'),
    (12, 1, 'Mustafa Raza', 'Flight Attendant', 'LIC-01-0012-FLI', 'Active'),
    (13, 1, 'Rashid Johnson', 'Flight Attendant', 'LIC-01-0013-FLI', 'Active'),
    (14, 1, 'Adnan Jones', 'Flight Attendant', 'LIC-01-0014-FLI', 'On Leave'),
    (15, 1, 'Kamran Wilson', 'Flight Attendant', 'LIC-01-0015-FLI', 'Active'),
    (16, 2, 'Khalid Al-Otaibi', 'Captain', 'LIC-02-0016-CAP', 'Active'),
    (17, 2, 'Mansoor Al-Zahrani', 'Captain', 'LIC-02-0017-CAP', 'Active'),
    (18, 2, 'Nasir Al-Mutairi', 'Captain', 'LIC-02-0018-CAP', 'Active'),
    (19, 2, 'Irfan Malik', 'First Officer', 'LIC-02-0019-FIR', 'Active'),
    (20, 2, 'Shahid Qureshi', 'First Officer', 'LIC-02-0020-FIR', 'Active'),
    (21, 2, 'Ayesha Sheikh', 'First Officer', 'LIC-02-0021-FIR', 'Active'),
    (22, 2, 'Fatima Smith', 'Purser', 'LIC-02-0022-PUR', 'Active'),
    (23, 2, 'Zainab Brown', 'Purser', 'LIC-02-0023-PUR', 'Active'),
    (24, 2, 'Maryam Davis', 'Purser', 'LIC-02-0024-PUR', 'Active'),
    (25, 2, 'Sana Anderson', 'Flight Attendant', 'LIC-02-0025-FLI', 'Active'),
    (26, 2, 'Hira Al-Harbi', 'Flight Attendant', 'LIC-02-0026-FLI', 'Active'),
    (27, 2, 'Noor Al-Shehri', 'Flight Attendant', 'LIC-02-0027-FLI', 'Active'),
    (28, 2, 'Amna Khan', 'Flight Attendant', 'LIC-02-0028-FLI', 'Active'),
    (29, 2, 'Rabia Abbasi', 'Flight Attendant', 'LIC-02-0029-FLI', 'Active'),
    (30, 2, 'Sadia Bhatti', 'Flight Attendant', 'LIC-02-0030-FLI', 'Active'),
    (31, 3, 'Maria Mirza', 'Captain', 'LIC-03-0031-CAP', 'Active'),
    (32, 3, 'Nadia Williams', 'Captain', 'LIC-03-0032-CAP', 'Active'),
    (33, 3, 'Sarah Miller', 'Captain', 'LIC-03-0033-CAP', 'Active'),
    (34, 3, 'Bushra Taylor', 'First Officer', 'LIC-03-0034-FIR', 'Active'),
    (35, 3, 'Zara Al-Ghamdi', 'First Officer', 'LIC-03-0035-FIR', 'Active'),
    (36, 3, 'Mahnoor Al-Dossari', 'First Officer', 'LIC-03-0036-FIR', 'Active'),
    (37, 3, 'Sidra Al-Anzi', 'Purser', 'LIC-03-0037-PUR', 'Active'),
    (38, 3, 'Anum Chaudhry', 'Purser', 'LIC-03-0038-PUR', 'Active'),
    (39, 3, 'Kiran Siddiqui', 'Purser', 'LIC-03-0039-PUR', 'Active'),
    (40, 3, 'Samina Raza', 'Flight Attendant', 'LIC-03-0040-FLI', 'Active'),
    (41, 3, 'David Johnson', 'Flight Attendant', 'LIC-03-0041-FLI', 'Active'),
    (42, 3, 'James Jones', 'Flight Attendant', 'LIC-03-0042-FLI', 'Active'),
    (43, 3, 'Robert Wilson', 'Flight Attendant', 'LIC-03-0043-FLI', 'Active'),
    (44, 3, 'John Al-Otaibi', 'Flight Attendant', 'LIC-03-0044-FLI', 'Active'),
    (45, 3, 'Michael Al-Zahrani', 'Flight Attendant', 'LIC-03-0045-FLI', 'On Leave'),
    (46, 4, 'William Al-Mutairi', 'Captain', 'LIC-04-0046-CAP', 'Active'),
    (47, 4, 'Richard Malik', 'Captain', 'LIC-04-0047-CAP', 'Active'),
    (48, 4, 'Thomas Qureshi', 'Captain', 'LIC-04-0048-CAP', 'Active'),
    (49, 4, 'Charles Sheikh', 'First Officer', 'LIC-04-0049-FIR', 'Active'),
    (50, 4, 'Daniel Smith', 'First Officer', 'LIC-04-0050-FIR', 'Active');


INSERT INTO CrewMember (CrewID, AirlineID, FullName, Role, LicenseNumber, EmploymentStatus) VALUES
    (51, 4, 'Emma Brown', 'First Officer', 'LIC-04-0051-FIR', 'Active'),
    (52, 4, 'Olivia Davis', 'Purser', 'LIC-04-0052-PUR', 'Active'),
    (53, 4, 'Sophia Anderson', 'Purser', 'LIC-04-0053-PUR', 'Active'),
    (54, 4, 'Isabella Al-Harbi', 'Purser', 'LIC-04-0054-PUR', 'Active'),
    (55, 4, 'Mia Al-Shehri', 'Flight Attendant', 'LIC-04-0055-FLI', 'Active'),
    (56, 4, 'Emily Khan', 'Flight Attendant', 'LIC-04-0056-FLI', 'Active'),
    (57, 4, 'Charlotte Abbasi', 'Flight Attendant', 'LIC-04-0057-FLI', 'Active'),
    (58, 4, 'Amelia Bhatti', 'Flight Attendant', 'LIC-04-0058-FLI', 'Active'),
    (59, 4, 'Harper Mirza', 'Flight Attendant', 'LIC-04-0059-FLI', 'Active'),
    (60, 4, 'Evelyn Williams', 'Flight Attendant', 'LIC-04-0060-FLI', 'Active'),
    (61, 5, 'Fahad Miller', 'Captain', 'LIC-05-0061-CAP', 'Active'),
    (62, 5, 'Sultan Taylor', 'Captain', 'LIC-05-0062-CAP', 'Active'),
    (63, 5, 'Bandar Al-Ghamdi', 'Captain', 'LIC-05-0063-CAP', 'Active'),
    (64, 5, 'Nawaf Al-Dossari', 'First Officer', 'LIC-05-0064-FIR', 'Active'),
    (65, 5, 'Turki Al-Anzi', 'First Officer', 'LIC-05-0065-FIR', 'Active'),
    (66, 5, 'Abdulaziz Chaudhry', 'First Officer', 'LIC-05-0066-FIR', 'Active'),
    (67, 5, 'Majed Siddiqui', 'Purser', 'LIC-05-0067-PUR', 'Active'),
    (68, 5, 'Waleed Raza', 'Purser', 'LIC-05-0068-PUR', 'Active'),
    (69, 5, 'Rayan Johnson', 'Purser', 'LIC-05-0069-PUR', 'Active'),
    (70, 5, 'Saud Jones', 'Flight Attendant', 'LIC-05-0070-FLI', 'Active'),
    (71, 5, 'Layla Wilson', 'Flight Attendant', 'LIC-05-0071-FLI', 'Active'),
    (72, 5, 'Reem Al-Otaibi', 'Flight Attendant', 'LIC-05-0072-FLI', 'Active'),
    (73, 5, 'Noura Al-Zahrani', 'Flight Attendant', 'LIC-05-0073-FLI', 'Active'),
    (74, 5, 'Maha Al-Mutairi', 'Flight Attendant', 'LIC-05-0074-FLI', 'Active'),
    (75, 5, 'Huda Malik', 'Flight Attendant', 'LIC-05-0075-FLI', 'Active');


SET IDENTITY_INSERT CrewMember OFF;

SET IDENTITY_INSERT Flight ON;


INSERT INTO Flight (FlightID, AirlineID, RouteID, AircraftID, DepartureDateTime, ArrivalDateTime, FlightStatus) VALUES
    (1, 1, 1, 1, '2026-11-16 09:15:00', '2026-11-16 11:01:00', 'Arrived'),
    (2, 2, 2, 7, '2026-11-17 12:30:00', '2026-11-17 14:16:00', 'Arrived'),
    (3, 3, 3, 13, '2026-11-18 15:45:00', '2026-11-18 17:40:00', 'Departed'),
    (4, 4, 4, 19, '2026-11-19 18:00:00', '2026-11-19 19:55:00', 'Departed'),
    (5, 5, 5, 21, '2026-11-20 21:15:00', '2026-11-20 22:05:00', 'Scheduled'),
    (6, 1, 6, 1, '2026-11-22 00:30:00', '2026-11-22 01:20:00', 'Scheduled'),
    (7, 2, 7, 7, '2026-11-23 03:45:00', '2026-11-23 05:37:00', 'Scheduled'),
    (8, 3, 8, 13, '2026-11-23 06:00:00', '2026-11-23 07:52:00', 'Scheduled'),
    (9, 4, 9, 19, '2026-11-24 09:15:00', '2026-11-24 10:39:00', 'Scheduled'),
    (10, 5, 10, 23, '2026-11-25 12:30:00', '2026-11-25 13:54:00', 'Delayed'),
    (11, 1, 11, 1, '2026-11-26 15:45:00', '2026-11-26 18:43:00', 'Scheduled'),
    (12, 2, 12, 7, '2026-11-27 18:00:00', '2026-11-27 20:58:00', 'Scheduled'),
    (13, 3, 13, 13, '2026-11-28 21:15:00', '2026-11-29 00:09:00', 'Scheduled'),
    (14, 4, 14, 19, '2026-11-16 00:30:00', '2026-11-16 03:24:00', 'Arrived'),
    (15, 5, 15, 24, '2026-11-17 03:45:00', '2026-11-17 06:39:00', 'Arrived'),
    (16, 1, 16, 1, '2026-11-17 06:00:00', '2026-11-17 08:54:00', 'Arrived'),
    (17, 2, 17, 7, '2026-11-18 09:15:00', '2026-11-18 12:18:00', 'Arrived'),
    (18, 3, 18, 13, '2026-11-19 12:30:00', '2026-11-19 15:33:00', 'Cancelled'),
    (19, 4, 19, 19, '2026-11-20 15:45:00', '2026-11-20 18:45:00', 'Scheduled'),
    (20, 5, 20, 25, '2026-11-21 18:00:00', '2026-11-21 21:00:00', 'Scheduled'),
    (21, 1, 21, 1, '2026-11-22 21:15:00', '2026-11-23 02:15:00', 'Scheduled'),
    (22, 2, 22, 7, '2026-11-24 00:30:00', '2026-11-24 05:30:00', 'Scheduled'),
    (23, 3, 23, 13, '2026-11-25 03:45:00', '2026-11-25 08:41:00', 'Scheduled'),
    (24, 4, 24, 19, '2026-11-25 06:00:00', '2026-11-25 10:56:00', 'Scheduled'),
    (25, 5, 25, 21, '2026-11-26 09:15:00', '2026-11-26 13:37:00', 'Scheduled'),
    (26, 1, 26, 1, '2026-11-27 12:30:00', '2026-11-27 16:52:00', 'Scheduled'),
    (27, 2, 27, 7, '2026-11-28 15:45:00', '2026-11-28 23:48:00', 'Scheduled'),
    (28, 3, 28, 13, '2026-11-15 18:00:00', '2026-11-16 02:03:00', 'Arrived'),
    (29, 4, 29, 19, '2026-11-16 21:15:00', '2026-11-17 05:36:00', 'Arrived'),
    (30, 5, 30, 23, '2026-11-18 00:30:00', '2026-11-18 08:51:00', 'Arrived'),
    (31, 1, 31, 1, '2026-11-19 03:45:00', '2026-11-19 11:07:00', 'Departed'),
    (32, 2, 32, 7, '2026-11-19 06:00:00', '2026-11-19 13:22:00', 'Departed'),
    (33, 3, 33, 13, '2026-11-20 09:15:00', '2026-11-20 16:42:00', 'Departed'),
    (34, 4, 34, 19, '2026-11-21 12:30:00', '2026-11-21 19:57:00', 'Scheduled'),
    (35, 5, 35, 24, '2026-11-22 15:45:00', '2026-11-23 06:00:00', 'Scheduled'),
    (36, 1, 36, 1, '2026-11-23 18:00:00', '2026-11-24 08:15:00', 'Scheduled'),
    (37, 2, 37, 7, '2026-11-24 21:15:00', '2026-11-25 11:15:00', 'Scheduled'),
    (38, 3, 38, 13, '2026-11-26 00:30:00', '2026-11-26 14:30:00', 'Scheduled'),
    (39, 4, 39, 19, '2026-11-27 03:45:00', '2026-11-27 08:30:00', 'Scheduled'),
    (40, 5, 40, 25, '2026-11-27 06:00:00', '2026-11-27 10:45:00', 'Scheduled'),
    (41, 1, 1, 1, '2026-11-28 09:15:00', '2026-11-28 11:01:00', 'Scheduled'),
    (42, 2, 2, 7, '2026-11-15 12:30:00', '2026-11-15 14:16:00', 'Delayed'),
    (43, 3, 3, 13, '2026-11-16 15:45:00', '2026-11-16 17:40:00', 'Arrived'),
    (44, 4, 4, 19, '2026-11-17 18:00:00', '2026-11-17 19:55:00', 'Arrived'),
    (45, 5, 5, 21, '2026-11-18 21:15:00', '2026-11-18 22:05:00', 'Departed'),
    (46, 1, 6, 1, '2026-11-20 00:30:00', '2026-11-20 01:20:00', 'Departed'),
    (47, 2, 7, 7, '2026-11-21 03:45:00', '2026-11-21 05:37:00', 'Scheduled'),
    (48, 3, 8, 13, '2026-11-21 06:00:00', '2026-11-21 07:52:00', 'Scheduled'),
    (49, 4, 9, 19, '2026-11-22 09:15:00', '2026-11-22 10:39:00', 'Scheduled'),
    (50, 5, 10, 23, '2026-11-23 12:30:00', '2026-11-23 13:54:00', 'Scheduled');


INSERT INTO Flight (FlightID, AirlineID, RouteID, AircraftID, DepartureDateTime, ArrivalDateTime, FlightStatus) VALUES
    (51, 1, 11, 1, '2026-11-24 15:45:00', '2026-11-24 18:43:00', 'Scheduled'),
    (52, 2, 12, 7, '2026-11-25 18:00:00', '2026-11-25 20:58:00', 'Scheduled'),
    (53, 3, 13, 13, '2026-11-26 21:15:00', '2026-11-27 00:09:00', 'Scheduled'),
    (54, 4, 14, 19, '2026-11-28 00:30:00', '2026-11-28 03:24:00', 'Scheduled'),
    (55, 5, 15, 24, '2026-11-29 03:45:00', '2026-11-29 06:39:00', 'Scheduled'),
    (56, 1, 16, 1, '2026-11-15 06:00:00', '2026-11-15 08:54:00', 'Arrived'),
    (57, 2, 17, 7, '2026-11-16 09:15:00', '2026-11-16 12:18:00', 'Arrived'),
    (58, 3, 18, 13, '2026-11-17 12:30:00', '2026-11-17 15:33:00', 'Arrived'),
    (59, 4, 19, 19, '2026-11-18 15:45:00', '2026-11-18 18:45:00', 'Departed'),
    (60, 5, 20, 25, '2026-11-19 18:00:00', '2026-11-19 21:00:00', 'Departed'),
    (61, 1, 21, 1, '2026-11-20 21:15:00', '2026-11-21 02:15:00', 'Scheduled'),
    (62, 2, 22, 7, '2026-11-22 00:30:00', '2026-11-22 05:30:00', 'Scheduled'),
    (63, 3, 23, 13, '2026-11-23 03:45:00', '2026-11-23 08:41:00', 'Scheduled'),
    (64, 4, 24, 19, '2026-11-23 06:00:00', '2026-11-23 10:56:00', 'Scheduled'),
    (65, 5, 25, 21, '2026-11-24 09:15:00', '2026-11-24 13:37:00', 'Scheduled'),
    (66, 1, 26, 1, '2026-11-25 12:30:00', '2026-11-25 16:52:00', 'Scheduled'),
    (67, 2, 27, 7, '2026-11-26 15:45:00', '2026-11-26 23:48:00', 'Scheduled'),
    (68, 3, 28, 13, '2026-11-27 18:00:00', '2026-11-28 02:03:00', 'Scheduled'),
    (69, 4, 29, 19, '2026-11-28 21:15:00', '2026-11-29 05:36:00', 'Scheduled'),
    (70, 5, 30, 23, '2026-11-16 00:30:00', '2026-11-16 08:51:00', 'Arrived'),
    (71, 1, 31, 1, '2026-11-17 03:45:00', '2026-11-17 11:07:00', 'Arrived'),
    (72, 2, 32, 7, '2026-11-17 06:00:00', '2026-11-17 13:22:00', 'Arrived'),
    (73, 3, 33, 13, '2026-11-18 09:15:00', '2026-11-18 16:42:00', 'Arrived'),
    (74, 4, 34, 19, '2026-11-19 12:30:00', '2026-11-19 19:57:00', 'Departed'),
    (75, 5, 35, 24, '2026-11-20 15:45:00', '2026-11-21 06:00:00', 'Scheduled'),
    (76, 1, 36, 1, '2026-11-21 18:00:00', '2026-11-22 08:15:00', 'Scheduled'),
    (77, 2, 37, 7, '2026-11-22 21:15:00', '2026-11-23 11:15:00', 'Scheduled'),
    (78, 3, 38, 13, '2026-11-24 00:30:00', '2026-11-24 14:30:00', 'Scheduled'),
    (79, 4, 39, 19, '2026-11-25 03:45:00', '2026-11-25 08:30:00', 'Scheduled'),
    (80, 5, 40, 25, '2026-11-25 06:00:00', '2026-11-25 10:45:00', 'Scheduled'),
    (81, 1, 1, 1, '2026-11-26 09:15:00', '2026-11-26 11:01:00', 'Scheduled'),
    (82, 2, 2, 7, '2026-11-27 12:30:00', '2026-11-27 14:16:00', 'Scheduled'),
    (83, 3, 3, 13, '2026-11-28 15:45:00', '2026-11-28 17:40:00', 'Scheduled'),
    (84, 4, 4, 19, '2026-11-15 18:00:00', '2026-11-15 19:55:00', 'Arrived'),
    (85, 5, 5, 21, '2026-11-16 21:15:00', '2026-11-16 22:05:00', 'Delayed'),
    (86, 1, 6, 1, '2026-11-18 00:30:00', '2026-11-18 01:20:00', 'Arrived'),
    (87, 2, 7, 7, '2026-11-19 03:45:00', '2026-11-19 05:37:00', 'Departed'),
    (88, 3, 8, 13, '2026-11-19 06:00:00', '2026-11-19 07:52:00', 'Departed'),
    (89, 4, 9, 19, '2026-11-20 09:15:00', '2026-11-20 10:39:00', 'Departed'),
    (90, 5, 10, 23, '2026-11-21 12:30:00', '2026-11-21 13:54:00', 'Scheduled'),
    (91, 1, 11, 1, '2026-11-22 15:45:00', '2026-11-22 18:43:00', 'Scheduled'),
    (92, 2, 12, 7, '2026-11-23 18:00:00', '2026-11-23 20:58:00', 'Scheduled'),
    (93, 3, 13, 13, '2026-11-24 21:15:00', '2026-11-25 00:09:00', 'Scheduled'),
    (94, 4, 14, 19, '2026-11-26 00:30:00', '2026-11-26 03:24:00', 'Scheduled'),
    (95, 5, 15, 24, '2026-11-27 03:45:00', '2026-11-27 06:39:00', 'Scheduled'),
    (96, 1, 16, 1, '2026-11-27 06:00:00', '2026-11-27 08:54:00', 'Scheduled'),
    (97, 2, 17, 7, '2026-11-28 09:15:00', '2026-11-28 12:18:00', 'Scheduled'),
    (98, 3, 18, 13, '2026-11-15 12:30:00', '2026-11-15 15:33:00', 'Arrived'),
    (99, 4, 19, 19, '2026-11-16 15:45:00', '2026-11-16 18:45:00', 'Cancelled'),
    (100, 5, 20, 25, '2026-11-17 18:00:00', '2026-11-17 21:00:00', 'Arrived');


INSERT INTO Flight (FlightID, AirlineID, RouteID, AircraftID, DepartureDateTime, ArrivalDateTime, FlightStatus) VALUES
    (101, 1, 21, 1, '2026-11-18 21:15:00', '2026-11-19 02:15:00', 'Departed'),
    (102, 2, 22, 7, '2026-11-20 00:30:00', '2026-11-20 05:30:00', 'Departed'),
    (103, 3, 23, 13, '2026-11-21 03:45:00', '2026-11-21 08:41:00', 'Scheduled'),
    (104, 4, 24, 19, '2026-11-21 06:00:00', '2026-11-21 10:56:00', 'Scheduled'),
    (105, 5, 25, 21, '2026-11-22 09:15:00', '2026-11-22 13:37:00', 'Scheduled'),
    (106, 1, 26, 1, '2026-11-23 12:30:00', '2026-11-23 16:52:00', 'Scheduled'),
    (107, 2, 27, 7, '2026-11-24 15:45:00', '2026-11-24 23:48:00', 'Scheduled'),
    (108, 3, 28, 13, '2026-11-25 18:00:00', '2026-11-26 02:03:00', 'Scheduled'),
    (109, 4, 29, 19, '2026-11-26 21:15:00', '2026-11-27 05:36:00', 'Scheduled'),
    (110, 5, 30, 23, '2026-11-28 00:30:00', '2026-11-28 08:51:00', 'Scheduled'),
    (111, 1, 31, 1, '2026-11-29 03:45:00', '2026-11-29 11:07:00', 'Scheduled'),
    (112, 2, 32, 7, '2026-11-15 06:00:00', '2026-11-15 13:22:00', 'Arrived'),
    (113, 3, 33, 13, '2026-11-16 09:15:00', '2026-11-16 16:42:00', 'Arrived'),
    (114, 4, 34, 19, '2026-11-17 12:30:00', '2026-11-17 19:57:00', 'Arrived'),
    (115, 5, 35, 24, '2026-11-18 15:45:00', '2026-11-19 06:00:00', 'Departed'),
    (116, 1, 36, 1, '2026-11-19 18:00:00', '2026-11-20 08:15:00', 'Departed'),
    (117, 2, 37, 7, '2026-11-20 21:15:00', '2026-11-21 11:15:00', 'Scheduled'),
    (118, 3, 38, 13, '2026-11-22 00:30:00', '2026-11-22 14:30:00', 'Scheduled'),
    (119, 4, 39, 19, '2026-11-23 03:45:00', '2026-11-23 08:30:00', 'Scheduled'),
    (120, 5, 40, 25, '2026-11-23 06:00:00', '2026-11-23 10:45:00', 'Scheduled'),
    (121, 1, 1, 1, '2026-11-24 09:15:00', '2026-11-24 11:01:00', 'Scheduled'),
    (122, 2, 2, 7, '2026-11-25 12:30:00', '2026-11-25 14:16:00', 'Scheduled'),
    (123, 3, 3, 13, '2026-11-26 15:45:00', '2026-11-26 17:40:00', 'Scheduled'),
    (124, 4, 4, 19, '2026-11-27 18:00:00', '2026-11-27 19:55:00', 'Scheduled'),
    (125, 5, 5, 21, '2026-11-28 21:15:00', '2026-11-28 22:05:00', 'Scheduled'),
    (126, 1, 6, 1, '2026-11-16 00:30:00', '2026-11-16 01:20:00', 'Arrived'),
    (127, 2, 7, 7, '2026-11-17 03:45:00', '2026-11-17 05:37:00', 'Arrived'),
    (128, 3, 8, 13, '2026-11-17 06:00:00', '2026-11-17 07:52:00', 'Arrived'),
    (129, 4, 9, 19, '2026-11-18 09:15:00', '2026-11-18 10:39:00', 'Arrived'),
    (130, 5, 10, 23, '2026-11-19 12:30:00', '2026-11-19 13:54:00', 'Departed'),
    (131, 1, 11, 1, '2026-11-20 15:45:00', '2026-11-20 18:43:00', 'Scheduled'),
    (132, 2, 12, 7, '2026-11-21 18:00:00', '2026-11-21 20:58:00', 'Scheduled'),
    (133, 3, 13, 13, '2026-11-22 21:15:00', '2026-11-23 00:09:00', 'Scheduled'),
    (134, 4, 14, 19, '2026-11-24 00:30:00', '2026-11-24 03:24:00', 'Delayed'),
    (135, 5, 15, 24, '2026-11-25 03:45:00', '2026-11-25 06:39:00', 'Scheduled'),
    (136, 1, 16, 1, '2026-11-25 06:00:00', '2026-11-25 08:54:00', 'Scheduled'),
    (137, 2, 17, 7, '2026-11-26 09:15:00', '2026-11-26 12:18:00', 'Scheduled'),
    (138, 3, 18, 13, '2026-11-27 12:30:00', '2026-11-27 15:33:00', 'Scheduled'),
    (139, 4, 19, 19, '2026-11-28 15:45:00', '2026-11-28 18:45:00', 'Scheduled'),
    (140, 5, 20, 25, '2026-11-15 18:00:00', '2026-11-15 21:00:00', 'Arrived'),
    (141, 1, 21, 1, '2026-11-16 21:15:00', '2026-11-17 02:15:00', 'Arrived'),
    (142, 2, 22, 7, '2026-11-18 00:30:00', '2026-11-18 05:30:00', 'Arrived'),
    (143, 3, 23, 13, '2026-11-19 03:45:00', '2026-11-19 08:41:00', 'Departed'),
    (144, 4, 24, 19, '2026-11-19 06:00:00', '2026-11-19 10:56:00', 'Departed'),
    (145, 5, 25, 21, '2026-11-20 09:15:00', '2026-11-20 13:37:00', 'Departed'),
    (146, 1, 26, 1, '2026-11-21 12:30:00', '2026-11-21 16:52:00', 'Scheduled'),
    (147, 2, 27, 7, '2026-11-22 15:45:00', '2026-11-22 23:48:00', 'Scheduled'),
    (148, 3, 28, 13, '2026-11-23 18:00:00', '2026-11-24 02:03:00', 'Scheduled'),
    (149, 4, 29, 19, '2026-11-24 21:15:00', '2026-11-25 05:36:00', 'Scheduled'),
    (150, 5, 30, 23, '2026-11-26 00:30:00', '2026-11-26 08:51:00', 'Scheduled');


INSERT INTO Flight (FlightID, AirlineID, RouteID, AircraftID, DepartureDateTime, ArrivalDateTime, FlightStatus) VALUES
    (151, 1, 31, 1, '2026-11-27 03:45:00', '2026-11-27 11:07:00', 'Scheduled'),
    (152, 2, 32, 7, '2026-11-27 06:00:00', '2026-11-27 13:22:00', 'Scheduled'),
    (153, 3, 33, 13, '2026-11-28 09:15:00', '2026-11-28 16:42:00', 'Scheduled'),
    (154, 4, 34, 19, '2026-11-15 12:30:00', '2026-11-15 19:57:00', 'Arrived'),
    (155, 5, 35, 24, '2026-11-16 15:45:00', '2026-11-17 06:00:00', 'Arrived'),
    (156, 1, 36, 1, '2026-11-17 18:00:00', '2026-11-18 08:15:00', 'Arrived'),
    (157, 2, 37, 7, '2026-11-18 21:15:00', '2026-11-19 11:15:00', 'Departed'),
    (158, 3, 38, 13, '2026-11-20 00:30:00', '2026-11-20 14:30:00', 'Departed'),
    (159, 4, 39, 19, '2026-11-21 03:45:00', '2026-11-21 08:30:00', 'Scheduled'),
    (160, 5, 40, 25, '2026-11-21 06:00:00', '2026-11-21 10:45:00', 'Scheduled'),
    (161, 1, 1, 1, '2026-11-22 09:15:00', '2026-11-22 11:01:00', 'Scheduled'),
    (162, 2, 2, 7, '2026-11-23 12:30:00', '2026-11-23 14:16:00', 'Scheduled'),
    (163, 3, 3, 13, '2026-11-24 15:45:00', '2026-11-24 17:40:00', 'Scheduled'),
    (164, 4, 4, 19, '2026-11-25 18:00:00', '2026-11-25 19:55:00', 'Scheduled'),
    (165, 5, 5, 21, '2026-11-26 21:15:00', '2026-11-26 22:05:00', 'Scheduled'),
    (166, 1, 6, 1, '2026-11-28 00:30:00', '2026-11-28 01:20:00', 'Scheduled'),
    (167, 2, 7, 7, '2026-11-29 03:45:00', '2026-11-29 05:37:00', 'Scheduled'),
    (168, 3, 8, 13, '2026-11-15 06:00:00', '2026-11-15 07:52:00', 'Arrived'),
    (169, 4, 9, 19, '2026-11-16 09:15:00', '2026-11-16 10:39:00', 'Arrived'),
    (170, 5, 10, 23, '2026-11-17 12:30:00', '2026-11-17 13:54:00', 'Arrived'),
    (171, 1, 11, 1, '2026-11-18 15:45:00', '2026-11-18 18:43:00', 'Departed'),
    (172, 2, 12, 7, '2026-11-19 18:00:00', '2026-11-19 20:58:00', 'Departed'),
    (173, 3, 13, 13, '2026-11-20 21:15:00', '2026-11-21 00:09:00', 'Scheduled'),
    (174, 4, 14, 19, '2026-11-22 00:30:00', '2026-11-22 03:24:00', 'Scheduled'),
    (175, 5, 15, 24, '2026-11-23 03:45:00', '2026-11-23 06:39:00', 'Cancelled'),
    (176, 1, 16, 1, '2026-11-23 06:00:00', '2026-11-23 08:54:00', 'Scheduled'),
    (177, 2, 17, 7, '2026-11-24 09:15:00', '2026-11-24 12:18:00', 'Scheduled'),
    (178, 3, 18, 13, '2026-11-25 12:30:00', '2026-11-25 15:33:00', 'Scheduled'),
    (179, 4, 19, 19, '2026-11-26 15:45:00', '2026-11-26 18:45:00', 'Scheduled'),
    (180, 5, 20, 25, '2026-11-27 18:00:00', '2026-11-27 21:00:00', 'Scheduled'),
    (181, 1, 21, 1, '2026-11-28 21:15:00', '2026-11-29 02:15:00', 'Scheduled'),
    (182, 2, 22, 7, '2026-11-16 00:30:00', '2026-11-16 05:30:00', 'Arrived'),
    (183, 3, 23, 13, '2026-11-17 03:45:00', '2026-11-17 08:41:00', 'Arrived'),
    (184, 4, 24, 19, '2026-11-17 06:00:00', '2026-11-17 10:56:00', 'Arrived'),
    (185, 5, 25, 21, '2026-11-18 09:15:00', '2026-11-18 13:37:00', 'Arrived'),
    (186, 1, 26, 1, '2026-11-19 12:30:00', '2026-11-19 16:52:00', 'Departed'),
    (187, 2, 27, 7, '2026-11-20 15:45:00', '2026-11-20 23:48:00', 'Scheduled'),
    (188, 3, 28, 13, '2026-11-21 18:00:00', '2026-11-22 02:03:00', 'Scheduled'),
    (189, 4, 29, 19, '2026-11-22 21:15:00', '2026-11-23 05:36:00', 'Scheduled'),
    (190, 5, 30, 23, '2026-11-24 00:30:00', '2026-11-24 08:51:00', 'Scheduled'),
    (191, 1, 31, 1, '2026-11-25 03:45:00', '2026-11-25 11:07:00', 'Scheduled'),
    (192, 2, 32, 7, '2026-11-25 06:00:00', '2026-11-25 13:22:00', 'Scheduled'),
    (193, 3, 33, 13, '2026-11-26 09:15:00', '2026-11-26 16:42:00', 'Scheduled'),
    (194, 4, 34, 19, '2026-11-27 12:30:00', '2026-11-27 19:57:00', 'Scheduled'),
    (195, 5, 35, 24, '2026-11-28 15:45:00', '2026-11-29 06:00:00', 'Scheduled'),
    (196, 1, 36, 1, '2026-11-15 18:00:00', '2026-11-16 08:15:00', 'Arrived'),
    (197, 2, 37, 7, '2026-11-16 21:15:00', '2026-11-17 11:15:00', 'Arrived'),
    (198, 3, 38, 13, '2026-11-18 00:30:00', '2026-11-18 14:30:00', 'Arrived'),
    (199, 4, 39, 19, '2026-11-19 03:45:00', '2026-11-19 08:30:00', 'Departed'),
    (200, 5, 40, 25, '2026-11-19 06:00:00', '2026-11-19 10:45:00', 'Departed');


INSERT INTO Flight (FlightID, AirlineID, RouteID, AircraftID, DepartureDateTime, ArrivalDateTime, FlightStatus) VALUES
    (201, 1, 1, 1, '2026-11-20 09:15:00', '2026-11-20 11:01:00', 'Departed'),
    (202, 2, 2, 7, '2026-11-21 12:30:00', '2026-11-21 14:16:00', 'Scheduled'),
    (203, 3, 3, 13, '2026-11-22 15:45:00', '2026-11-22 17:40:00', 'Scheduled'),
    (204, 4, 4, 19, '2026-11-23 18:00:00', '2026-11-23 19:55:00', 'Scheduled'),
    (205, 5, 5, 21, '2026-11-24 21:15:00', '2026-11-24 22:05:00', 'Scheduled'),
    (206, 1, 6, 1, '2026-11-26 00:30:00', '2026-11-26 01:20:00', 'Scheduled'),
    (207, 2, 7, 7, '2026-11-27 03:45:00', '2026-11-27 05:37:00', 'Scheduled'),
    (208, 3, 8, 13, '2026-11-27 06:00:00', '2026-11-27 07:52:00', 'Scheduled'),
    (209, 4, 9, 19, '2026-11-28 09:15:00', '2026-11-28 10:39:00', 'Scheduled'),
    (210, 5, 10, 23, '2026-11-15 12:30:00', '2026-11-15 13:54:00', 'Delayed'),
    (211, 1, 11, 1, '2026-11-16 15:45:00', '2026-11-16 18:43:00', 'Arrived'),
    (212, 2, 12, 7, '2026-11-17 18:00:00', '2026-11-17 20:58:00', 'Arrived'),
    (213, 3, 13, 13, '2026-11-18 21:15:00', '2026-11-19 00:09:00', 'Departed'),
    (214, 4, 14, 19, '2026-11-20 00:30:00', '2026-11-20 03:24:00', 'Departed'),
    (215, 5, 15, 24, '2026-11-21 03:45:00', '2026-11-21 06:39:00', 'Scheduled'),
    (216, 1, 16, 1, '2026-11-21 06:00:00', '2026-11-21 08:54:00', 'Scheduled'),
    (217, 2, 17, 7, '2026-11-22 09:15:00', '2026-11-22 12:18:00', 'Scheduled'),
    (218, 3, 18, 13, '2026-11-23 12:30:00', '2026-11-23 15:33:00', 'Scheduled'),
    (219, 4, 19, 19, '2026-11-24 15:45:00', '2026-11-24 18:45:00', 'Scheduled'),
    (220, 5, 20, 25, '2026-11-25 18:00:00', '2026-11-25 21:00:00', 'Scheduled'),
    (221, 1, 21, 1, '2026-11-26 21:15:00', '2026-11-27 02:15:00', 'Scheduled'),
    (222, 2, 22, 7, '2026-11-28 00:30:00', '2026-11-28 05:30:00', 'Scheduled'),
    (223, 3, 23, 13, '2026-11-29 03:45:00', '2026-11-29 08:41:00', 'Scheduled'),
    (224, 4, 24, 19, '2026-11-15 06:00:00', '2026-11-15 10:56:00', 'Arrived'),
    (225, 5, 25, 21, '2026-11-16 09:15:00', '2026-11-16 13:37:00', 'Arrived'),
    (226, 1, 26, 1, '2026-11-17 12:30:00', '2026-11-17 16:52:00', 'Arrived'),
    (227, 2, 27, 7, '2026-11-18 15:45:00', '2026-11-18 23:48:00', 'Departed'),
    (228, 3, 28, 13, '2026-11-19 18:00:00', '2026-11-20 02:03:00', 'Departed'),
    (229, 4, 29, 19, '2026-11-20 21:15:00', '2026-11-21 05:36:00', 'Scheduled'),
    (230, 5, 30, 23, '2026-11-22 00:30:00', '2026-11-22 08:51:00', 'Scheduled'),
    (231, 1, 31, 1, '2026-11-23 03:45:00', '2026-11-23 11:07:00', 'Scheduled'),
    (232, 2, 32, 7, '2026-11-23 06:00:00', '2026-11-23 13:22:00', 'Scheduled'),
    (233, 3, 33, 13, '2026-11-24 09:15:00', '2026-11-24 16:42:00', 'Scheduled'),
    (234, 4, 34, 19, '2026-11-25 12:30:00', '2026-11-25 19:57:00', 'Scheduled'),
    (235, 5, 35, 24, '2026-11-26 15:45:00', '2026-11-27 06:00:00', 'Scheduled'),
    (236, 1, 36, 1, '2026-11-27 18:00:00', '2026-11-28 08:15:00', 'Scheduled'),
    (237, 2, 37, 7, '2026-11-28 21:15:00', '2026-11-29 11:15:00', 'Scheduled'),
    (238, 3, 38, 13, '2026-11-16 00:30:00', '2026-11-16 14:30:00', 'Arrived'),
    (239, 4, 39, 19, '2026-11-17 03:45:00', '2026-11-17 08:30:00', 'Arrived'),
    (240, 5, 40, 25, '2026-11-17 06:00:00', '2026-11-17 10:45:00', 'Arrived'),
    (241, 1, 1, 1, '2026-11-18 09:15:00', '2026-11-18 11:01:00', 'Arrived'),
    (242, 2, 2, 7, '2026-11-19 12:30:00', '2026-11-19 14:16:00', 'Departed'),
    (243, 3, 3, 13, '2026-11-20 15:45:00', '2026-11-20 17:40:00', 'Scheduled'),
    (244, 4, 4, 19, '2026-11-21 18:00:00', '2026-11-21 19:55:00', 'Scheduled'),
    (245, 5, 5, 21, '2026-11-22 21:15:00', '2026-11-22 22:05:00', 'Scheduled'),
    (246, 1, 6, 1, '2026-11-24 00:30:00', '2026-11-24 01:20:00', 'Scheduled'),
    (247, 2, 7, 7, '2026-11-25 03:45:00', '2026-11-25 05:37:00', 'Scheduled'),
    (248, 3, 8, 13, '2026-11-25 06:00:00', '2026-11-25 07:52:00', 'Scheduled'),
    (249, 4, 9, 19, '2026-11-26 09:15:00', '2026-11-26 10:39:00', 'Scheduled'),
    (250, 5, 10, 23, '2026-11-27 12:30:00', '2026-11-27 13:54:00', 'Scheduled');

INSERT INTO Flight (FlightID, AirlineID, RouteID, AircraftID, DepartureDateTime, ArrivalDateTime, FlightStatus) VALUES
    (251, 1, 11, 1, '2026-11-28 15:45:00', '2026-11-28 18:43:00', 'Scheduled'),
    (252, 2, 12, 7, '2026-11-15 18:00:00', '2026-11-15 20:58:00', 'Arrived'),
    (253, 3, 13, 13, '2026-11-16 21:15:00', '2026-11-17 00:09:00', 'Arrived'),
    (254, 4, 14, 19, '2026-11-18 00:30:00', '2026-11-18 03:24:00', 'Arrived'),
    (255, 5, 15, 24, '2026-11-19 03:45:00', '2026-11-19 06:39:00', 'Departed'),
    (256, 1, 16, 1, '2026-11-19 06:00:00', '2026-11-19 08:54:00', 'Departed'),
    (257, 2, 17, 7, '2026-11-20 09:15:00', '2026-11-20 12:18:00', 'Departed'),
    (258, 3, 18, 13, '2026-11-21 12:30:00', '2026-11-21 15:33:00', 'Scheduled'),
    (259, 4, 19, 19, '2026-11-22 15:45:00', '2026-11-22 18:45:00', 'Scheduled'),
    (260, 5, 20, 25, '2026-11-23 18:00:00', '2026-11-23 21:00:00', 'Scheduled'),
    (261, 1, 21, 1, '2026-11-24 21:15:00', '2026-11-25 02:15:00', 'Scheduled'),
    (262, 2, 22, 7, '2026-11-26 00:30:00', '2026-11-26 05:30:00', 'Scheduled'),
    (263, 3, 23, 13, '2026-11-27 03:45:00', '2026-11-27 08:41:00', 'Scheduled'),
    (264, 4, 24, 19, '2026-11-27 06:00:00', '2026-11-27 10:56:00', 'Scheduled'),
    (265, 5, 25, 21, '2026-11-28 09:15:00', '2026-11-28 13:37:00', 'Scheduled'),
    (266, 1, 26, 1, '2026-11-15 12:30:00', '2026-11-15 16:52:00', 'Arrived'),
    (267, 2, 27, 7, '2026-11-16 15:45:00', '2026-11-16 23:48:00', 'Arrived'),
    (268, 3, 28, 13, '2026-11-17 18:00:00', '2026-11-18 02:03:00', 'Arrived'),
    (269, 4, 29, 19, '2026-11-18 21:15:00', '2026-11-19 05:36:00', 'Departed'),
    (270, 5, 30, 23, '2026-11-20 00:30:00', '2026-11-20 08:51:00', 'Departed'),
    (271, 1, 31, 1, '2026-11-21 03:45:00', '2026-11-21 11:07:00', 'Scheduled'),
    (272, 2, 32, 7, '2026-11-21 06:00:00', '2026-11-21 13:22:00', 'Scheduled'),
    (273, 3, 33, 13, '2026-11-22 09:15:00', '2026-11-22 16:42:00', 'Scheduled'),
    (274, 4, 34, 19, '2026-11-23 12:30:00', '2026-11-23 19:57:00', 'Scheduled'),
    (275, 5, 35, 24, '2026-11-24 15:45:00', '2026-11-25 06:00:00', 'Scheduled'),
    (276, 1, 36, 1, '2026-11-25 18:00:00', '2026-11-26 08:15:00', 'Scheduled'),
    (277, 2, 37, 7, '2026-11-26 21:15:00', '2026-11-27 11:15:00', 'Scheduled'),
    (278, 3, 38, 13, '2026-11-28 00:30:00', '2026-11-28 14:30:00', 'Scheduled'),
    (279, 4, 39, 19, '2026-11-29 03:45:00', '2026-11-29 08:30:00', 'Scheduled'),
    (280, 5, 40, 25, '2026-11-15 06:00:00', '2026-11-15 10:45:00', 'Arrived'),
    (281, 1, 1, 1, '2026-11-16 09:15:00', '2026-11-16 11:01:00', 'Arrived'),
    (282, 2, 2, 7, '2026-11-17 12:30:00', '2026-11-17 14:16:00', 'Arrived'),
    (283, 3, 3, 13, '2026-11-18 15:45:00', '2026-11-18 17:40:00', 'Departed'),
    (284, 4, 4, 19, '2026-11-19 18:00:00', '2026-11-19 19:55:00', 'Departed'),
    (285, 5, 5, 21, '2026-11-20 21:15:00', '2026-11-20 22:05:00', 'Scheduled'),
    (286, 1, 6, 1, '2026-11-22 00:30:00', '2026-11-22 01:20:00', 'Scheduled'),
    (287, 2, 7, 7, '2026-11-23 03:45:00', '2026-11-23 05:37:00', 'Scheduled'),
    (288, 3, 8, 13, '2026-11-23 06:00:00', '2026-11-23 07:52:00', 'Scheduled'),
    (289, 4, 9, 19, '2026-11-24 09:15:00', '2026-11-24 10:39:00', 'Scheduled'),
    (290, 5, 10, 23, '2026-11-25 12:30:00', '2026-11-25 13:54:00', 'Scheduled'),
    (291, 1, 11, 1, '2026-11-26 15:45:00', '2026-11-26 18:43:00', 'Scheduled'),
    (292, 2, 12, 7, '2026-11-27 18:00:00', '2026-11-27 20:58:00', 'Scheduled'),
    (293, 3, 13, 13, '2026-11-28 21:15:00', '2026-11-29 00:09:00', 'Scheduled'),
    (294, 4, 14, 19, '2026-11-16 00:30:00', '2026-11-16 03:24:00', 'Arrived'),
    (295, 5, 15, 24, '2026-11-17 03:45:00', '2026-11-17 06:39:00', 'Arrived'),
    (296, 1, 16, 1, '2026-11-17 06:00:00', '2026-11-17 08:54:00', 'Arrived'),
    (297, 2, 17, 7, '2026-11-18 09:15:00', '2026-11-18 12:18:00', 'Arrived'),
    (298, 3, 18, 13, '2026-11-19 12:30:00', '2026-11-19 15:33:00', 'Departed'),
    (299, 4, 19, 19, '2026-11-20 15:45:00', '2026-11-20 18:45:00', 'Scheduled'),
    (300, 5, 20, 25, '2026-11-21 18:00:00', '2026-11-21 21:00:00', 'Scheduled');

SET IDENTITY_INSERT Flight OFF;

INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (1, 1, 'Captain'),
    (1, 4, 'First Officer'),
    (1, 7, 'Purser'),
    (1, 10, 'Flight Attendant'),
    (2, 17, 'Captain'),
    (2, 20, 'First Officer'),
    (2, 23, 'Purser'),
    (2, 26, 'Flight Attendant'),
    (3, 33, 'Captain'),
    (3, 36, 'First Officer'),
    (3, 39, 'Purser'),
    (3, 42, 'Flight Attendant'),
    (4, 46, 'Captain'),
    (4, 49, 'First Officer'),
    (4, 52, 'Purser'),
    (4, 58, 'Flight Attendant'),
    (5, 62, 'Captain'),
    (5, 65, 'First Officer'),
    (5, 68, 'Purser'),
    (5, 74, 'Flight Attendant'),
    (6, 3, 'Captain'),
    (6, 6, 'First Officer'),
    (6, 9, 'Purser'),
    (6, 10, 'Flight Attendant'),
    (7, 16, 'Captain'),
    (7, 19, 'First Officer'),
    (7, 22, 'Purser'),
    (7, 25, 'Flight Attendant'),
    (8, 32, 'Captain'),
    (8, 35, 'First Officer'),
    (8, 38, 'Purser'),
    (8, 42, 'Flight Attendant'),
    (9, 48, 'Captain'),
    (9, 51, 'First Officer'),
    (9, 54, 'Purser'),
    (9, 57, 'Flight Attendant'),
    (10, 61, 'Captain'),
    (10, 64, 'First Officer'),
    (10, 67, 'Purser'),
    (10, 73, 'Flight Attendant'),
    (11, 2, 'Captain'),
    (11, 5, 'First Officer'),
    (11, 8, 'Purser'),
    (11, 10, 'Flight Attendant'),
    (12, 18, 'Captain'),
    (12, 21, 'First Officer'),
    (12, 24, 'Purser'),
    (12, 30, 'Flight Attendant'),
    (13, 31, 'Captain'),
    (13, 34, 'First Officer');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (13, 37, 'Purser'),
    (13, 42, 'Flight Attendant'),
    (14, 47, 'Captain'),
    (14, 50, 'First Officer'),
    (14, 53, 'Purser'),
    (14, 56, 'Flight Attendant'),
    (15, 63, 'Captain'),
    (15, 66, 'First Officer'),
    (15, 69, 'Purser'),
    (15, 72, 'Flight Attendant'),
    (16, 1, 'Captain'),
    (16, 4, 'First Officer'),
    (16, 7, 'Purser'),
    (16, 10, 'Flight Attendant'),
    (17, 17, 'Captain'),
    (17, 20, 'First Officer'),
    (17, 23, 'Purser'),
    (17, 29, 'Flight Attendant'),
    (18, 33, 'Captain'),
    (18, 36, 'First Officer'),
    (18, 39, 'Purser'),
    (18, 42, 'Flight Attendant'),
    (19, 46, 'Captain'),
    (19, 49, 'First Officer'),
    (19, 52, 'Purser'),
    (19, 55, 'Flight Attendant'),
    (20, 62, 'Captain'),
    (20, 65, 'First Officer'),
    (20, 68, 'Purser'),
    (20, 71, 'Flight Attendant'),
    (21, 3, 'Captain'),
    (21, 6, 'First Officer'),
    (21, 9, 'Purser'),
    (21, 10, 'Flight Attendant'),
    (22, 16, 'Captain'),
    (22, 19, 'First Officer'),
    (22, 22, 'Purser'),
    (22, 28, 'Flight Attendant'),
    (23, 32, 'Captain'),
    (23, 35, 'First Officer'),
    (23, 38, 'Purser'),
    (23, 42, 'Flight Attendant'),
    (24, 48, 'Captain'),
    (24, 51, 'First Officer'),
    (24, 54, 'Purser'),
    (24, 60, 'Flight Attendant'),
    (25, 61, 'Captain'),
    (25, 64, 'First Officer'),
    (25, 67, 'Purser'),
    (25, 70, 'Flight Attendant');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (26, 2, 'Captain'),
    (26, 5, 'First Officer'),
    (26, 8, 'Purser'),
    (26, 10, 'Flight Attendant'),
    (27, 18, 'Captain'),
    (27, 21, 'First Officer'),
    (27, 24, 'Purser'),
    (27, 27, 'Flight Attendant'),
    (28, 31, 'Captain'),
    (28, 34, 'First Officer'),
    (28, 37, 'Purser'),
    (28, 42, 'Flight Attendant'),
    (29, 47, 'Captain'),
    (29, 50, 'First Officer'),
    (29, 53, 'Purser'),
    (29, 59, 'Flight Attendant'),
    (30, 63, 'Captain'),
    (30, 66, 'First Officer'),
    (30, 69, 'Purser'),
    (30, 75, 'Flight Attendant'),
    (31, 1, 'Captain'),
    (31, 4, 'First Officer'),
    (31, 7, 'Purser'),
    (31, 10, 'Flight Attendant'),
    (32, 17, 'Captain'),
    (32, 20, 'First Officer'),
    (32, 23, 'Purser'),
    (32, 26, 'Flight Attendant'),
    (33, 33, 'Captain'),
    (33, 36, 'First Officer'),
    (33, 39, 'Purser'),
    (33, 42, 'Flight Attendant'),
    (34, 46, 'Captain'),
    (34, 49, 'First Officer'),
    (34, 52, 'Purser'),
    (34, 58, 'Flight Attendant'),
    (35, 62, 'Captain'),
    (35, 65, 'First Officer'),
    (35, 68, 'Purser'),
    (35, 74, 'Flight Attendant'),
    (36, 3, 'Captain'),
    (36, 6, 'First Officer'),
    (36, 9, 'Purser'),
    (36, 10, 'Flight Attendant'),
    (37, 16, 'Captain'),
    (37, 19, 'First Officer'),
    (37, 22, 'Purser'),
    (37, 25, 'Flight Attendant'),
    (38, 32, 'Captain'),
    (38, 35, 'First Officer');

INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (38, 38, 'Purser'),
    (38, 42, 'Flight Attendant'),
    (39, 48, 'Captain'),
    (39, 51, 'First Officer'),
    (39, 54, 'Purser'),
    (39, 57, 'Flight Attendant'),
    (40, 61, 'Captain'),
    (40, 64, 'First Officer'),
    (40, 67, 'Purser'),
    (40, 73, 'Flight Attendant'),
    (41, 2, 'Captain'),
    (41, 5, 'First Officer'),
    (41, 8, 'Purser'),
    (41, 10, 'Flight Attendant'),
    (42, 18, 'Captain'),
    (42, 21, 'First Officer'),
    (42, 24, 'Purser'),
    (42, 30, 'Flight Attendant'),
    (43, 31, 'Captain'),
    (43, 34, 'First Officer'),
    (43, 37, 'Purser'),
    (43, 42, 'Flight Attendant'),
    (44, 47, 'Captain'),
    (44, 50, 'First Officer'),
    (44, 53, 'Purser'),
    (44, 56, 'Flight Attendant'),
    (45, 63, 'Captain'),
    (45, 66, 'First Officer'),
    (45, 69, 'Purser'),
    (45, 72, 'Flight Attendant'),
    (46, 1, 'Captain'),
    (46, 4, 'First Officer'),
    (46, 7, 'Purser'),
    (46, 10, 'Flight Attendant'),
    (47, 17, 'Captain'),
    (47, 20, 'First Officer'),
    (47, 23, 'Purser'),
    (47, 29, 'Flight Attendant'),
    (48, 33, 'Captain'),
    (48, 36, 'First Officer'),
    (48, 39, 'Purser'),
    (48, 42, 'Flight Attendant'),
    (49, 46, 'Captain'),
    (49, 49, 'First Officer'),
    (49, 52, 'Purser'),
    (49, 55, 'Flight Attendant'),
    (50, 62, 'Captain'),
    (50, 65, 'First Officer'),
    (50, 68, 'Purser'),
    (50, 71, 'Flight Attendant');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (51, 3, 'Captain'),
    (51, 6, 'First Officer'),
    (51, 9, 'Purser'),
    (51, 10, 'Flight Attendant'),
    (52, 16, 'Captain'),
    (52, 19, 'First Officer'),
    (52, 22, 'Purser'),
    (52, 28, 'Flight Attendant'),
    (53, 32, 'Captain'),
    (53, 35, 'First Officer'),
    (53, 38, 'Purser'),
    (53, 42, 'Flight Attendant'),
    (54, 48, 'Captain'),
    (54, 51, 'First Officer'),
    (54, 54, 'Purser'),
    (54, 60, 'Flight Attendant'),
    (55, 61, 'Captain'),
    (55, 64, 'First Officer'),
    (55, 67, 'Purser'),
    (55, 70, 'Flight Attendant'),
    (56, 2, 'Captain'),
    (56, 5, 'First Officer'),
    (56, 8, 'Purser'),
    (56, 10, 'Flight Attendant'),
    (57, 18, 'Captain'),
    (57, 21, 'First Officer'),
    (57, 24, 'Purser'),
    (57, 27, 'Flight Attendant'),
    (58, 31, 'Captain'),
    (58, 34, 'First Officer'),
    (58, 37, 'Purser'),
    (58, 42, 'Flight Attendant'),
    (59, 47, 'Captain'),
    (59, 50, 'First Officer'),
    (59, 53, 'Purser'),
    (59, 59, 'Flight Attendant'),
    (60, 63, 'Captain'),
    (60, 66, 'First Officer'),
    (60, 69, 'Purser'),
    (60, 75, 'Flight Attendant'),
    (61, 1, 'Captain'),
    (61, 4, 'First Officer'),
    (61, 7, 'Purser'),
    (61, 10, 'Flight Attendant'),
    (62, 17, 'Captain'),
    (62, 20, 'First Officer'),
    (62, 23, 'Purser'),
    (62, 26, 'Flight Attendant'),
    (63, 33, 'Captain'),
    (63, 36, 'First Officer');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (63, 39, 'Purser'),
    (63, 42, 'Flight Attendant'),
    (64, 46, 'Captain'),
    (64, 49, 'First Officer'),
    (64, 52, 'Purser'),
    (64, 58, 'Flight Attendant'),
    (65, 62, 'Captain'),
    (65, 65, 'First Officer'),
    (65, 68, 'Purser'),
    (65, 74, 'Flight Attendant'),
    (66, 3, 'Captain'),
    (66, 6, 'First Officer'),
    (66, 9, 'Purser'),
    (66, 10, 'Flight Attendant'),
    (67, 16, 'Captain'),
    (67, 19, 'First Officer'),
    (67, 22, 'Purser'),
    (67, 25, 'Flight Attendant'),
    (68, 32, 'Captain'),
    (68, 35, 'First Officer'),
    (68, 38, 'Purser'),
    (68, 42, 'Flight Attendant'),
    (69, 48, 'Captain'),
    (69, 51, 'First Officer'),
    (69, 54, 'Purser'),
    (69, 57, 'Flight Attendant'),
    (70, 61, 'Captain'),
    (70, 64, 'First Officer'),
    (70, 67, 'Purser'),
    (70, 73, 'Flight Attendant'),
    (71, 2, 'Captain'),
    (71, 5, 'First Officer'),
    (71, 8, 'Purser'),
    (71, 10, 'Flight Attendant'),
    (72, 18, 'Captain'),
    (72, 21, 'First Officer'),
    (72, 24, 'Purser'),
    (72, 30, 'Flight Attendant'),
    (73, 31, 'Captain'),
    (73, 34, 'First Officer'),
    (73, 37, 'Purser'),
    (73, 42, 'Flight Attendant'),
    (74, 47, 'Captain'),
    (74, 50, 'First Officer'),
    (74, 53, 'Purser'),
    (74, 56, 'Flight Attendant'),
    (75, 63, 'Captain'),
    (75, 66, 'First Officer'),
    (75, 69, 'Purser'),
    (75, 72, 'Flight Attendant');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (76, 1, 'Captain'),
    (76, 4, 'First Officer'),
    (76, 7, 'Purser'),
    (76, 10, 'Flight Attendant'),
    (77, 17, 'Captain'),
    (77, 20, 'First Officer'),
    (77, 23, 'Purser'),
    (77, 29, 'Flight Attendant'),
    (78, 33, 'Captain'),
    (78, 36, 'First Officer'),
    (78, 39, 'Purser'),
    (78, 42, 'Flight Attendant'),
    (79, 46, 'Captain'),
    (79, 49, 'First Officer'),
    (79, 52, 'Purser'),
    (79, 55, 'Flight Attendant'),
    (80, 62, 'Captain'),
    (80, 65, 'First Officer'),
    (80, 68, 'Purser'),
    (80, 71, 'Flight Attendant'),
    (81, 3, 'Captain'),
    (81, 6, 'First Officer'),
    (81, 9, 'Purser'),
    (81, 10, 'Flight Attendant'),
    (82, 16, 'Captain'),
    (82, 19, 'First Officer'),
    (82, 22, 'Purser'),
    (82, 28, 'Flight Attendant'),
    (83, 32, 'Captain'),
    (83, 35, 'First Officer'),
    (83, 38, 'Purser'),
    (83, 42, 'Flight Attendant'),
    (84, 48, 'Captain'),
    (84, 51, 'First Officer'),
    (84, 54, 'Purser'),
    (84, 60, 'Flight Attendant'),
    (85, 61, 'Captain'),
    (85, 64, 'First Officer'),
    (85, 67, 'Purser'),
    (85, 70, 'Flight Attendant'),
    (86, 2, 'Captain'),
    (86, 5, 'First Officer'),
    (86, 8, 'Purser'),
    (86, 10, 'Flight Attendant'),
    (87, 18, 'Captain'),
    (87, 21, 'First Officer'),
    (87, 24, 'Purser'),
    (87, 27, 'Flight Attendant'),
    (88, 31, 'Captain'),
    (88, 34, 'First Officer');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (88, 37, 'Purser'),
    (88, 42, 'Flight Attendant'),
    (89, 47, 'Captain'),
    (89, 50, 'First Officer'),
    (89, 53, 'Purser'),
    (89, 59, 'Flight Attendant'),
    (90, 63, 'Captain'),
    (90, 66, 'First Officer'),
    (90, 69, 'Purser'),
    (90, 75, 'Flight Attendant'),
    (91, 1, 'Captain'),
    (91, 4, 'First Officer'),
    (91, 7, 'Purser'),
    (91, 10, 'Flight Attendant'),
    (92, 17, 'Captain'),
    (92, 20, 'First Officer'),
    (92, 23, 'Purser'),
    (92, 26, 'Flight Attendant'),
    (93, 33, 'Captain'),
    (93, 36, 'First Officer'),
    (93, 39, 'Purser'),
    (93, 42, 'Flight Attendant'),
    (94, 46, 'Captain'),
    (94, 49, 'First Officer'),
    (94, 52, 'Purser'),
    (94, 58, 'Flight Attendant'),
    (95, 62, 'Captain'),
    (95, 65, 'First Officer'),
    (95, 68, 'Purser'),
    (95, 74, 'Flight Attendant'),
    (96, 3, 'Captain'),
    (96, 6, 'First Officer'),
    (96, 9, 'Purser'),
    (96, 10, 'Flight Attendant'),
    (97, 16, 'Captain'),
    (97, 19, 'First Officer'),
    (97, 22, 'Purser'),
    (97, 25, 'Flight Attendant'),
    (98, 32, 'Captain'),
    (98, 35, 'First Officer'),
    (98, 38, 'Purser'),
    (98, 42, 'Flight Attendant'),
    (99, 48, 'Captain'),
    (99, 51, 'First Officer'),
    (99, 54, 'Purser'),
    (99, 57, 'Flight Attendant'),
    (100, 61, 'Captain'),
    (100, 64, 'First Officer'),
    (100, 67, 'Purser'),
    (100, 73, 'Flight Attendant');


INSERT INTO FlightCrewAssignment (FlightID, CrewID, AssignedRole) VALUES
    (101, 2, 'Captain'),
    (101, 5, 'First Officer'),
    (101, 8, 'Purser'),
    (101, 10, 'Flight Attendant'),
    (102, 18, 'Captain'),
    (102, 21, 'First Officer'),
    (102, 24, 'Purser'),
    (102, 30, 'Flight Attendant'),
    (103, 31, 'Captain'),
    (103, 34, 'First Officer'),
    (103, 37, 'Purser'),
    (103, 42, 'Flight Attendant'),
    (104, 47, 'Captain'),
    (104, 50, 'First Officer'),
    (104, 53, 'Purser'),
    (104, 56, 'Flight Attendant'),
    (105, 63, 'Captain'),
    (105, 66, 'First Officer'),
    (105, 69, 'Purser'),
    (105, 72, 'Flight Attendant'),
    (106, 1, 'Captain'),
    (106, 4, 'First Officer'),
    (106, 7, 'Purser'),
    (106, 10, 'Flight Attendant'),
    (107, 17, 'Captain'),
    (107, 20, 'First Officer'),
    (107, 23, 'Purser'),
    (107, 29, 'Flight Attendant'),
    (108, 33, 'Captain'),
    (108, 36, 'First Officer'),
    (108, 39, 'Purser'),
    (108, 42, 'Flight Attendant'),
    (109, 46, 'Captain'),
    (109, 49, 'First Officer'),
    (109, 52, 'Purser'),
    (109, 55, 'Flight Attendant'),
    (110, 62, 'Captain'),
    (110, 65, 'First Officer'),
    (110, 68, 'Purser'),
    (110, 71, 'Flight Attendant'),
    (111, 3, 'Captain'),
    (111, 6, 'First Officer'),
    (111, 9, 'Purser'),
    (111, 10, 'Flight Attendant'),
    (112, 16, 'Captain'),
    (112, 19, 'First Officer'),
    (112, 22, 'Purser'),
    (112, 28, 'Flight Attendant'),
    (113, 32, 'Captain'),
    (113, 35, 'First Officer');





------------------------------------------------------------------------------------------














USE  AirlineReservationDB;


SET IDENTITY_INSERT Booking ON;


   INSERT INTO Booking (BookingID, BookingReference, BookingDate, BookingStatus, ContactEmail) VALUES
    (451, 'B0451J', '2026-10-16 19:00:00', 'Confirmed', 'hamza.bhatti451@example.com'),
    (452, 'B0452K', '2026-10-17 20:00:00', 'Confirmed', 'bilal.raza452@example.com'),
    (453, 'B0453L', '2026-10-18 21:00:00', 'Confirmed', 'zain.smith453@example.com'),
    (454, 'B0454M', '2026-10-19 22:00:00', 'Confirmed', 'farhan.williams454@example.com'),
    (455, 'B0455N', '2026-10-20 23:00:00', 'Confirmed', 'omar.jones455@example.com'),
    (456, 'B0456O', '2026-10-21 00:00:00', 'Confirmed', 'usman.davis456@example.com'),
    (457, 'B0457P', '2026-10-22 01:00:00', 'Confirmed', 'saad.taylor457@example.com'),
    (458, 'B0458Q', '2026-10-23 02:00:00', 'Confirmed', 'ali.al-otaibi458@example.com'),
    (459, 'B0459R', '2026-10-24 03:00:00', 'Confirmed', 'hassan.al-harbi459@example.com'),
    (460, 'B0460S', '2026-10-25 04:00:00', 'Confirmed', 'ahmed.al-dossari460@example.com'),
    (461, 'B0461T', '2026-10-26 05:00:00', 'Confirmed', 'tariq.al-mutairi461@example.com'),
    (462, 'B0462U', '2026-10-27 06:00:00', 'Confirmed', 'mustafa.khan462@example.com'),
    (463, 'B0463V', '2026-10-28 07:00:00', 'Confirmed', 'rashid.chaudhry463@example.com'),
    (464, 'B0464W', '2026-10-29 08:00:00', 'Confirmed', 'adnan.qureshi464@example.com'),
    (465, 'B0465X', '2026-10-30 09:00:00', 'Confirmed', 'kamran.bhatti465@example.com'),
    (466, 'B0466Y', '2026-10-31 10:00:00', 'Confirmed', 'khalid.raza466@example.com'),
    (467, 'B0467Z', '2026-11-01 11:00:00', 'Confirmed', 'mansoor.smith467@example.com'),
    (468, 'B0468A', '2026-11-02 12:00:00', 'Confirmed', 'nasir.williams468@example.com'),
    (469, 'B0469B', '2026-11-03 13:00:00', 'Confirmed', 'irfan.jones469@example.com'),
    (470, 'B0470C', '2026-11-04 14:00:00', 'Confirmed', 'shahid.davis470@example.com'),
    (471, 'B0471D', '2026-11-05 15:00:00', 'Confirmed', 'ayesha.taylor471@example.com'),
    (472, 'B0472E', '2026-11-06 16:00:00', 'Confirmed', 'fatima.al-otaibi472@example.com'),
    (473, 'B0473F', '2026-11-07 17:00:00', 'Confirmed', 'zainab.al-harbi473@example.com'),
    (474, 'B0474G', '2026-11-08 18:00:00', 'Confirmed', 'maryam.al-dossari474@example.com'),
    (475, 'B0475H', '2026-11-09 19:00:00', 'Confirmed', 'sana.al-mutairi475@example.com'),
    (476, 'B0476I', '2026-11-10 20:00:00', 'Confirmed', 'hira.khan476@example.com'),
    (477, 'B0477J', '2026-11-11 21:00:00', 'Confirmed', 'noor.chaudhry477@example.com'),
    (478, 'B0478K', '2026-11-12 22:00:00', 'Confirmed', 'amna.qureshi478@example.com'),
    (479, 'B0479L', '2026-11-13 23:00:00', 'Confirmed', 'rabia.bhatti479@example.com'),
    (480, 'B0480M', '2026-10-15 00:00:00', 'Confirmed', 'sadia.raza480@example.com'),
    (481, 'B0481N', '2026-10-16 01:00:00', 'Confirmed', 'maria.smith481@example.com'),
    (482, 'B0482O', '2026-10-17 02:00:00', 'Confirmed', 'nadia.williams482@example.com'),
    (483, 'B0483P', '2026-10-18 03:00:00', 'Confirmed', 'sarah.jones483@example.com'),
    (484, 'B0484Q', '2026-10-19 04:00:00', 'Confirmed', 'bushra.davis484@example.com'),
    (485, 'B0485R', '2026-10-20 05:00:00', 'Confirmed', 'zara.taylor485@example.com'),
    (486, 'B0486S', '2026-10-21 06:00:00', 'Confirmed', 'mahnoor.al-otaibi486@example.com'),
    (487, 'B0487T', '2026-10-22 07:00:00', 'Confirmed', 'sidra.al-harbi487@example.com'),
    (488, 'B0488U', '2026-10-23 08:00:00', 'Confirmed', 'anum.al-dossari488@example.com'),
    (489, 'B0489V', '2026-10-24 09:00:00', 'Confirmed', 'kiran.al-mutairi489@example.com'),
    (490, 'B0490W', '2026-10-25 10:00:00', 'Confirmed', 'samina.khan490@example.com'),
    (491, 'B0491X', '2026-10-26 11:00:00', 'Confirmed', 'david.chaudhry491@example.com'),
    (492, 'B0492Y', '2026-10-27 12:00:00', 'Confirmed', 'james.qureshi492@example.com'),
    (493, 'B0493Z', '2026-10-28 13:00:00', 'Confirmed', 'robert.bhatti493@example.com'),
    (494, 'B0494A', '2026-10-29 14:00:00', 'Confirmed', 'john.raza494@example.com'),
    (495, 'B0495B', '2026-10-30 15:00:00', 'Confirmed', 'michael.smith495@example.com'),
    (496, 'B0496C', '2026-10-31 16:00:00', 'Confirmed', 'william.williams496@example.com'),
    (497, 'B0497D', '2026-11-01 17:00:00', 'Confirmed', 'richard.jones497@example.com'),
    (498, 'B0498E', '2026-11-02 18:00:00', 'Confirmed', 'thomas.davis498@example.com'),
    (499, 'B0499F', '2026-11-03 19:00:00', 'Confirmed', 'charles.taylor499@example.com'),
    (500, 'B0500G', '2026-11-04 20:00:00', 'Confirmed', 'daniel.al-otaibi500@example.com');
GO

INSERT INTO Booking (BookingID, BookingReference, BookingDate, BookingStatus, ContactEmail) VALUES
    (501, 'B0501H', '2026-11-05 21:00:00', 'Confirmed', 'emma.al-harbi501@example.com'),
    (502, 'B0502I', '2026-11-06 22:00:00', 'Confirmed', 'olivia.al-dossari502@example.com'),
    (503, 'B0503J', '2026-11-07 23:00:00', 'Confirmed', 'sophia.al-mutairi503@example.com'),
    (504, 'B0504K', '2026-11-08 00:00:00', 'Confirmed', 'isabella.khan504@example.com'),
    (505, 'B0505L', '2026-11-09 01:00:00', 'Confirmed', 'mia.chaudhry505@example.com'),
    (506, 'B0506M', '2026-11-10 02:00:00', 'Confirmed', 'emily.qureshi506@example.com'),
    (507, 'B0507N', '2026-11-11 03:00:00', 'Confirmed', 'charlotte.bhatti507@example.com'),
    (508, 'B0508O', '2026-11-12 04:00:00', 'Confirmed', 'amelia.raza508@example.com'),
    (509, 'B0509P', '2026-11-13 05:00:00', 'Confirmed', 'harper.smith509@example.com'),
    (510, 'B0510Q', '2026-10-15 06:00:00', 'Confirmed', 'evelyn.williams510@example.com'),
    (511, 'B0511R', '2026-10-16 07:00:00', 'Confirmed', 'fahad.jones511@example.com'),
    (512, 'B0512S', '2026-10-17 08:00:00', 'Confirmed', 'sultan.davis512@example.com'),
    (513, 'B0513T', '2026-10-18 09:00:00', 'Confirmed', 'bandar.taylor513@example.com'),
    (514, 'B0514U', '2026-10-19 10:00:00', 'Confirmed', 'nawaf.al-otaibi514@example.com'),
    (515, 'B0515V', '2026-10-20 11:00:00', 'Confirmed', 'turki.al-harbi515@example.com'),
    (516, 'B0516W', '2026-10-21 12:00:00', 'Confirmed', 'abdulaziz.al-dossari516@example.com'),
    (517, 'B0517X', '2026-10-22 13:00:00', 'Confirmed', 'majed.al-mutairi517@example.com'),
    (518, 'B0518Y', '2026-10-23 14:00:00', 'Confirmed', 'waleed.khan518@example.com'),
    (519, 'B0519Z', '2026-10-24 15:00:00', 'Confirmed', 'rayan.chaudhry519@example.com'),
    (520, 'B0520A', '2026-10-25 16:00:00', 'Cancelled', 'saud.qureshi520@example.com'),
    (521, 'B0521B', '2026-10-26 17:00:00', 'Confirmed', 'layla.bhatti521@example.com'),
    (522, 'B0522C', '2026-10-27 18:00:00', 'Confirmed', 'reem.raza522@example.com'),
    (523, 'B0523D', '2026-10-28 19:00:00', 'Confirmed', 'noura.smith523@example.com'),
    (524, 'B0524E', '2026-10-29 20:00:00', 'Confirmed', 'maha.williams524@example.com'),
    (525, 'B0525F', '2026-10-30 21:00:00', 'Confirmed', 'huda.jones525@example.com'),
    (526, 'B0526G', '2026-10-31 22:00:00', 'Confirmed', 'hamza.davis526@example.com'),
    (527, 'B0527H', '2026-11-01 23:00:00', 'Confirmed', 'bilal.taylor527@example.com'),
    (528, 'B0528I', '2026-11-02 00:00:00', 'Confirmed', 'zain.al-otaibi528@example.com'),
    (529, 'B0529J', '2026-11-03 01:00:00', 'Confirmed', 'farhan.al-harbi529@example.com'),
    (530, 'B0530K', '2026-11-04 02:00:00', 'Confirmed', 'omar.al-dossari530@example.com'),
    (531, 'B0531L', '2026-11-05 03:00:00', 'Confirmed', 'usman.al-mutairi531@example.com'),
    (532, 'B0532M', '2026-11-06 04:00:00', 'Confirmed', 'saad.khan532@example.com'),
    (533, 'B0533N', '2026-11-07 05:00:00', 'Confirmed', 'ali.chaudhry533@example.com'),
    (534, 'B0534O', '2026-11-08 06:00:00', 'Confirmed', 'hassan.qureshi534@example.com'),
    (535, 'B0535P', '2026-11-09 07:00:00', 'Confirmed', 'ahmed.bhatti535@example.com'),
    (536, 'B0536Q', '2026-11-10 08:00:00', 'Confirmed', 'tariq.raza536@example.com'),
    (537, 'B0537R', '2026-11-11 09:00:00', 'Confirmed', 'mustafa.smith537@example.com'),
    (538, 'B0538S', '2026-11-12 10:00:00', 'Confirmed', 'rashid.williams538@example.com'),
    (539, 'B0539T', '2026-11-13 11:00:00', 'Confirmed', 'adnan.jones539@example.com'),
    (540, 'B0540U', '2026-10-15 12:00:00', 'Confirmed', 'kamran.davis540@example.com'),
    (541, 'B0541V', '2026-10-16 13:00:00', 'Confirmed', 'khalid.taylor541@example.com'),
    (542, 'B0542W', '2026-10-17 14:00:00', 'Confirmed', 'mansoor.al-otaibi542@example.com'),
    (543, 'B0543X', '2026-10-18 15:00:00', 'Confirmed', 'nasir.al-harbi543@example.com'),
    (544, 'B0544Y', '2026-10-19 16:00:00', 'Confirmed', 'irfan.al-dossari544@example.com'),
    (545, 'B0545Z', '2026-10-20 17:00:00', 'Confirmed', 'shahid.al-mutairi545@example.com'),
    (546, 'B0546A', '2026-10-21 18:00:00', 'Confirmed', 'ayesha.khan546@example.com'),
    (547, 'B0547B', '2026-10-22 19:00:00', 'Confirmed', 'fatima.chaudhry547@example.com'),
    (548, 'B0548C', '2026-10-23 20:00:00', 'Confirmed', 'zainab.qureshi548@example.com'),
    (549, 'B0549D', '2026-10-24 21:00:00', 'Confirmed', 'maryam.bhatti549@example.com'),
    (550, 'B0550E', '2026-10-25 22:00:00', 'Confirmed', 'sana.raza550@example.com');
GO

INSERT INTO Booking (BookingID, BookingReference, BookingDate, BookingStatus, ContactEmail) VALUES
    (551, 'B0551F', '2026-10-26 23:00:00', 'Confirmed', 'hira.smith551@example.com'),
    (552, 'B0552G', '2026-10-27 00:00:00', 'Confirmed', 'noor.williams552@example.com'),
    (553, 'B0553H', '2026-10-28 01:00:00', 'Confirmed', 'amna.jones553@example.com'),
    (554, 'B0554I', '2026-10-29 02:00:00', 'Confirmed', 'rabia.davis554@example.com'),
    (555, 'B0555J', '2026-10-30 03:00:00', 'Confirmed', 'sadia.taylor555@example.com'),
    (556, 'B0556K', '2026-10-31 04:00:00', 'Confirmed', 'maria.al-otaibi556@example.com'),
    (557, 'B0557L', '2026-11-01 05:00:00', 'Confirmed', 'nadia.al-harbi557@example.com'),
    (558, 'B0558M', '2026-11-02 06:00:00', 'Confirmed', 'sarah.al-dossari558@example.com'),
    (559, 'B0559N', '2026-11-03 07:00:00', 'Confirmed', 'bushra.al-mutairi559@example.com'),
    (560, 'B0560O', '2026-11-04 08:00:00', 'Confirmed', 'zara.khan560@example.com'),
    (561, 'B0561P', '2026-11-05 09:00:00', 'Confirmed', 'mahnoor.chaudhry561@example.com'),
    (562, 'B0562Q', '2026-11-06 10:00:00', 'Confirmed', 'sidra.qureshi562@example.com'),
    (563, 'B0563R', '2026-11-07 11:00:00', 'Confirmed', 'anum.bhatti563@example.com'),
    (564, 'B0564S', '2026-11-08 12:00:00', 'Confirmed', 'kiran.raza564@example.com'),
    (565, 'B0565T', '2026-11-09 13:00:00', 'Confirmed', 'samina.smith565@example.com'),
    (566, 'B0566U', '2026-11-10 14:00:00', 'Confirmed', 'david.williams566@example.com'),
    (567, 'B0567V', '2026-11-11 15:00:00', 'Confirmed', 'james.jones567@example.com'),
    (568, 'B0568W', '2026-11-12 16:00:00', 'Confirmed', 'robert.davis568@example.com'),
    (569, 'B0569X', '2026-11-13 17:00:00', 'Confirmed', 'john.taylor569@example.com'),
    (570, 'B0570Y', '2026-10-15 18:00:00', 'Confirmed', 'michael.al-otaibi570@example.com'),
    (571, 'B0571Z', '2026-10-16 19:00:00', 'Confirmed', 'william.al-harbi571@example.com'),
    (572, 'B0572A', '2026-10-17 20:00:00', 'Confirmed', 'richard.al-dossari572@example.com'),
    (573, 'B0573B', '2026-10-18 21:00:00', 'Confirmed', 'thomas.al-mutairi573@example.com'),
    (574, 'B0574C', '2026-10-19 22:00:00', 'Confirmed', 'charles.khan574@example.com'),
    (575, 'B0575D', '2026-10-20 23:00:00', 'Confirmed', 'daniel.chaudhry575@example.com'),
    (576, 'B0576E', '2026-10-21 00:00:00', 'Confirmed', 'emma.qureshi576@example.com'),
    (577, 'B0577F', '2026-10-22 01:00:00', 'Confirmed', 'olivia.bhatti577@example.com'),
    (578, 'B0578G', '2026-10-23 02:00:00', 'Confirmed', 'sophia.raza578@example.com'),
    (579, 'B0579H', '2026-10-24 03:00:00', 'Confirmed', 'isabella.smith579@example.com'),
    (580, 'B0580I', '2026-10-25 04:00:00', 'Confirmed', 'mia.williams580@example.com'),
    (581, 'B0581J', '2026-10-26 05:00:00', 'Confirmed', 'emily.jones581@example.com'),
    (582, 'B0582K', '2026-10-27 06:00:00', 'Confirmed', 'charlotte.davis582@example.com'),
    (583, 'B0583L', '2026-10-28 07:00:00', 'Confirmed', 'amelia.taylor583@example.com'),
    (584, 'B0584M', '2026-10-29 08:00:00', 'Confirmed', 'harper.al-otaibi584@example.com'),
    (585, 'B0585N', '2026-10-30 09:00:00', 'Confirmed', 'evelyn.al-harbi585@example.com'),
    (586, 'B0586O', '2026-10-31 10:00:00', 'Confirmed', 'fahad.al-dossari586@example.com'),
    (587, 'B0587P', '2026-11-01 11:00:00', 'Confirmed', 'sultan.al-mutairi587@example.com'),
    (588, 'B0588Q', '2026-11-02 12:00:00', 'Confirmed', 'bandar.khan588@example.com'),
    (589, 'B0589R', '2026-11-03 13:00:00', 'Confirmed', 'nawaf.chaudhry589@example.com'),
    (590, 'B0590S', '2026-11-04 14:00:00', 'Confirmed', 'turki.qureshi590@example.com'),
    (591, 'B0591T', '2026-11-05 15:00:00', 'Confirmed', 'abdulaziz.bhatti591@example.com'),
    (592, 'B0592U', '2026-11-06 16:00:00', 'Confirmed', 'majed.raza592@example.com'),
    (593, 'B0593V', '2026-11-07 17:00:00', 'Confirmed', 'waleed.smith593@example.com'),
    (594, 'B0594W', '2026-11-08 18:00:00', 'Confirmed', 'rayan.williams594@example.com'),
    (595, 'B0595X', '2026-11-09 19:00:00', 'Confirmed', 'saud.jones595@example.com'),
    (596, 'B0596Y', '2026-11-10 20:00:00', 'Confirmed', 'layla.davis596@example.com'),
    (597, 'B0597Z', '2026-11-11 21:00:00', 'Confirmed', 'reem.taylor597@example.com'),
    (598, 'B0598A', '2026-11-12 22:00:00', 'Confirmed', 'noura.al-otaibi598@example.com'),
    (599, 'B0599B', '2026-11-13 23:00:00', 'Confirmed', 'maha.al-harbi599@example.com'),
    (600, 'B0600C', '2026-10-15 00:00:00', 'Confirmed', 'huda.al-dossari600@example.com');
GO

INSERT INTO Booking (BookingID, BookingReference, BookingDate, BookingStatus, ContactEmail) VALUES
    (601, 'B0601D', '2026-10-16 01:00:00', 'Confirmed', 'hamza.al-mutairi601@example.com'),
    (602, 'B0602E', '2026-10-17 02:00:00', 'Confirmed', 'bilal.khan602@example.com'),
    (603, 'B0603F', '2026-10-18 03:00:00', 'Confirmed', 'zain.chaudhry603@example.com'),
    (604, 'B0604G', '2026-10-19 04:00:00', 'Confirmed', 'farhan.qureshi604@example.com'),
    (605, 'B0605H', '2026-10-20 05:00:00', 'Confirmed', 'omar.bhatti605@example.com'),
    (606, 'B0606I', '2026-10-21 06:00:00', 'Confirmed', 'usman.raza606@example.com'),
    (607, 'B0607J', '2026-10-22 07:00:00', 'Confirmed', 'saad.smith607@example.com'),
    (608, 'B0608K', '2026-10-23 08:00:00', 'Confirmed', 'ali.williams608@example.com'),
    (609, 'B0609L', '2026-10-24 09:00:00', 'Confirmed', 'hassan.jones609@example.com'),
    (610, 'B0610M', '2026-10-25 10:00:00', 'Confirmed', 'ahmed.davis610@example.com'),
    (611, 'B0611N', '2026-10-26 11:00:00', 'Cancelled', 'tariq.taylor611@example.com'),
    (612, 'B0612O', '2026-10-27 12:00:00', 'Confirmed', 'mustafa.al-otaibi612@example.com'),
    (613, 'B0613P', '2026-10-28 13:00:00', 'Confirmed', 'rashid.al-harbi613@example.com'),
    (614, 'B0614Q', '2026-10-29 14:00:00', 'Confirmed', 'adnan.al-dossari614@example.com'),
    (615, 'B0615R', '2026-10-30 15:00:00', 'Confirmed', 'kamran.al-mutairi615@example.com'),
    (616, 'B0616S', '2026-10-31 16:00:00', 'Confirmed', 'khalid.khan616@example.com'),
    (617, 'B0617T', '2026-11-01 17:00:00', 'Confirmed', 'mansoor.chaudhry617@example.com'),
    (618, 'B0618U', '2026-11-02 18:00:00', 'Confirmed', 'nasir.qureshi618@example.com'),
    (619, 'B0619V', '2026-11-03 19:00:00', 'Confirmed', 'irfan.bhatti619@example.com'),
    (620, 'B0620W', '2026-11-04 20:00:00', 'Confirmed', 'shahid.raza620@example.com'),
    (621, 'B0621X', '2026-11-05 21:00:00', 'Confirmed', 'ayesha.smith621@example.com'),
    (622, 'B0622Y', '2026-11-06 22:00:00', 'Confirmed', 'fatima.williams622@example.com'),
    (623, 'B0623Z', '2026-11-07 23:00:00', 'Confirmed', 'zainab.jones623@example.com'),
    (624, 'B0624A', '2026-11-08 00:00:00', 'Confirmed', 'maryam.davis624@example.com'),
    (625, 'B0625B', '2026-11-09 01:00:00', 'Confirmed', 'sana.taylor625@example.com'),
    (626, 'B0626C', '2026-11-10 02:00:00', 'Confirmed', 'hira.al-otaibi626@example.com'),
    (627, 'B0627D', '2026-11-11 03:00:00', 'Confirmed', 'noor.al-harbi627@example.com'),
    (628, 'B0628E', '2026-11-12 04:00:00', 'Confirmed', 'amna.al-dossari628@example.com'),
    (629, 'B0629F', '2026-11-13 05:00:00', 'Confirmed', 'rabia.al-mutairi629@example.com'),
    (630, 'B0630G', '2026-10-15 06:00:00', 'Confirmed', 'sadia.khan630@example.com'),
    (631, 'B0631H', '2026-10-16 07:00:00', 'Confirmed', 'maria.chaudhry631@example.com'),
    (632, 'B0632I', '2026-10-17 08:00:00', 'Confirmed', 'nadia.qureshi632@example.com'),
    (633, 'B0633J', '2026-10-18 09:00:00', 'Confirmed', 'sarah.bhatti633@example.com'),
    (634, 'B0634K', '2026-10-19 10:00:00', 'Confirmed', 'bushra.raza634@example.com'),
    (635, 'B0635L', '2026-10-20 11:00:00', 'Confirmed', 'zara.smith635@example.com'),
    (636, 'B0636M', '2026-10-21 12:00:00', 'Confirmed', 'mahnoor.williams636@example.com'),
    (637, 'B0637N', '2026-10-22 13:00:00', 'Confirmed', 'sidra.jones637@example.com'),
    (638, 'B0638O', '2026-10-23 14:00:00', 'Confirmed', 'anum.davis638@example.com'),
    (639, 'B0639P', '2026-10-24 15:00:00', 'Confirmed', 'kiran.taylor639@example.com'),
    (640, 'B0640Q', '2026-10-25 16:00:00', 'Confirmed', 'samina.al-otaibi640@example.com'),
    (641, 'B0641R', '2026-10-26 17:00:00', 'Confirmed', 'david.al-harbi641@example.com'),
    (642, 'B0642S', '2026-10-27 18:00:00', 'Confirmed', 'james.al-dossari642@example.com'),
    (643, 'B0643T', '2026-10-28 19:00:00', 'Confirmed', 'robert.al-mutairi643@example.com'),
    (644, 'B0644U', '2026-10-29 20:00:00', 'Confirmed', 'john.khan644@example.com'),
    (645, 'B0645V', '2026-10-30 21:00:00', 'Confirmed', 'michael.chaudhry645@example.com'),
    (646, 'B0646W', '2026-10-31 22:00:00', 'Confirmed', 'william.qureshi646@example.com'),
    (647, 'B0647X', '2026-11-01 23:00:00', 'Confirmed', 'richard.bhatti647@example.com'),
    (648, 'B0648Y', '2026-11-02 00:00:00', 'Confirmed', 'thomas.raza648@example.com'),
    (649, 'B0649Z', '2026-11-03 01:00:00', 'Confirmed', 'charles.smith649@example.com'),
    (650, 'B0650A', '2026-11-04 02:00:00', 'Confirmed', 'daniel.williams650@example.com');
GO

INSERT INTO Booking (BookingID, BookingReference, BookingDate, BookingStatus, ContactEmail) VALUES
    (651, 'B0651B', '2026-11-05 03:00:00', 'Confirmed', 'emma.jones651@example.com'),
    (652, 'B0652C', '2026-11-06 04:00:00', 'Confirmed', 'olivia.davis652@example.com'),
    (653, 'B0653D', '2026-11-07 05:00:00', 'Confirmed', 'sophia.taylor653@example.com'),
    (654, 'B0654E', '2026-11-08 06:00:00', 'Confirmed', 'isabella.al-otaibi654@example.com'),
    (655, 'B0655F', '2026-11-09 07:00:00', 'Confirmed', 'mia.al-harbi655@example.com'),
    (656, 'B0656G', '2026-11-10 08:00:00', 'Confirmed', 'emily.al-dossari656@example.com'),
    (657, 'B0657H', '2026-11-11 09:00:00', 'Confirmed', 'charlotte.al-mutairi657@example.com'),
    (658, 'B0658I', '2026-11-12 10:00:00', 'Confirmed', 'amelia.khan658@example.com'),
    (659, 'B0659J', '2026-11-13 11:00:00', 'Confirmed', 'harper.chaudhry659@example.com'),
    (660, 'B0660K', '2026-10-15 12:00:00', 'Confirmed', 'evelyn.qureshi660@example.com'),
    (661, 'B0661L', '2026-10-16 13:00:00', 'Confirmed', 'fahad.bhatti661@example.com'),
    (662, 'B0662M', '2026-10-17 14:00:00', 'Confirmed', 'sultan.raza662@example.com'),
    (663, 'B0663N', '2026-10-18 15:00:00', 'Confirmed', 'bandar.smith663@example.com'),
    (664, 'B0664O', '2026-10-19 16:00:00', 'Confirmed', 'nawaf.williams664@example.com'),
    (665, 'B0665P', '2026-10-20 17:00:00', 'Confirmed', 'turki.jones665@example.com'),
    (666, 'B0666Q', '2026-10-21 18:00:00', 'Confirmed', 'abdulaziz.davis666@example.com'),
    (667, 'B0667R', '2026-10-22 19:00:00', 'Confirmed', 'majed.taylor667@example.com'),
    (668, 'B0668S', '2026-10-23 20:00:00', 'Confirmed', 'waleed.al-otaibi668@example.com'),
    (669, 'B0669T', '2026-10-24 21:00:00', 'Confirmed', 'rayan.al-harbi669@example.com'),
    (670, 'B0670U', '2026-10-25 22:00:00', 'Confirmed', 'saud.al-dossari670@example.com'),
    (671, 'B0671V', '2026-10-26 23:00:00', 'Confirmed', 'layla.al-mutairi671@example.com'),
    (672, 'B0672W', '2026-10-27 00:00:00', 'Confirmed', 'reem.khan672@example.com'),
    (673, 'B0673X', '2026-10-28 01:00:00', 'Confirmed', 'noura.chaudhry673@example.com'),
    (674, 'B0674Y', '2026-10-29 02:00:00', 'Confirmed', 'maha.qureshi674@example.com'),
    (675, 'B0675Z', '2026-10-30 03:00:00', 'Confirmed', 'huda.bhatti675@example.com'),
    (676, 'B0676A', '2026-10-31 04:00:00', 'Confirmed', 'hamza.raza676@example.com'),
    (677, 'B0677B', '2026-11-01 05:00:00', 'Confirmed', 'bilal.smith677@example.com'),
    (678, 'B0678C', '2026-11-02 06:00:00', 'Confirmed', 'zain.williams678@example.com'),
    (679, 'B0679D', '2026-11-03 07:00:00', 'Confirmed', 'farhan.jones679@example.com'),
    (680, 'B0680E', '2026-11-04 08:00:00', 'Confirmed', 'omar.davis680@example.com'),
    (681, 'B0681F', '2026-11-05 09:00:00', 'Confirmed', 'usman.taylor681@example.com'),
    (682, 'B0682G', '2026-11-06 10:00:00', 'Confirmed', 'saad.al-otaibi682@example.com'),
    (683, 'B0683H', '2026-11-07 11:00:00', 'Confirmed', 'ali.al-harbi683@example.com'),
    (684, 'B0684I', '2026-11-08 12:00:00', 'Confirmed', 'hassan.al-dossari684@example.com'),
    (685, 'B0685J', '2026-11-09 13:00:00', 'Confirmed', 'ahmed.al-mutairi685@example.com'),
    (686, 'B0686K', '2026-11-10 14:00:00', 'Confirmed', 'tariq.khan686@example.com'),
    (687, 'B0687L', '2026-11-11 15:00:00', 'Confirmed', 'mustafa.chaudhry687@example.com'),
    (688, 'B0688M', '2026-11-12 16:00:00', 'Confirmed', 'rashid.qureshi688@example.com'),
    (689, 'B0689N', '2026-11-13 17:00:00', 'Confirmed', 'adnan.bhatti689@example.com'),
    (690, 'B0690O', '2026-10-15 18:00:00', 'Confirmed', 'kamran.raza690@example.com'),
    (691, 'B0691P', '2026-10-16 19:00:00', 'Confirmed', 'khalid.smith691@example.com'),
    (692, 'B0692Q', '2026-10-17 20:00:00', 'Confirmed', 'mansoor.williams692@example.com'),
    (693, 'B0693R', '2026-10-18 21:00:00', 'Confirmed', 'nasir.jones693@example.com'),
    (694, 'B0694S', '2026-10-19 22:00:00', 'Confirmed', 'irfan.davis694@example.com'),
    (695, 'B0695T', '2026-10-20 23:00:00', 'Confirmed', 'shahid.taylor695@example.com'),
    (696, 'B0696U', '2026-10-21 00:00:00', 'Confirmed', 'ayesha.al-otaibi696@example.com'),
    (697, 'B0697V', '2026-10-22 01:00:00', 'Confirmed', 'fatima.al-harbi697@example.com'),
    (698, 'B0698W', '2026-10-23 02:00:00', 'Confirmed', 'zainab.al-dossari698@example.com'),
    (699, 'B0699X', '2026-10-24 03:00:00', 'Confirmed', 'maryam.al-mutairi699@example.com'),
    (700, 'B0700Y', '2026-10-25 04:00:00', 'Confirmed', 'sana.khan700@example.com');















SELECT *
FROM Booking
WHERE BookingID BETWEEN 1 AND 42;






INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (1, 1),
    (2, 2),
    (3, 3),
    (4, 4),
    (5, 5),
    (5, 6),
    (6, 6),
    (7, 7),
    (8, 8),
    (9, 9),
    (10, 10),
    (10, 11),
    (11, 11),
    (12, 12),
    (13, 13),
    (14, 14),
    (15, 15),
    (15, 16),
    (16, 16),
    (17, 17),
    (18, 18),
    (19, 19),
    (20, 20),
    (20, 21),
    (21, 21),
    (22, 22),
    (23, 23),
    (24, 24),
    (25, 25),
    (25, 26),
    (26, 26),
    (27, 27),
    (28, 28),
    (29, 29),
    (30, 30),
    (30, 31),
    (31, 31),
    (32, 32),
    (33, 33),
    (34, 34),
    (35, 35),
    (35, 36),
    (36, 36),
    (37, 37),
    (38, 38),
    (39, 39),
    (40, 40),
    (40, 41),
    (41, 41),
    (42, 42);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (43, 43),
    (44, 44),
    (45, 45),
    (45, 46),
    (46, 46),
    (47, 47),
    (48, 48),
    (49, 49),
    (50, 50),
    (50, 51),
    (51, 51),
    (52, 52),
    (53, 53),
    (54, 54),
    (55, 55),
    (55, 56),
    (56, 56),
    (57, 57),
    (58, 58),
    (59, 59),
    (60, 60),
    (60, 61),
    (61, 61),
    (62, 62),
    (63, 63),
    (64, 64),
    (65, 65),
    (65, 66),
    (66, 66),
    (67, 67),
    (68, 68),
    (69, 69),
    (70, 70),
    (70, 71),
    (71, 71),
    (72, 72),
    (73, 73),
    (74, 74),
    (75, 75),
    (75, 76),
    (76, 76),
    (77, 77),
    (78, 78),
    (79, 79),
    (80, 80),
    (80, 81),
    (81, 81),
    (82, 82),
    (83, 83),
    (84, 84);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (85, 85),
    (85, 86),
    (86, 86),
    (87, 87),
    (88, 88),
    (89, 89),
    (90, 90),
    (90, 91),
    (91, 91),
    (92, 92),
    (93, 93),
    (94, 94),
    (95, 95),
    (95, 96),
    (96, 96),
    (97, 97),
    (98, 98),
    (99, 99),
    (100, 100),
    (100, 101),
    (101, 101),
    (102, 102),
    (103, 103),
    (104, 104),
    (105, 105),
    (105, 106),
    (106, 106),
    (107, 107),
    (108, 108),
    (109, 109),
    (110, 110),
    (110, 111),
    (111, 111),
    (112, 112),
    (113, 113),
    (114, 114),
    (115, 115),
    (115, 116),
    (116, 116),
    (117, 117),
    (118, 118),
    (119, 119),
    (120, 120),
    (120, 121),
    (121, 121),
    (122, 122),
    (123, 123),
    (124, 124),
    (125, 125),
    (125, 126);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (126, 126),
    (127, 127),
    (128, 128),
    (129, 129),
    (130, 130),
    (130, 131),
    (131, 131),
    (132, 132),
    (133, 133),
    (134, 134),
    (135, 135),
    (135, 136),
    (136, 136),
    (137, 137),
    (138, 138),
    (139, 139),
    (140, 140),
    (140, 141),
    (141, 141),
    (142, 142),
    (143, 143),
    (144, 144),
    (145, 145),
    (145, 146),
    (146, 146),
    (147, 147),
    (148, 148),
    (149, 149),
    (150, 150),
    (150, 151),
    (151, 151),
    (152, 152),
    (153, 153),
    (154, 154),
    (155, 155),
    (155, 156),
    (156, 156),
    (157, 157),
    (158, 158),
    (159, 159),
    (160, 160),
    (160, 161),
    (161, 161),
    (162, 162),
    (163, 163),
    (164, 164),
    (165, 165),
    (165, 166),
    (166, 166),
    (167, 167);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (168, 168),
    (169, 169),
    (170, 170),
    (170, 171),
    (171, 171),
    (172, 172),
    (173, 173),
    (174, 174),
    (175, 175),
    (175, 176),
    (176, 176),
    (177, 177),
    (178, 178),
    (179, 179),
    (180, 180),
    (180, 181),
    (181, 181),
    (182, 182),
    (183, 183),
    (184, 184),
    (185, 185),
    (185, 186),
    (186, 186),
    (187, 187),
    (188, 188),
    (189, 189),
    (190, 190),
    (190, 191),
    (191, 191),
    (192, 192),
    (193, 193),
    (194, 194),
    (195, 195),
    (195, 196),
    (196, 196),
    (197, 197),
    (198, 198),
    (199, 199),
    (200, 200),
    (200, 201),
    (201, 201),
    (202, 202),
    (203, 203),
    (204, 204),
    (205, 205),
    (205, 206),
    (206, 206),
    (207, 207),
    (208, 208),
    (209, 209);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (210, 210),
    (210, 211),
    (211, 211),
    (212, 212),
    (213, 213),
    (214, 214),
    (215, 215),
    (215, 216),
    (216, 216),
    (217, 217),
    (218, 218),
    (219, 219),
    (220, 220),
    (220, 221),
    (221, 221),
    (222, 222),
    (223, 223),
    (224, 224),
    (225, 225),
    (225, 226),
    (226, 226),
    (227, 227),
    (228, 228),
    (229, 229),
    (230, 230),
    (230, 231),
    (231, 231),
    (232, 232),
    (233, 233),
    (234, 234),
    (235, 235),
    (235, 236),
    (236, 236),
    (237, 237),
    (238, 238),
    (239, 239),
    (240, 240),
    (240, 241),
    (241, 241),
    (242, 242),
    (243, 243),
    (244, 244),
    (245, 245),
    (245, 246),
    (246, 246),
    (247, 247),
    (248, 248),
    (249, 249),
    (250, 250),
    (250, 251);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (251, 251),
    (252, 252),
    (253, 253),
    (254, 254),
    (255, 255),
    (255, 256),
    (256, 256),
    (257, 257),
    (258, 258),
    (259, 259),
    (260, 260),
    (260, 261),
    (261, 261),
    (262, 262),
    (263, 263),
    (264, 264),
    (265, 265),
    (265, 266),
    (266, 266),
    (267, 267),
    (268, 268),
    (269, 269),
    (270, 270),
    (270, 271),
    (271, 271),
    (272, 272),
    (273, 273),
    (274, 274),
    (275, 275),
    (275, 276),
    (276, 276),
    (277, 277),
    (278, 278),
    (279, 279),
    (280, 280),
    (280, 281),
    (281, 281),
    (282, 282),
    (283, 283),
    (284, 284),
    (285, 285),
    (285, 286),
    (286, 286),
    (287, 287),
    (288, 288),
    (289, 289),
    (290, 290),
    (290, 291),
    (291, 291),
    (292, 292);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (293, 293),
    (294, 294),
    (295, 295),
    (295, 296),
    (296, 296),
    (297, 297),
    (298, 298),
    (299, 299),
    (300, 300),
    (300, 301),
    (301, 301),
    (302, 302),
    (303, 303),
    (304, 304),
    (305, 305),
    (305, 306),
    (306, 306),
    (307, 307),
    (308, 308),
    (309, 309),
    (310, 310),
    (310, 311),
    (311, 311),
    (312, 312),
    (313, 313),
    (314, 314),
    (315, 315),
    (315, 316),
    (316, 316),
    (317, 317),
    (318, 318),
    (319, 319),
    (320, 320),
    (320, 321),
    (321, 321),
    (322, 322),
    (323, 323),
    (324, 324),
    (325, 325),
    (325, 326),
    (326, 326),
    (327, 327),
    (328, 328),
    (329, 329),
    (330, 330),
    (330, 331),
    (331, 331),
    (332, 332),
    (333, 333),
    (334, 334);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (335, 335),
    (335, 336),
    (336, 336),
    (337, 337),
    (338, 338),
    (339, 339),
    (340, 340),
    (340, 341),
    (341, 341),
    (342, 342),
    (343, 343),
    (344, 344),
    (345, 345),
    (345, 346),
    (346, 346),
    (347, 347),
    (348, 348),
    (349, 349),
    (350, 350),
    (350, 351),
    (351, 351),
    (352, 352),
    (353, 353),
    (354, 354),
    (355, 355),
    (355, 356),
    (356, 356),
    (357, 357),
    (358, 358),
    (359, 359),
    (360, 360),
    (360, 361),
    (361, 361),
    (362, 362),
    (363, 363),
    (364, 364),
    (365, 365),
    (365, 366),
    (366, 366),
    (367, 367),
    (368, 368),
    (369, 369),
    (370, 370),
    (370, 371),
    (371, 371),
    (372, 372),
    (373, 373),
    (374, 374),
    (375, 375),
    (375, 376);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (376, 376),
    (377, 377),
    (378, 378),
    (379, 379),
    (380, 380),
    (380, 381),
    (381, 381),
    (382, 382),
    (383, 383),
    (384, 384),
    (385, 385),
    (385, 386),
    (386, 386),
    (387, 387),
    (388, 388),
    (389, 389),
    (390, 390),
    (390, 391),
    (391, 391),
    (392, 392),
    (393, 393),
    (394, 394),
    (395, 395),
    (395, 396),
    (396, 396),
    (397, 397),
    (398, 398),
    (399, 399),
    (400, 400),
    (400, 401),
    (401, 401),
    (402, 402),
    (403, 403),
    (404, 404),
    (405, 405),
    (405, 406),
    (406, 406),
    (407, 407),
    (408, 408),
    (409, 409),
    (410, 410),
    (410, 411),
    (411, 411),
    (412, 412),
    (413, 413),
    (414, 414),
    (415, 415),
    (415, 416),
    (416, 416),
    (417, 417);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (418, 418),
    (419, 419),
    (420, 420),
    (420, 421),
    (421, 421),
    (422, 422),
    (423, 423),
    (424, 424),
    (425, 425),
    (425, 426),
    (426, 426),
    (427, 427),
    (428, 428),
    (429, 429),
    (430, 430),
    (430, 431),
    (431, 431),
    (432, 432),
    (433, 433),
    (434, 434),
    (435, 435),
    (435, 436),
    (436, 436),
    (437, 437),
    (438, 438),
    (439, 439),
    (440, 440),
    (440, 441),
    (441, 441),
    (442, 442),
    (443, 443),
    (444, 444),
    (445, 445),
    (445, 446),
    (446, 446),
    (447, 447),
    (448, 448),
    (449, 449),
    (450, 450),
    (450, 451),
    (451, 451),
    (452, 452),
    (453, 453),
    (454, 454),
    (455, 455),
    (455, 456),
    (456, 456),
    (457, 457),
    (458, 458),
    (459, 459);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (460, 460),
    (460, 461),
    (461, 461),
    (462, 462),
    (463, 463),
    (464, 464),
    (465, 465),
    (465, 466),
    (466, 466),
    (467, 467),
    (468, 468),
    (469, 469),
    (470, 470),
    (470, 471),
    (471, 471),
    (472, 472),
    (473, 473),
    (474, 474),
    (475, 475),
    (475, 476),
    (476, 476),
    (477, 477),
    (478, 478),
    (479, 479),
    (480, 480),
    (480, 481),
    (481, 481),
    (482, 482),
    (483, 483),
    (484, 484),
    (485, 485),
    (485, 486),
    (486, 486),
    (487, 487),
    (488, 488),
    (489, 489),
    (490, 490),
    (490, 491),
    (491, 491),
    (492, 492),
    (493, 493),
    (494, 494),
    (495, 495),
    (495, 496),
    (496, 496),
    (497, 497),
    (498, 498),
    (499, 499),
    (500, 500),
    (500, 501);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (501, 501),
    (502, 502),
    (503, 503),
    (504, 504),
    (505, 505),
    (505, 506),
    (506, 506),
    (507, 507),
    (508, 508),
    (509, 509),
    (510, 510),
    (510, 511),
    (511, 511),
    (512, 512),
    (513, 513),
    (514, 514),
    (515, 515),
    (515, 516),
    (516, 516),
    (517, 517),
    (518, 518),
    (519, 519),
    (520, 520),
    (520, 521),
    (521, 521),
    (522, 522),
    (523, 523),
    (524, 524),
    (525, 525),
    (525, 526),
    (526, 526),
    (527, 527),
    (528, 528),
    (529, 529),
    (530, 530),
    (530, 531),
    (531, 531),
    (532, 532),
    (533, 533),
    (534, 534),
    (535, 535),
    (535, 536),
    (536, 536),
    (537, 537),
    (538, 538),
    (539, 539),
    (540, 540),
    (540, 541),
    (541, 541),
    (542, 542);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (543, 543),
    (544, 544),
    (545, 545),
    (545, 546),
    (546, 546),
    (547, 547),
    (548, 548),
    (549, 549),
    (550, 550),
    (550, 551),
    (551, 551),
    (552, 552),
    (553, 553),
    (554, 554),
    (555, 555),
    (555, 556),
    (556, 556),
    (557, 557),
    (558, 558),
    (559, 559),
    (560, 560),
    (560, 561),
    (561, 561),
    (562, 562),
    (563, 563),
    (564, 564),
    (565, 565),
    (565, 566),
    (566, 566),
    (567, 567),
    (568, 568),
    (569, 569),
    (570, 570),
    (570, 571),
    (571, 571),
    (572, 572),
    (573, 573),
    (574, 574),
    (575, 575),
    (575, 576),
    (576, 576),
    (577, 577),
    (578, 578),
    (579, 579),
    (580, 580),
    (580, 581),
    (581, 581),
    (582, 582),
    (583, 583),
    (584, 584);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (585, 585),
    (585, 586),
    (586, 586),
    (587, 587),
    (588, 588),
    (589, 589),
    (590, 590),
    (590, 591),
    (591, 591),
    (592, 592),
    (593, 593),
    (594, 594),
    (595, 595),
    (595, 596),
    (596, 596),
    (597, 597),
    (598, 598),
    (599, 599),
    (600, 600),
    (600, 601),
    (601, 601),
    (602, 602),
    (603, 603),
    (604, 604),
    (605, 605),
    (605, 606),
    (606, 606),
    (607, 607),
    (608, 608),
    (609, 609),
    (610, 610),
    (610, 611),
    (611, 611),
    (612, 612),
    (613, 613),
    (614, 614),
    (615, 615),
    (615, 616),
    (616, 616),
    (617, 617),
    (618, 618),
    (619, 619),
    (620, 620),
    (620, 621),
    (621, 621),
    (622, 622),
    (623, 623),
    (624, 624),
    (625, 625),
    (625, 626);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (626, 626),
    (627, 627),
    (628, 628),
    (629, 629),
    (630, 630),
    (630, 631),
    (631, 631),
    (632, 632),
    (633, 633),
    (634, 634),
    (635, 635),
    (635, 636),
    (636, 636),
    (637, 637),
    (638, 638),
    (639, 639),
    (640, 640),
    (640, 641),
    (641, 641),
    (642, 642),
    (643, 643),
    (644, 644),
    (645, 645),
    (645, 646),
    (646, 646),
    (647, 647),
    (648, 648),
    (649, 649),
    (650, 650),
    (650, 651),
    (651, 651),
    (652, 652),
    (653, 653),
    (654, 654),
    (655, 655),
    (655, 656),
    (656, 656),
    (657, 657),
    (658, 658),
    (659, 659),
    (660, 660),
    (660, 661),
    (661, 661),
    (662, 662),
    (663, 663),
    (664, 664),
    (665, 665),
    (665, 666),
    (666, 666),
    (667, 667);
GO

INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (668, 668),
    (669, 669),
    (670, 670),
    (670, 671),
    (671, 671),
    (672, 672),
    (673, 673),
    (674, 674),
    (675, 675),
    (675, 676),
    (676, 676),
    (677, 677),
    (678, 678),
    (679, 679),
    (680, 680),
    (680, 681),
    (681, 681),
    (682, 682),
    (683, 683),
    (684, 684),
    (685, 685),
    (685, 686),
    (686, 686),
    (687, 687),
    (688, 688),
    (689, 689),
    (690, 690),
    (690, 691),
    (691, 691),
    (692, 692),
    (693, 693),
    (694, 694),
    (695, 695),
    (695, 696),
    (696, 696),
    (697, 697),
    (698, 698),
    (699, 699),
    (700, 700);
GO
-- Link the remaining passengers to their bookings (needed by the Ticket foreign key)
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (1, 3),
    (2, 5),
    (3, 7),
    (4, 9),
    (5, 11),
    (6, 13),
    (7, 15),
    (8, 17),
    (9, 19),
    (10, 21),
    (11, 23),
    (12, 25),
    (13, 27),
    (14, 29),
    (15, 31),
    (16, 33),
    (17, 35),
    (18, 37),
    (19, 39),
    (20, 41),
    (21, 43),
    (22, 45),
    (23, 47),
    (24, 49),
    (25, 51),
    (26, 53),
    (27, 55),
    (28, 57),
    (29, 59),
    (30, 61),
    (31, 63),
    (32, 65),
    (33, 67),
    (34, 69),
    (35, 71),
    (36, 73),
    (37, 75),
    (38, 77),
    (39, 79),
    (40, 81),
    (41, 83),
    (42, 85),
    (43, 87),
    (44, 89),
    (45, 91),
    (46, 93),
    (47, 95),
    (48, 97),
    (49, 99),
    (50, 101),
    (51, 103),
    (52, 105),
    (53, 107),
    (54, 109),
    (55, 111),
    (56, 113),
    (57, 115),
    (58, 117),
    (59, 119),
    (60, 121),
    (61, 123),
    (62, 125),
    (63, 127),
    (64, 129),
    (65, 131),
    (66, 133),
    (67, 135),
    (68, 137),
    (69, 139),
    (70, 141),
    (71, 143),
    (72, 145),
    (73, 147),
    (74, 149),
    (75, 151),
    (76, 153),
    (77, 155),
    (78, 157),
    (79, 159),
    (80, 161),
    (81, 163),
    (82, 165),
    (83, 167),
    (84, 169),
    (85, 171),
    (86, 173),
    (87, 175),
    (88, 177),
    (89, 179),
    (90, 181),
    (91, 183),
    (92, 185),
    (93, 187),
    (94, 189),
    (95, 191),
    (96, 193),
    (97, 195),
    (98, 197),
    (99, 199),
    (100, 201);
GO
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (140, 281),
    (141, 283),
    (142, 285),
    (143, 287),
    (144, 289),
    (145, 291),
    (146, 293),
    (147, 295),
    (148, 297),
    (149, 299),
    (150, 301),
    (151, 303),
    (152, 305),
    (153, 307),
    (154, 309),
    (155, 311),
    (156, 313),
    (157, 315),
    (158, 317),
    (159, 319),
    (160, 321),
    (161, 323),
    (162, 325),
    (163, 327),
    (164, 329),
    (165, 331),
    (166, 333),
    (167, 335),
    (168, 337),
    (169, 339),
    (170, 341),
    (171, 343),
    (172, 345),
    (173, 347),
    (174, 349),
    (175, 351),
    (176, 353),
    (177, 355),
    (178, 357),
    (179, 359),
    (180, 361),
    (181, 363),
    (182, 365),
    (183, 367),
    (184, 369),
    (185, 371),
    (186, 373),
    (187, 375),
    (188, 377),
    (189, 379),
    (190, 381),
    (191, 383),
    (192, 385),
    (193, 387),
    (194, 389),
    (195, 391),
    (196, 393),
    (197, 395),
    (198, 397),
    (199, 399),
    (200, 401),
    (201, 403),
    (202, 405),
    (203, 407),
    (204, 409),
    (205, 411),
    (206, 413),
    (207, 415),
    (208, 417),
    (209, 419),
    (210, 421),
    (211, 423),
    (212, 425),
    (213, 427),
    (214, 429),
    (215, 431),
    (216, 433),
    (217, 435),
    (218, 437),
    (219, 439),
    (220, 441),
    (221, 443),
    (222, 445),
    (223, 447),
    (224, 449),
    (225, 451),
    (226, 453),
    (227, 455),
    (228, 457),
    (229, 459),
    (230, 461),
    (231, 463),
    (232, 465),
    (233, 467),
    (234, 469),
    (235, 471),
    (236, 473),
    (237, 475),
    (238, 477),
    (239, 479);
GO
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (240, 481),
    (241, 483),
    (242, 485),
    (243, 487),
    (244, 489),
    (245, 491),
    (246, 493),
    (247, 495),
    (248, 497),
    (249, 499),
    (250, 501),
    (251, 503),
    (252, 505),
    (253, 507),
    (254, 509),
    (255, 511),
    (256, 513),
    (257, 515),
    (258, 517),
    (259, 519),
    (260, 521),
    (261, 523),
    (262, 525),
    (263, 527),
    (264, 529),
    (265, 531),
    (266, 533),
    (267, 535),
    (268, 537),
    (269, 539),
    (270, 541),
    (271, 543),
    (272, 545),
    (273, 547),
    (274, 549),
    (275, 551),
    (276, 553),
    (277, 555),
    (278, 557),
    (279, 559),
    (280, 561),
    (281, 563),
    (282, 565),
    (283, 567),
    (284, 569),
    (285, 571),
    (286, 573),
    (287, 575),
    (288, 577),
    (289, 579),
    (290, 581),
    (291, 583),
    (292, 585),
    (293, 587),
    (294, 589),
    (295, 591),
    (296, 593),
    (297, 595),
    (298, 597),
    (299, 599),
    (300, 601),
    (301, 603),
    (302, 605),
    (303, 607),
    (304, 609),
    (305, 611),
    (306, 613),
    (307, 615),
    (308, 617),
    (309, 619),
    (310, 621),
    (311, 623),
    (312, 625),
    (313, 627),
    (314, 629),
    (315, 631),
    (316, 633),
    (317, 635),
    (318, 637),
    (319, 639),
    (320, 641),
    (321, 643),
    (322, 645),
    (323, 647),
    (324, 649),
    (325, 651),
    (326, 653),
    (327, 655),
    (328, 657),
    (329, 659),
    (330, 661),
    (331, 663),
    (332, 665),
    (333, 667),
    (334, 669),
    (335, 671),
    (336, 673),
    (337, 675),
    (338, 677),
    (339, 679);
GO
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (340, 681),
    (341, 683),
    (342, 685),
    (343, 687),
    (344, 689),
    (345, 691),
    (346, 693),
    (347, 695),
    (348, 697),
    (349, 699),
    (350, 1),
    (351, 3),
    (352, 5),
    (353, 7),
    (354, 9),
    (355, 11),
    (356, 13),
    (357, 15),
    (358, 17),
    (359, 19),
    (360, 21),
    (361, 23),
    (362, 25),
    (363, 27),
    (364, 29),
    (365, 31),
    (366, 33),
    (367, 35),
    (368, 37),
    (369, 39),
    (370, 41),
    (371, 43),
    (372, 45),
    (373, 47),
    (374, 49),
    (375, 51),
    (376, 53),
    (377, 55),
    (378, 57),
    (379, 59),
    (380, 61),
    (381, 63),
    (382, 65),
    (383, 67),
    (384, 69),
    (385, 71),
    (386, 73),
    (387, 75),
    (388, 77),
    (389, 79),
    (390, 81),
    (391, 83),
    (392, 85),
    (393, 87),
    (394, 89),
    (395, 91),
    (396, 93),
    (397, 95),
    (398, 97),
    (399, 99),
    (400, 101),
    (401, 103),
    (402, 105),
    (403, 107),
    (404, 109),
    (405, 111),
    (406, 113),
    (407, 115),
    (408, 117),
    (409, 119),
    (410, 121),
    (411, 123),
    (412, 125),
    (413, 127),
    (414, 129),
    (415, 131),
    (416, 133),
    (417, 135),
    (418, 137),
    (419, 139),
    (420, 141),
    (421, 143),
    (422, 145),
    (423, 147),
    (424, 149),
    (425, 151),
    (426, 153),
    (427, 155),
    (428, 157),
    (429, 159),
    (430, 161),
    (431, 163),
    (432, 165),
    (433, 167),
    (434, 169),
    (435, 171),
    (436, 173),
    (437, 175),
    (438, 177),
    (439, 179);
GO
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (440, 181),
    (441, 183),
    (442, 185),
    (443, 187),
    (444, 189),
    (445, 191),
    (446, 193),
    (447, 195),
    (448, 197),
    (449, 199),
    (450, 201),
    (451, 203),
    (452, 205),
    (453, 207),
    (454, 209),
    (455, 211),
    (456, 213),
    (457, 215),
    (458, 217),
    (459, 219),
    (460, 221),
    (461, 223),
    (462, 225),
    (463, 227),
    (464, 229),
    (465, 231),
    (466, 233),
    (467, 235),
    (468, 237),
    (469, 239),
    (470, 241),
    (471, 243),
    (472, 245),
    (473, 247),
    (474, 249),
    (475, 251),
    (476, 253),
    (477, 255),
    (478, 257),
    (479, 259),
    (480, 261),
    (481, 263),
    (482, 265),
    (483, 267),
    (484, 269),
    (485, 271),
    (486, 273),
    (487, 275),
    (488, 277),
    (489, 279),
    (490, 281),
    (491, 283),
    (492, 285),
    (493, 287),
    (494, 289),
    (495, 291),
    (496, 293),
    (497, 295),
    (498, 297),
    (499, 299),
    (500, 301),
    (501, 303),
    (502, 305),
    (503, 307),
    (504, 309),
    (505, 311),
    (506, 313),
    (507, 315),
    (508, 317),
    (509, 319),
    (510, 321),
    (511, 323),
    (512, 325),
    (513, 327),
    (514, 329),
    (515, 331),
    (516, 333),
    (517, 335),
    (518, 337),
    (519, 339),
    (520, 341),
    (521, 343),
    (522, 345),
    (523, 347),
    (524, 349),
    (525, 351),
    (526, 353),
    (527, 355),
    (528, 357),
    (529, 359),
    (530, 361),
    (531, 363),
    (532, 365),
    (533, 367),
    (534, 369),
    (535, 371),
    (536, 373),
    (537, 375),
    (538, 377),
    (539, 379);
GO
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (540, 381),
    (541, 383),
    (542, 385),
    (543, 387),
    (544, 389),
    (545, 391),
    (546, 393),
    (547, 395),
    (548, 397),
    (549, 399),
    (550, 401),
    (551, 403),
    (552, 405),
    (553, 407),
    (554, 409),
    (555, 411),
    (556, 413),
    (557, 415),
    (558, 417),
    (559, 419),
    (560, 421),
    (561, 423),
    (562, 425),
    (563, 427),
    (564, 429),
    (565, 431),
    (566, 433),
    (567, 435),
    (568, 437),
    (569, 439),
    (570, 441),
    (571, 443),
    (572, 445),
    (573, 447),
    (574, 449),
    (575, 451),
    (576, 453),
    (577, 455),
    (578, 457),
    (579, 459),
    (580, 461),
    (581, 463),
    (582, 465),
    (583, 467),
    (584, 469),
    (585, 471),
    (586, 473),
    (587, 475),
    (588, 477),
    (589, 479),
    (590, 481),
    (591, 483),
    (592, 485),
    (593, 487),
    (594, 489),
    (595, 491),
    (596, 493),
    (597, 495),
    (598, 497),
    (599, 499),
    (600, 501),
    (601, 503),
    (602, 505),
    (603, 507),
    (604, 509),
    (605, 511),
    (606, 513),
    (607, 515),
    (608, 517),
    (609, 519),
    (610, 521),
    (611, 523),
    (612, 525),
    (613, 527),
    (614, 529),
    (615, 531),
    (616, 533),
    (617, 535),
    (618, 537),
    (619, 539),
    (620, 541),
    (621, 543),
    (622, 545),
    (623, 547),
    (624, 549),
    (625, 551),
    (626, 553),
    (627, 555),
    (628, 557),
    (629, 559),
    (630, 561),
    (631, 563),
    (632, 565),
    (633, 567),
    (634, 569),
    (635, 571),
    (636, 573),
    (637, 575),
    (638, 577),
    (639, 579);
GO
INSERT INTO BookingPassenger (BookingID, PassengerID) VALUES
    (640, 581),
    (641, 583),
    (642, 585),
    (643, 587),
    (644, 589),
    (645, 591),
    (646, 593),
    (647, 595),
    (648, 597),
    (649, 599),
    (650, 601),
    (651, 603),
    (652, 605),
    (653, 607),
    (654, 609),
    (655, 611),
    (656, 613),
    (657, 615),
    (658, 617),
    (659, 619),
    (660, 621),
    (661, 623),
    (662, 625),
    (663, 627),
    (664, 629),
    (665, 631),
    (666, 633),
    (667, 635),
    (668, 637),
    (669, 639),
    (670, 641),
    (671, 643),
    (672, 645),
    (673, 647),
    (674, 649),
    (675, 651),
    (676, 653),
    (677, 655),
    (678, 657),
    (679, 659),
    (680, 661),
    (681, 663),
    (682, 665),
    (683, 667),
    (684, 669),
    (685, 671),
    (686, 673),
    (687, 675),
    (688, 677),
    (689, 679),
    (690, 681),
    (691, 683),
    (692, 685),
    (693, 687),
    (694, 689),
    (695, 691),
    (696, 693),
    (697, 695),
    (698, 697),
    (700, 1);
GO
SET IDENTITY_INSERT Ticket ON;
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (1, 1, 1, 4, 435, 3, 'TK-0001-0001-00001', 565.0, 'Checked-in'),
    (2, 2, 2, 7, 149, 3, 'TK-0002-0002-00002', 580.0, 'Confirmed'),
    (3, 3, 3, 10, 535, 3, 'TK-0003-0003-00003', 595.0, 'Confirmed'),
    (4, 4, 4, 13, 297, 3, 'TK-0004-0004-00004', 610.0, 'Confirmed'),
    (5, 5, 5, 16, 11, 3, 'TK-0005-0005-00005', 625.0, 'Boarded'),
    (6, 5, 6, 16, 12, 3, 'TK-0005-0006-00006', 625.0, 'Boarded'),
    (7, 6, 6, 19, 445, 3, 'TK-0006-0006-00007', 640.0, 'Confirmed'),
    (8, 7, 7, 22, 159, 2, 'TK-0007-0007-00008', 250.0, 'Confirmed'),
    (9, 8, 8, 25, 497, 1, 'TK-0008-0008-00009', 260.0, 'Confirmed'),
    (10, 9, 9, 28, 307, 2, 'TK-0009-0009-00010', 270.0, 'Boarded'),
    (11, 10, 10, 31, 21, 1, 'TK-0010-0010-00011', 280.0, 'Checked-in'),
    (12, 10, 11, 31, 22, 1, 'TK-0010-0011-00012', 280.0, 'Checked-in'),
    (13, 11, 11, 34, 455, 2, 'TK-0011-0011-00013', 290.0, 'Confirmed'),
    (14, 12, 12, 37, 145, 4, 'TK-0012-0012-00014', 1000.0, 'Cancelled'),
    (15, 13, 13, 40, 579, 3, 'TK-0013-0013-00015', 595.0, 'Confirmed'),
    (16, 14, 14, 43, 293, 3, 'TK-0014-0014-00016', 610.0, 'Boarded'),
    (17, 15, 15, 46, 7, 3, 'TK-0015-0015-00017', 625.0, 'Checked-in'),
    (18, 15, 16, 46, 8, 3, 'TK-0015-0016-00018', 625.0, 'Checked-in'),
    (19, 16, 16, 49, 441, 3, 'TK-0016-0016-00019', 640.0, 'Confirmed'),
    (20, 17, 17, 52, 155, 3, 'TK-0017-0017-00020', 655.0, 'Confirmed'),
    (21, 18, 18, 55, 565, 3, 'TK-0018-0018-00021', 670.0, 'Confirmed'),
    (22, 19, 19, 58, 303, 2, 'TK-0019-0019-00022', 220.0, 'Boarded'),
    (23, 20, 20, 61, 17, 1, 'TK-0020-0020-00023', 230.0, 'Confirmed'),
    (24, 20, 21, 61, 18, 1, 'TK-0020-0021-00024', 230.0, 'Confirmed'),
    (25, 21, 21, 64, 451, 2, 'TK-0021-0021-00025', 240.0, 'Confirmed'),
    (26, 22, 22, 67, 165, 1, 'TK-0022-0022-00026', 250.0, 'Confirmed'),
    (27, 23, 23, 70, 551, 2, 'TK-0023-0023-00027', 260.0, 'Boarded'),
    (28, 24, 24, 73, 289, 4, 'TK-0024-0024-00028', 1050.0, 'Cancelled'),
    (29, 25, 25, 76, 3, 3, 'TK-0025-0025-00029', 625.0, 'Confirmed'),
    (30, 25, 26, 76, 4, 3, 'TK-0025-0026-00030', 625.0, 'Confirmed'),
    (31, 26, 26, 79, 437, 3, 'TK-0026-0026-00031', 640.0, 'Confirmed'),
    (32, 27, 27, 82, 151, 3, 'TK-0027-0027-00032', 655.0, 'Confirmed'),
    (33, 28, 28, 85, 489, 3, 'TK-0028-0028-00033', 670.0, 'Confirmed'),
    (34, 29, 29, 88, 299, 3, 'TK-0029-0029-00034', 685.0, 'Checked-in'),
    (35, 30, 30, 91, 13, 3, 'TK-0030-0030-00035', 550.0, 'Confirmed'),
    (36, 30, 31, 91, 14, 3, 'TK-0030-0031-00036', 550.0, 'Confirmed'),
    (37, 31, 31, 94, 447, 2, 'TK-0031-0031-00037', 190.0, 'Confirmed'),
    (38, 32, 32, 97, 161, 1, 'TK-0032-0032-00038', 200.0, 'Confirmed'),
    (39, 33, 33, 100, 595, 2, 'TK-0033-0033-00039', 210.0, 'Boarded'),
    (40, 34, 34, 103, 309, 1, 'TK-0034-0034-00040', 220.0, 'Confirmed'),
    (41, 35, 35, 106, 23, 2, 'TK-0035-0035-00041', 230.0, 'Confirmed'),
    (42, 35, 36, 106, 24, 2, 'TK-0035-0036-00042', 230.0, 'Confirmed'),
    (43, 36, 36, 109, 433, 4, 'TK-0036-0036-00043', 1100.0, 'Confirmed'),
    (44, 37, 37, 112, 147, 3, 'TK-0037-0037-00044', 655.0, 'Boarded'),
    (45, 38, 38, 115, 557, 3, 'TK-0038-0038-00045', 670.0, 'Checked-in'),
    (46, 39, 39, 118, 295, 3, 'TK-0039-0039-00046', 685.0, 'Confirmed'),
    (47, 40, 40, 121, 9, 3, 'TK-0040-0040-00047', 550.0, 'Confirmed'),
    (48, 40, 41, 121, 10, 3, 'TK-0040-0041-00048', 550.0, 'Confirmed'),
    (49, 41, 41, 124, 443, 3, 'TK-0041-0041-00049', 565.0, 'Confirmed'),
    (50, 42, 42, 127, 157, 3, 'TK-0042-0042-00050', 580.0, 'Boarded');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (51, 43, 43, 130, 543, 2, 'TK-0043-0043-00051', 310.0, 'Checked-in'),
    (52, 44, 44, 133, 305, 1, 'TK-0044-0044-00052', 320.0, 'Confirmed'),
    (53, 45, 45, 136, 19, 2, 'TK-0045-0045-00053', 180.0, 'Cancelled'),
    (54, 45, 46, 136, 20, 2, 'TK-0045-0046-00054', 180.0, 'Cancelled'),
    (55, 46, 46, 139, 453, 1, 'TK-0046-0046-00055', 190.0, 'Cancelled'),
    (56, 47, 47, 142, 167, 2, 'TK-0047-0047-00056', 200.0, 'Boarded'),
    (57, 48, 48, 145, 481, 4, 'TK-0048-0048-00057', 1150.0, 'Checked-in'),
    (58, 49, 49, 148, 291, 3, 'TK-0049-0049-00058', 685.0, 'Confirmed'),
    (59, 50, 50, 151, 5, 3, 'TK-0050-0050-00059', 550.0, 'Confirmed'),
    (60, 50, 51, 151, 6, 3, 'TK-0050-0051-00060', 550.0, 'Confirmed'),
    (61, 51, 51, 154, 439, 3, 'TK-0051-0051-00061', 565.0, 'Boarded'),
    (62, 52, 52, 157, 153, 3, 'TK-0052-0052-00062', 580.0, 'Checked-in'),
    (63, 53, 53, 160, 587, 3, 'TK-0053-0053-00063', 595.0, 'Confirmed'),
    (64, 54, 54, 163, 301, 3, 'TK-0054-0054-00064', 610.0, 'Confirmed'),
    (65, 55, 55, 166, 15, 2, 'TK-0055-0055-00065', 280.0, 'Confirmed'),
    (66, 55, 56, 166, 16, 2, 'TK-0055-0056-00066', 280.0, 'Confirmed'),
    (67, 56, 56, 169, 449, 1, 'TK-0056-0056-00067', 290.0, 'Boarded'),
    (68, 57, 57, 172, 163, 2, 'TK-0057-0057-00068', 300.0, 'Checked-in'),
    (69, 58, 58, 175, 573, 1, 'TK-0058-0058-00069', 310.0, 'Confirmed'),
    (70, 59, 59, 178, 311, 2, 'TK-0059-0059-00070', 320.0, 'Confirmed'),
    (71, 60, 60, 181, 1, 4, 'TK-0060-0060-00071', 950.0, 'Confirmed'),
    (72, 60, 61, 181, 2, 4, 'TK-0060-0061-00072', 950.0, 'Confirmed'),
    (73, 61, 61, 184, 435, 3, 'TK-0061-0061-00073', 565.0, 'Boarded'),
    (74, 62, 62, 187, 149, 3, 'TK-0062-0062-00074', 580.0, 'Confirmed'),
    (75, 63, 63, 190, 535, 3, 'TK-0063-0063-00075', 595.0, 'Confirmed'),
    (76, 64, 64, 193, 297, 3, 'TK-0064-0064-00076', 610.0, 'Confirmed'),
    (77, 65, 65, 196, 11, 3, 'TK-0065-0065-00077', 625.0, 'Boarded'),
    (78, 65, 66, 196, 12, 3, 'TK-0065-0066-00078', 625.0, 'Boarded'),
    (79, 66, 66, 199, 445, 3, 'TK-0066-0066-00079', 640.0, 'Checked-in'),
    (80, 67, 67, 202, 159, 2, 'TK-0067-0067-00080', 250.0, 'Confirmed'),
    (81, 68, 68, 205, 497, 1, 'TK-0068-0068-00081', 260.0, 'Confirmed'),
    (82, 69, 69, 208, 307, 2, 'TK-0069-0069-00082', 270.0, 'Confirmed'),
    (83, 70, 70, 211, 21, 1, 'TK-0070-0070-00083', 280.0, 'Boarded'),
    (84, 70, 71, 211, 22, 1, 'TK-0070-0071-00084', 280.0, 'Boarded'),
    (85, 71, 71, 214, 455, 2, 'TK-0071-0071-00085', 290.0, 'Checked-in'),
    (86, 72, 72, 217, 145, 4, 'TK-0072-0072-00086', 1000.0, 'Confirmed'),
    (87, 73, 73, 220, 579, 3, 'TK-0073-0073-00087', 595.0, 'Confirmed'),
    (88, 74, 74, 223, 293, 3, 'TK-0074-0074-00088', 610.0, 'Confirmed'),
    (89, 75, 75, 226, 7, 3, 'TK-0075-0075-00089', 625.0, 'Boarded'),
    (90, 75, 76, 226, 8, 3, 'TK-0075-0076-00090', 625.0, 'Boarded'),
    (91, 76, 76, 229, 441, 3, 'TK-0076-0076-00091', 640.0, 'Confirmed'),
    (92, 77, 77, 232, 155, 3, 'TK-0077-0077-00092', 655.0, 'Cancelled'),
    (93, 78, 78, 235, 565, 3, 'TK-0078-0078-00093', 670.0, 'Confirmed'),
    (94, 79, 79, 238, 303, 2, 'TK-0079-0079-00094', 220.0, 'Boarded'),
    (95, 80, 80, 241, 17, 1, 'TK-0080-0080-00095', 230.0, 'Boarded'),
    (96, 80, 81, 241, 18, 1, 'TK-0080-0081-00096', 230.0, 'Boarded'),
    (97, 81, 81, 244, 451, 2, 'TK-0081-0081-00097', 240.0, 'Confirmed'),
    (98, 82, 82, 247, 165, 1, 'TK-0082-0082-00098', 250.0, 'Confirmed'),
    (99, 83, 83, 250, 551, 2, 'TK-0083-0083-00099', 260.0, 'Confirmed'),
    (100, 84, 84, 253, 289, 4, 'TK-0084-0084-00100', 1050.0, 'Boarded');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (101, 85, 85, 256, 3, 3, 'TK-0085-0085-00101', 625.0, 'Checked-in'),
    (102, 85, 86, 256, 4, 3, 'TK-0085-0086-00102', 625.0, 'Checked-in'),
    (103, 86, 86, 259, 437, 3, 'TK-0086-0086-00103', 640.0, 'Confirmed'),
    (104, 87, 87, 262, 151, 3, 'TK-0087-0087-00104', 655.0, 'Confirmed'),
    (105, 88, 88, 265, 489, 3, 'TK-0088-0088-00105', 670.0, 'Cancelled'),
    (106, 89, 89, 268, 299, 3, 'TK-0089-0089-00106', 685.0, 'Boarded'),
    (107, 90, 90, 271, 13, 3, 'TK-0090-0090-00107', 550.0, 'Confirmed'),
    (108, 90, 91, 271, 14, 3, 'TK-0090-0091-00108', 550.0, 'Confirmed'),
    (109, 91, 91, 274, 447, 2, 'TK-0091-0091-00109', 190.0, 'Confirmed'),
    (110, 92, 92, 277, 161, 1, 'TK-0092-0092-00110', 200.0, 'Cancelled'),
    (111, 93, 93, 280, 595, 2, 'TK-0093-0093-00111', 210.0, 'Boarded'),
    (112, 94, 94, 283, 309, 1, 'TK-0094-0094-00112', 220.0, 'Checked-in'),
    (113, 95, 95, 286, 23, 2, 'TK-0095-0095-00113', 230.0, 'Confirmed'),
    (114, 95, 96, 286, 24, 2, 'TK-0095-0096-00114', 230.0, 'Confirmed'),
    (115, 96, 96, 289, 433, 4, 'TK-0096-0096-00115', 1100.0, 'Confirmed'),
    (116, 97, 97, 292, 147, 3, 'TK-0097-0097-00116', 655.0, 'Confirmed'),
    (117, 98, 98, 295, 557, 3, 'TK-0098-0098-00117', 670.0, 'Boarded'),
    (118, 99, 99, 298, 295, 3, 'TK-0099-0099-00118', 685.0, 'Checked-in'),
    (119, 100, 100, 1, 9, 3, 'TK-0100-0100-00119', 550.0, 'Boarded'),
    (120, 100, 101, 1, 10, 3, 'TK-0100-0101-00120', 550.0, 'Boarded'),
    (121, 101, 101, 4, 443, 3, 'TK-0101-0101-00121', 565.0, 'Checked-in'),
    (122, 102, 102, 7, 157, 3, 'TK-0102-0102-00122', 580.0, 'Confirmed'),
    (123, 103, 103, 10, 543, 2, 'TK-0103-0103-00123', 310.0, 'Confirmed'),
    (124, 104, 104, 13, 305, 1, 'TK-0104-0104-00124', 320.0, 'Confirmed'),
    (125, 105, 105, 16, 19, 2, 'TK-0105-0105-00125', 180.0, 'Boarded'),
    (126, 105, 106, 16, 20, 2, 'TK-0105-0106-00126', 180.0, 'Boarded'),
    (127, 106, 106, 19, 453, 1, 'TK-0106-0106-00127', 190.0, 'Confirmed'),
    (128, 107, 107, 22, 167, 2, 'TK-0107-0107-00128', 200.0, 'Confirmed'),
    (129, 108, 108, 25, 481, 4, 'TK-0108-0108-00129', 1150.0, 'Confirmed'),
    (130, 109, 109, 28, 291, 3, 'TK-0109-0109-00130', 685.0, 'Boarded'),
    (131, 110, 110, 31, 5, 3, 'TK-0110-0110-00131', 550.0, 'Checked-in'),
    (132, 110, 111, 31, 6, 3, 'TK-0110-0111-00132', 550.0, 'Checked-in'),
    (133, 111, 111, 34, 439, 3, 'TK-0111-0111-00133', 565.0, 'Confirmed'),
    (134, 112, 112, 37, 153, 3, 'TK-0112-0112-00134', 580.0, 'Confirmed'),
    (135, 113, 113, 40, 587, 3, 'TK-0113-0113-00135', 595.0, 'Confirmed'),
    (136, 114, 114, 43, 301, 3, 'TK-0114-0114-00136', 610.0, 'Boarded'),
    (137, 115, 115, 46, 15, 2, 'TK-0115-0115-00137', 280.0, 'Checked-in'),
    (138, 115, 116, 46, 16, 2, 'TK-0115-0116-00138', 280.0, 'Checked-in'),
    (139, 116, 116, 49, 449, 1, 'TK-0116-0116-00139', 290.0, 'Confirmed'),
    (140, 117, 117, 52, 163, 2, 'TK-0117-0117-00140', 300.0, 'Confirmed'),
    (141, 118, 118, 55, 573, 1, 'TK-0118-0118-00141', 310.0, 'Confirmed'),
    (142, 119, 119, 58, 311, 2, 'TK-0119-0119-00142', 320.0, 'Boarded'),
    (143, 120, 120, 61, 1, 4, 'TK-0120-0120-00143', 950.0, 'Cancelled'),
    (144, 120, 121, 61, 2, 4, 'TK-0120-0121-00144', 950.0, 'Cancelled'),
    (145, 121, 121, 64, 435, 3, 'TK-0121-0121-00145', 565.0, 'Confirmed'),
    (146, 122, 122, 67, 149, 3, 'TK-0122-0122-00146', 580.0, 'Confirmed'),
    (147, 123, 123, 70, 535, 3, 'TK-0123-0123-00147', 595.0, 'Boarded'),
    (148, 124, 124, 73, 297, 3, 'TK-0124-0124-00148', 610.0, 'Boarded'),
    (149, 125, 125, 76, 11, 3, 'TK-0125-0125-00149', 625.0, 'Confirmed'),
    (150, 125, 126, 76, 12, 3, 'TK-0125-0126-00150', 625.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (151, 126, 126, 79, 445, 3, 'TK-0126-0126-00151', 640.0, 'Confirmed'),
    (152, 127, 127, 82, 159, 2, 'TK-0127-0127-00152', 250.0, 'Confirmed'),
    (153, 128, 128, 85, 497, 1, 'TK-0128-0128-00153', 260.0, 'Confirmed'),
    (154, 129, 129, 88, 307, 2, 'TK-0129-0129-00154', 270.0, 'Checked-in'),
    (155, 130, 130, 91, 21, 1, 'TK-0130-0130-00155', 280.0, 'Confirmed'),
    (156, 130, 131, 91, 22, 1, 'TK-0130-0131-00156', 280.0, 'Confirmed'),
    (157, 131, 131, 94, 455, 2, 'TK-0131-0131-00157', 290.0, 'Confirmed'),
    (158, 132, 132, 97, 145, 4, 'TK-0132-0132-00158', 1000.0, 'Confirmed'),
    (159, 133, 133, 100, 579, 3, 'TK-0133-0133-00159', 595.0, 'Boarded'),
    (160, 134, 134, 103, 293, 3, 'TK-0134-0134-00160', 610.0, 'Confirmed'),
    (161, 135, 135, 106, 7, 3, 'TK-0135-0135-00161', 625.0, 'Confirmed'),
    (162, 135, 136, 106, 8, 3, 'TK-0135-0136-00162', 625.0, 'Confirmed'),
    (163, 136, 136, 109, 441, 3, 'TK-0136-0136-00163', 640.0, 'Confirmed'),
    (164, 137, 137, 112, 155, 3, 'TK-0137-0137-00164', 655.0, 'Boarded'),
    (165, 138, 138, 115, 565, 3, 'TK-0138-0138-00165', 670.0, 'Checked-in'),
    (166, 139, 139, 118, 303, 2, 'TK-0139-0139-00166', 220.0, 'Confirmed'),
    (167, 140, 140, 121, 17, 1, 'TK-0140-0140-00167', 230.0, 'Confirmed'),
    (168, 140, 141, 121, 18, 1, 'TK-0140-0141-00168', 230.0, 'Confirmed'),
    (169, 141, 141, 124, 451, 2, 'TK-0141-0141-00169', 240.0, 'Confirmed'),
    (170, 142, 142, 127, 165, 1, 'TK-0142-0142-00170', 250.0, 'Boarded'),
    (171, 143, 143, 130, 551, 2, 'TK-0143-0143-00171', 260.0, 'Checked-in'),
    (172, 144, 144, 133, 289, 4, 'TK-0144-0144-00172', 1050.0, 'Confirmed'),
    (173, 145, 145, 136, 3, 3, 'TK-0145-0145-00173', 625.0, 'Confirmed'),
    (174, 145, 146, 136, 4, 3, 'TK-0145-0146-00174', 625.0, 'Confirmed'),
    (175, 146, 146, 139, 437, 3, 'TK-0146-0146-00175', 640.0, 'Confirmed'),
    (176, 147, 147, 142, 151, 3, 'TK-0147-0147-00176', 655.0, 'Boarded'),
    (177, 148, 148, 145, 489, 3, 'TK-0148-0148-00177', 670.0, 'Checked-in'),
    (178, 149, 149, 148, 299, 3, 'TK-0149-0149-00178', 685.0, 'Confirmed'),
    (179, 150, 150, 151, 13, 3, 'TK-0150-0150-00179', 550.0, 'Confirmed'),
    (180, 150, 151, 151, 14, 3, 'TK-0150-0151-00180', 550.0, 'Cancelled'),
    (181, 151, 151, 154, 447, 2, 'TK-0151-0151-00181', 190.0, 'Boarded'),
    (182, 152, 152, 157, 161, 1, 'TK-0152-0152-00182', 200.0, 'Checked-in'),
    (183, 153, 153, 160, 595, 2, 'TK-0153-0153-00183', 210.0, 'Confirmed'),
    (184, 154, 154, 163, 309, 1, 'TK-0154-0154-00184', 220.0, 'Confirmed'),
    (185, 155, 155, 166, 23, 2, 'TK-0155-0155-00185', 230.0, 'Confirmed'),
    (186, 155, 156, 166, 24, 2, 'TK-0155-0156-00186', 230.0, 'Confirmed'),
    (187, 156, 156, 169, 433, 4, 'TK-0156-0156-00187', 1100.0, 'Boarded'),
    (188, 157, 157, 172, 147, 3, 'TK-0157-0157-00188', 655.0, 'Checked-in'),
    (189, 158, 158, 175, 557, 3, 'TK-0158-0158-00189', 670.0, 'Confirmed'),
    (190, 159, 159, 178, 295, 3, 'TK-0159-0159-00190', 685.0, 'Confirmed'),
    (191, 160, 160, 181, 9, 3, 'TK-0160-0160-00191', 550.0, 'Confirmed'),
    (192, 160, 161, 181, 10, 3, 'TK-0160-0161-00192', 550.0, 'Confirmed'),
    (193, 161, 161, 184, 443, 3, 'TK-0161-0161-00193', 565.0, 'Boarded'),
    (194, 162, 162, 187, 157, 3, 'TK-0162-0162-00194', 580.0, 'Confirmed'),
    (195, 163, 163, 190, 543, 2, 'TK-0163-0163-00195', 310.0, 'Confirmed'),
    (196, 164, 164, 193, 305, 1, 'TK-0164-0164-00196', 320.0, 'Confirmed'),
    (197, 165, 165, 196, 19, 2, 'TK-0165-0165-00197', 180.0, 'Boarded'),
    (198, 165, 166, 196, 20, 2, 'TK-0165-0166-00198', 180.0, 'Boarded'),
    (199, 166, 166, 199, 453, 1, 'TK-0166-0166-00199', 190.0, 'Checked-in'),
    (200, 167, 167, 202, 167, 2, 'TK-0167-0167-00200', 200.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (201, 168, 168, 205, 481, 4, 'TK-0168-0168-00201', 1150.0, 'Confirmed'),
    (202, 169, 169, 208, 291, 3, 'TK-0169-0169-00202', 685.0, 'Confirmed'),
    (203, 170, 170, 211, 5, 3, 'TK-0170-0170-00203', 550.0, 'Boarded'),
    (204, 170, 171, 211, 6, 3, 'TK-0170-0171-00204', 550.0, 'Boarded'),
    (205, 171, 171, 214, 439, 3, 'TK-0171-0171-00205', 565.0, 'Checked-in'),
    (206, 172, 172, 217, 153, 3, 'TK-0172-0172-00206', 580.0, 'Confirmed'),
    (207, 173, 173, 220, 587, 3, 'TK-0173-0173-00207', 595.0, 'Confirmed'),
    (208, 174, 174, 223, 301, 3, 'TK-0174-0174-00208', 610.0, 'Confirmed'),
    (209, 175, 175, 226, 15, 2, 'TK-0175-0175-00209', 280.0, 'Boarded'),
    (210, 175, 176, 226, 16, 2, 'TK-0175-0176-00210', 280.0, 'Boarded'),
    (211, 176, 176, 229, 449, 1, 'TK-0176-0176-00211', 290.0, 'Confirmed'),
    (212, 177, 177, 232, 163, 2, 'TK-0177-0177-00212', 300.0, 'Confirmed'),
    (213, 178, 178, 235, 573, 1, 'TK-0178-0178-00213', 310.0, 'Confirmed'),
    (214, 179, 179, 238, 311, 2, 'TK-0179-0179-00214', 320.0, 'Boarded'),
    (215, 180, 180, 241, 1, 4, 'TK-0180-0180-00215', 950.0, 'Boarded'),
    (216, 180, 181, 241, 2, 4, 'TK-0180-0181-00216', 950.0, 'Boarded'),
    (217, 181, 181, 244, 435, 3, 'TK-0181-0181-00217', 565.0, 'Confirmed'),
    (218, 182, 182, 247, 149, 3, 'TK-0182-0182-00218', 580.0, 'Confirmed'),
    (219, 183, 183, 250, 535, 3, 'TK-0183-0183-00219', 595.0, 'Confirmed'),
    (220, 184, 184, 253, 297, 3, 'TK-0184-0184-00220', 610.0, 'Cancelled'),
    (221, 185, 185, 256, 11, 3, 'TK-0185-0185-00221', 625.0, 'Checked-in'),
    (222, 185, 186, 256, 12, 3, 'TK-0185-0186-00222', 625.0, 'Checked-in'),
    (223, 186, 186, 259, 445, 3, 'TK-0186-0186-00223', 640.0, 'Confirmed'),
    (224, 187, 187, 262, 159, 2, 'TK-0187-0187-00224', 250.0, 'Confirmed'),
    (225, 188, 188, 265, 497, 1, 'TK-0188-0188-00225', 260.0, 'Confirmed'),
    (226, 189, 189, 268, 307, 2, 'TK-0189-0189-00226', 270.0, 'Boarded'),
    (227, 190, 190, 271, 21, 1, 'TK-0190-0190-00227', 280.0, 'Confirmed'),
    (228, 190, 191, 271, 22, 1, 'TK-0190-0191-00228', 280.0, 'Confirmed'),
    (229, 191, 191, 274, 455, 2, 'TK-0191-0191-00229', 290.0, 'Confirmed'),
    (230, 192, 192, 277, 145, 4, 'TK-0192-0192-00230', 1000.0, 'Confirmed'),
    (231, 193, 193, 280, 579, 3, 'TK-0193-0193-00231', 595.0, 'Boarded'),
    (232, 194, 194, 283, 293, 3, 'TK-0194-0194-00232', 610.0, 'Checked-in'),
    (233, 195, 195, 286, 7, 3, 'TK-0195-0195-00233', 625.0, 'Confirmed'),
    (234, 195, 196, 286, 8, 3, 'TK-0195-0196-00234', 625.0, 'Confirmed'),
    (235, 196, 196, 289, 441, 3, 'TK-0196-0196-00235', 640.0, 'Confirmed'),
    (236, 197, 197, 292, 155, 3, 'TK-0197-0197-00236', 655.0, 'Confirmed'),
    (237, 198, 198, 295, 565, 3, 'TK-0198-0198-00237', 670.0, 'Boarded'),
    (238, 199, 199, 298, 303, 2, 'TK-0199-0199-00238', 220.0, 'Checked-in'),
    (239, 200, 200, 1, 17, 1, 'TK-0200-0200-00239', 230.0, 'Boarded'),
    (240, 200, 201, 1, 18, 1, 'TK-0200-0201-00240', 230.0, 'Boarded'),
    (241, 201, 201, 4, 451, 2, 'TK-0201-0201-00241', 240.0, 'Checked-in'),
    (242, 202, 202, 7, 165, 1, 'TK-0202-0202-00242', 250.0, 'Confirmed'),
    (243, 203, 203, 10, 551, 2, 'TK-0203-0203-00243', 260.0, 'Confirmed'),
    (244, 204, 204, 13, 289, 4, 'TK-0204-0204-00244', 1050.0, 'Confirmed'),
    (245, 205, 205, 16, 3, 3, 'TK-0205-0205-00245', 625.0, 'Boarded'),
    (246, 205, 206, 16, 4, 3, 'TK-0205-0206-00246', 625.0, 'Boarded'),
    (247, 206, 206, 19, 437, 3, 'TK-0206-0206-00247', 640.0, 'Confirmed'),
    (248, 207, 207, 22, 151, 3, 'TK-0207-0207-00248', 655.0, 'Confirmed'),
    (249, 208, 208, 25, 489, 3, 'TK-0208-0208-00249', 670.0, 'Confirmed'),
    (250, 209, 209, 28, 299, 3, 'TK-0209-0209-00250', 685.0, 'Boarded');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (251, 210, 210, 31, 13, 3, 'TK-0210-0210-00251', 550.0, 'Checked-in'),
    (252, 210, 211, 31, 14, 3, 'TK-0210-0211-00252', 550.0, 'Checked-in'),
    (253, 211, 211, 34, 447, 2, 'TK-0211-0211-00253', 190.0, 'Confirmed'),
    (254, 212, 212, 37, 161, 1, 'TK-0212-0212-00254', 200.0, 'Confirmed'),
    (255, 213, 213, 40, 595, 2, 'TK-0213-0213-00255', 210.0, 'Confirmed'),
    (256, 214, 214, 43, 309, 1, 'TK-0214-0214-00256', 220.0, 'Boarded'),
    (257, 215, 215, 46, 23, 2, 'TK-0215-0215-00257', 230.0, 'Checked-in'),
    (258, 215, 216, 46, 24, 2, 'TK-0215-0216-00258', 230.0, 'Checked-in'),
    (259, 216, 216, 49, 433, 4, 'TK-0216-0216-00259', 1100.0, 'Confirmed'),
    (260, 217, 217, 52, 147, 3, 'TK-0217-0217-00260', 655.0, 'Confirmed'),
    (261, 218, 218, 55, 557, 3, 'TK-0218-0218-00261', 670.0, 'Confirmed'),
    (262, 219, 219, 58, 295, 3, 'TK-0219-0219-00262', 685.0, 'Boarded'),
    (263, 220, 220, 61, 9, 3, 'TK-0220-0220-00263', 550.0, 'Confirmed'),
    (264, 220, 221, 61, 10, 3, 'TK-0220-0221-00264', 550.0, 'Confirmed'),
    (265, 221, 221, 64, 443, 3, 'TK-0221-0221-00265', 565.0, 'Confirmed'),
    (266, 222, 222, 67, 157, 3, 'TK-0222-0222-00266', 580.0, 'Confirmed'),
    (267, 223, 223, 70, 543, 2, 'TK-0223-0223-00267', 310.0, 'Boarded'),
    (268, 224, 224, 73, 305, 1, 'TK-0224-0224-00268', 320.0, 'Boarded'),
    (269, 225, 225, 76, 19, 2, 'TK-0225-0225-00269', 180.0, 'Confirmed'),
    (270, 225, 226, 76, 20, 2, 'TK-0225-0226-00270', 180.0, 'Confirmed'),
    (271, 226, 226, 79, 453, 1, 'TK-0226-0226-00271', 190.0, 'Confirmed'),
    (272, 227, 227, 82, 167, 2, 'TK-0227-0227-00272', 200.0, 'Confirmed'),
    (273, 228, 228, 85, 481, 4, 'TK-0228-0228-00273', 1150.0, 'Confirmed'),
    (274, 229, 229, 88, 291, 3, 'TK-0229-0229-00274', 685.0, 'Checked-in'),
    (275, 230, 230, 91, 5, 3, 'TK-0230-0230-00275', 550.0, 'Cancelled'),
    (276, 230, 231, 91, 6, 3, 'TK-0230-0231-00276', 550.0, 'Cancelled'),
    (277, 231, 231, 94, 439, 3, 'TK-0231-0231-00277', 565.0, 'Confirmed'),
    (278, 232, 232, 97, 153, 3, 'TK-0232-0232-00278', 580.0, 'Confirmed'),
    (279, 233, 233, 100, 587, 3, 'TK-0233-0233-00279', 595.0, 'Boarded'),
    (280, 234, 234, 103, 301, 3, 'TK-0234-0234-00280', 610.0, 'Confirmed'),
    (281, 235, 235, 106, 15, 2, 'TK-0235-0235-00281', 280.0, 'Confirmed'),
    (282, 235, 236, 106, 16, 2, 'TK-0235-0236-00282', 280.0, 'Confirmed'),
    (283, 236, 236, 109, 449, 1, 'TK-0236-0236-00283', 290.0, 'Confirmed'),
    (284, 237, 237, 112, 163, 2, 'TK-0237-0237-00284', 300.0, 'Boarded'),
    (285, 238, 238, 115, 573, 1, 'TK-0238-0238-00285', 310.0, 'Checked-in'),
    (286, 239, 239, 118, 311, 2, 'TK-0239-0239-00286', 320.0, 'Confirmed'),
    (287, 240, 240, 121, 1, 4, 'TK-0240-0240-00287', 950.0, 'Confirmed'),
    (288, 240, 241, 121, 2, 4, 'TK-0240-0241-00288', 950.0, 'Confirmed'),
    (289, 241, 241, 124, 435, 3, 'TK-0241-0241-00289', 565.0, 'Confirmed'),
    (290, 242, 242, 127, 149, 3, 'TK-0242-0242-00290', 580.0, 'Boarded'),
    (291, 243, 243, 130, 535, 3, 'TK-0243-0243-00291', 595.0, 'Checked-in'),
    (292, 244, 244, 133, 297, 3, 'TK-0244-0244-00292', 610.0, 'Confirmed'),
    (293, 245, 245, 136, 11, 3, 'TK-0245-0245-00293', 625.0, 'Confirmed'),
    (294, 245, 246, 136, 12, 3, 'TK-0245-0246-00294', 625.0, 'Confirmed'),
    (295, 246, 246, 139, 445, 3, 'TK-0246-0246-00295', 640.0, 'Confirmed'),
    (296, 247, 247, 142, 159, 2, 'TK-0247-0247-00296', 250.0, 'Boarded'),
    (297, 248, 248, 145, 497, 1, 'TK-0248-0248-00297', 260.0, 'Checked-in'),
    (298, 249, 249, 148, 307, 2, 'TK-0249-0249-00298', 270.0, 'Confirmed'),
    (299, 250, 250, 151, 21, 1, 'TK-0250-0250-00299', 280.0, 'Confirmed'),
    (300, 250, 251, 151, 22, 1, 'TK-0250-0251-00300', 280.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (301, 251, 251, 154, 455, 2, 'TK-0251-0251-00301', 290.0, 'Boarded'),
    (302, 252, 252, 157, 145, 4, 'TK-0252-0252-00302', 1000.0, 'Checked-in'),
    (303, 253, 253, 160, 579, 3, 'TK-0253-0253-00303', 595.0, 'Confirmed'),
    (304, 254, 254, 163, 293, 3, 'TK-0254-0254-00304', 610.0, 'Confirmed'),
    (305, 255, 255, 166, 7, 3, 'TK-0255-0255-00305', 625.0, 'Cancelled'),
    (306, 255, 256, 166, 8, 3, 'TK-0255-0256-00306', 625.0, 'Confirmed'),
    (307, 256, 256, 169, 441, 3, 'TK-0256-0256-00307', 640.0, 'Boarded'),
    (308, 257, 257, 172, 155, 3, 'TK-0257-0257-00308', 655.0, 'Checked-in'),
    (309, 258, 258, 175, 565, 3, 'TK-0258-0258-00309', 670.0, 'Confirmed'),
    (310, 259, 259, 178, 303, 2, 'TK-0259-0259-00310', 220.0, 'Confirmed'),
    (311, 260, 260, 181, 17, 1, 'TK-0260-0260-00311', 230.0, 'Confirmed'),
    (312, 260, 261, 181, 18, 1, 'TK-0260-0261-00312', 230.0, 'Confirmed'),
    (313, 261, 261, 184, 451, 2, 'TK-0261-0261-00313', 240.0, 'Boarded'),
    (314, 262, 262, 187, 165, 1, 'TK-0262-0262-00314', 250.0, 'Confirmed'),
    (315, 263, 263, 190, 551, 2, 'TK-0263-0263-00315', 260.0, 'Confirmed'),
    (316, 264, 264, 193, 289, 4, 'TK-0264-0264-00316', 1050.0, 'Confirmed'),
    (317, 265, 265, 196, 3, 3, 'TK-0265-0265-00317', 625.0, 'Boarded'),
    (318, 265, 266, 196, 4, 3, 'TK-0265-0266-00318', 625.0, 'Boarded'),
    (319, 266, 266, 199, 437, 3, 'TK-0266-0266-00319', 640.0, 'Checked-in'),
    (320, 267, 267, 202, 151, 3, 'TK-0267-0267-00320', 655.0, 'Confirmed'),
    (321, 268, 268, 205, 489, 3, 'TK-0268-0268-00321', 670.0, 'Confirmed'),
    (322, 269, 269, 208, 299, 3, 'TK-0269-0269-00322', 685.0, 'Confirmed'),
    (323, 270, 270, 211, 13, 3, 'TK-0270-0270-00323', 550.0, 'Boarded'),
    (324, 270, 271, 211, 14, 3, 'TK-0270-0271-00324', 550.0, 'Boarded'),
    (325, 271, 271, 214, 447, 2, 'TK-0271-0271-00325', 190.0, 'Checked-in'),
    (326, 272, 272, 217, 161, 1, 'TK-0272-0272-00326', 200.0, 'Confirmed'),
    (327, 273, 273, 220, 595, 2, 'TK-0273-0273-00327', 210.0, 'Confirmed'),
    (328, 274, 274, 223, 309, 1, 'TK-0274-0274-00328', 220.0, 'Confirmed'),
    (329, 275, 275, 226, 23, 2, 'TK-0275-0275-00329', 230.0, 'Boarded'),
    (330, 275, 276, 226, 24, 2, 'TK-0275-0276-00330', 230.0, 'Boarded'),
    (331, 276, 276, 229, 433, 4, 'TK-0276-0276-00331', 1100.0, 'Confirmed'),
    (332, 277, 277, 232, 147, 3, 'TK-0277-0277-00332', 655.0, 'Confirmed'),
    (333, 278, 278, 235, 557, 3, 'TK-0278-0278-00333', 670.0, 'Confirmed'),
    (334, 279, 279, 238, 295, 3, 'TK-0279-0279-00334', 685.0, 'Boarded'),
    (335, 280, 280, 241, 9, 3, 'TK-0280-0280-00335', 550.0, 'Boarded'),
    (336, 280, 281, 241, 10, 3, 'TK-0280-0281-00336', 550.0, 'Boarded'),
    (337, 281, 281, 244, 443, 3, 'TK-0281-0281-00337', 565.0, 'Confirmed'),
    (338, 282, 282, 247, 157, 3, 'TK-0282-0282-00338', 580.0, 'Confirmed'),
    (339, 283, 283, 250, 543, 2, 'TK-0283-0283-00339', 310.0, 'Confirmed'),
    (340, 284, 284, 253, 305, 1, 'TK-0284-0284-00340', 320.0, 'Boarded'),
    (341, 285, 285, 256, 19, 2, 'TK-0285-0285-00341', 180.0, 'Checked-in'),
    (342, 285, 286, 256, 20, 2, 'TK-0285-0286-00342', 180.0, 'Checked-in'),
    (343, 286, 286, 259, 453, 1, 'TK-0286-0286-00343', 190.0, 'Confirmed'),
    (344, 287, 287, 262, 167, 2, 'TK-0287-0287-00344', 200.0, 'Confirmed'),
    (345, 288, 288, 265, 481, 4, 'TK-0288-0288-00345', 1150.0, 'Confirmed'),
    (346, 289, 289, 268, 291, 3, 'TK-0289-0289-00346', 685.0, 'Boarded'),
    (347, 290, 290, 271, 5, 3, 'TK-0290-0290-00347', 550.0, 'Confirmed'),
    (348, 290, 291, 271, 6, 3, 'TK-0290-0291-00348', 550.0, 'Confirmed'),
    (349, 291, 291, 274, 439, 3, 'TK-0291-0291-00349', 565.0, 'Confirmed'),
    (350, 292, 292, 277, 153, 3, 'TK-0292-0292-00350', 580.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (351, 293, 293, 280, 587, 3, 'TK-0293-0293-00351', 595.0, 'Boarded'),
    (352, 294, 294, 283, 301, 3, 'TK-0294-0294-00352', 610.0, 'Checked-in'),
    (353, 295, 295, 286, 15, 2, 'TK-0295-0295-00353', 280.0, 'Confirmed'),
    (354, 295, 296, 286, 16, 2, 'TK-0295-0296-00354', 280.0, 'Confirmed'),
    (355, 296, 296, 289, 449, 1, 'TK-0296-0296-00355', 290.0, 'Confirmed'),
    (356, 297, 297, 292, 163, 2, 'TK-0297-0297-00356', 300.0, 'Confirmed'),
    (357, 298, 298, 295, 573, 1, 'TK-0298-0298-00357', 310.0, 'Boarded'),
    (358, 299, 299, 298, 311, 2, 'TK-0299-0299-00358', 320.0, 'Checked-in'),
    (359, 300, 300, 1, 1, 4, 'TK-0300-0300-00359', 950.0, 'Boarded'),
    (360, 300, 301, 1, 2, 4, 'TK-0300-0301-00360', 950.0, 'Boarded'),
    (361, 301, 301, 4, 435, 3, 'TK-0301-0301-00361', 565.0, 'Checked-in'),
    (362, 302, 302, 7, 149, 3, 'TK-0302-0302-00362', 580.0, 'Confirmed'),
    (363, 303, 303, 10, 535, 3, 'TK-0303-0303-00363', 595.0, 'Confirmed'),
    (364, 304, 304, 13, 297, 3, 'TK-0304-0304-00364', 610.0, 'Confirmed'),
    (365, 305, 305, 16, 11, 3, 'TK-0305-0305-00365', 625.0, 'Boarded'),
    (366, 305, 306, 16, 12, 3, 'TK-0305-0306-00366', 625.0, 'Boarded'),
    (367, 306, 306, 19, 445, 3, 'TK-0306-0306-00367', 640.0, 'Confirmed'),
    (368, 307, 307, 22, 159, 2, 'TK-0307-0307-00368', 250.0, 'Confirmed'),
    (369, 308, 308, 25, 497, 1, 'TK-0308-0308-00369', 260.0, 'Confirmed'),
    (370, 309, 309, 28, 307, 2, 'TK-0309-0309-00370', 270.0, 'Boarded'),
    (371, 310, 310, 31, 21, 1, 'TK-0310-0310-00371', 280.0, 'Cancelled'),
    (372, 310, 311, 31, 22, 1, 'TK-0310-0311-00372', 280.0, 'Cancelled'),
    (373, 311, 311, 34, 455, 2, 'TK-0311-0311-00373', 290.0, 'Confirmed'),
    (374, 312, 312, 37, 145, 4, 'TK-0312-0312-00374', 1000.0, 'Confirmed'),
    (375, 313, 313, 40, 579, 3, 'TK-0313-0313-00375', 595.0, 'Confirmed'),
    (376, 314, 314, 43, 293, 3, 'TK-0314-0314-00376', 610.0, 'Boarded'),
    (377, 315, 315, 46, 7, 3, 'TK-0315-0315-00377', 625.0, 'Checked-in'),
    (378, 315, 316, 46, 8, 3, 'TK-0315-0316-00378', 625.0, 'Checked-in'),
    (379, 316, 316, 49, 441, 3, 'TK-0316-0316-00379', 640.0, 'Confirmed'),
    (380, 317, 317, 52, 155, 3, 'TK-0317-0317-00380', 655.0, 'Confirmed'),
    (381, 318, 318, 55, 565, 3, 'TK-0318-0318-00381', 670.0, 'Confirmed'),
    (382, 319, 319, 58, 303, 2, 'TK-0319-0319-00382', 220.0, 'Boarded'),
    (383, 320, 320, 61, 17, 1, 'TK-0320-0320-00383', 230.0, 'Confirmed'),
    (384, 320, 321, 61, 18, 1, 'TK-0320-0321-00384', 230.0, 'Confirmed'),
    (385, 321, 321, 64, 451, 2, 'TK-0321-0321-00385', 240.0, 'Confirmed'),
    (386, 322, 322, 67, 165, 1, 'TK-0322-0322-00386', 250.0, 'Confirmed'),
    (387, 323, 323, 70, 551, 2, 'TK-0323-0323-00387', 260.0, 'Boarded'),
    (388, 324, 324, 73, 289, 4, 'TK-0324-0324-00388', 1050.0, 'Boarded'),
    (389, 325, 325, 76, 3, 3, 'TK-0325-0325-00389', 625.0, 'Confirmed'),
    (390, 325, 326, 76, 4, 3, 'TK-0325-0326-00390', 625.0, 'Confirmed'),
    (391, 326, 326, 79, 437, 3, 'TK-0326-0326-00391', 640.0, 'Confirmed'),
    (392, 327, 327, 82, 151, 3, 'TK-0327-0327-00392', 655.0, 'Confirmed'),
    (393, 328, 328, 85, 489, 3, 'TK-0328-0328-00393', 670.0, 'Confirmed'),
    (394, 329, 329, 88, 299, 3, 'TK-0329-0329-00394', 685.0, 'Checked-in'),
    (395, 330, 330, 91, 13, 3, 'TK-0330-0330-00395', 550.0, 'Confirmed'),
    (396, 330, 331, 91, 14, 3, 'TK-0330-0331-00396', 550.0, 'Confirmed'),
    (397, 331, 331, 94, 447, 2, 'TK-0331-0331-00397', 190.0, 'Confirmed'),
    (398, 332, 332, 97, 161, 1, 'TK-0332-0332-00398', 200.0, 'Confirmed'),
    (399, 333, 333, 100, 595, 2, 'TK-0333-0333-00399', 210.0, 'Boarded'),
    (400, 334, 334, 103, 309, 1, 'TK-0334-0334-00400', 220.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (401, 335, 335, 106, 23, 2, 'TK-0335-0335-00401', 230.0, 'Confirmed'),
    (402, 335, 336, 106, 24, 2, 'TK-0335-0336-00402', 230.0, 'Confirmed'),
    (403, 336, 336, 109, 433, 4, 'TK-0336-0336-00403', 1100.0, 'Confirmed'),
    (404, 337, 337, 112, 147, 3, 'TK-0337-0337-00404', 655.0, 'Boarded'),
    (405, 338, 338, 115, 557, 3, 'TK-0338-0338-00405', 670.0, 'Checked-in'),
    (406, 339, 339, 118, 295, 3, 'TK-0339-0339-00406', 685.0, 'Confirmed'),
    (407, 340, 340, 121, 9, 3, 'TK-0340-0340-00407', 550.0, 'Confirmed'),
    (408, 340, 341, 121, 10, 3, 'TK-0340-0341-00408', 550.0, 'Confirmed'),
    (409, 341, 341, 124, 443, 3, 'TK-0341-0341-00409', 565.0, 'Confirmed'),
    (410, 342, 342, 127, 157, 3, 'TK-0342-0342-00410', 580.0, 'Boarded'),
    (411, 343, 343, 130, 543, 2, 'TK-0343-0343-00411', 310.0, 'Checked-in'),
    (412, 344, 344, 133, 305, 1, 'TK-0344-0344-00412', 320.0, 'Confirmed'),
    (413, 345, 345, 136, 19, 2, 'TK-0345-0345-00413', 180.0, 'Confirmed'),
    (414, 345, 346, 136, 20, 2, 'TK-0345-0346-00414', 180.0, 'Confirmed'),
    (415, 346, 346, 139, 453, 1, 'TK-0346-0346-00415', 190.0, 'Confirmed'),
    (416, 347, 347, 142, 167, 2, 'TK-0347-0347-00416', 200.0, 'Boarded'),
    (417, 348, 348, 145, 481, 4, 'TK-0348-0348-00417', 1150.0, 'Checked-in'),
    (418, 349, 349, 148, 291, 3, 'TK-0349-0349-00418', 685.0, 'Confirmed'),
    (419, 350, 350, 151, 5, 3, 'TK-0350-0350-00419', 550.0, 'Confirmed'),
    (420, 350, 351, 151, 6, 3, 'TK-0350-0351-00420', 550.0, 'Confirmed'),
    (421, 351, 351, 154, 439, 3, 'TK-0351-0351-00421', 565.0, 'Boarded'),
    (422, 352, 352, 157, 153, 3, 'TK-0352-0352-00422', 580.0, 'Checked-in'),
    (423, 353, 353, 160, 587, 3, 'TK-0353-0353-00423', 595.0, 'Confirmed'),
    (424, 354, 354, 163, 301, 3, 'TK-0354-0354-00424', 610.0, 'Confirmed'),
    (425, 355, 355, 166, 15, 2, 'TK-0355-0355-00425', 280.0, 'Confirmed'),
    (426, 355, 356, 166, 16, 2, 'TK-0355-0356-00426', 280.0, 'Confirmed'),
    (427, 356, 356, 169, 449, 1, 'TK-0356-0356-00427', 290.0, 'Boarded'),
    (428, 357, 357, 172, 163, 2, 'TK-0357-0357-00428', 300.0, 'Checked-in'),
    (429, 358, 358, 175, 573, 1, 'TK-0358-0358-00429', 310.0, 'Confirmed'),
    (430, 359, 359, 178, 311, 2, 'TK-0359-0359-00430', 320.0, 'Confirmed'),
    (431, 360, 360, 181, 1, 4, 'TK-0360-0360-00431', 950.0, 'Confirmed'),
    (432, 360, 361, 181, 2, 4, 'TK-0360-0361-00432', 950.0, 'Confirmed'),
    (433, 361, 361, 184, 435, 3, 'TK-0361-0361-00433', 565.0, 'Boarded'),
    (434, 362, 362, 187, 149, 3, 'TK-0362-0362-00434', 580.0, 'Confirmed'),
    (435, 363, 363, 190, 535, 3, 'TK-0363-0363-00435', 595.0, 'Confirmed'),
    (436, 364, 364, 193, 297, 3, 'TK-0364-0364-00436', 610.0, 'Confirmed'),
    (437, 365, 365, 196, 11, 3, 'TK-0365-0365-00437', 625.0, 'Boarded'),
    (438, 365, 366, 196, 12, 3, 'TK-0365-0366-00438', 625.0, 'Boarded'),
    (439, 366, 366, 199, 445, 3, 'TK-0366-0366-00439', 640.0, 'Checked-in'),
    (440, 367, 367, 202, 159, 2, 'TK-0367-0367-00440', 250.0, 'Confirmed'),
    (441, 368, 368, 205, 497, 1, 'TK-0368-0368-00441', 260.0, 'Confirmed'),
    (442, 369, 369, 208, 307, 2, 'TK-0369-0369-00442', 270.0, 'Confirmed'),
    (443, 370, 370, 211, 21, 1, 'TK-0370-0370-00443', 280.0, 'Boarded'),
    (444, 370, 371, 211, 22, 1, 'TK-0370-0371-00444', 280.0, 'Boarded'),
    (445, 371, 371, 214, 455, 2, 'TK-0371-0371-00445', 290.0, 'Checked-in'),
    (446, 372, 372, 217, 145, 4, 'TK-0372-0372-00446', 1000.0, 'Confirmed'),
    (447, 373, 373, 220, 579, 3, 'TK-0373-0373-00447', 595.0, 'Confirmed'),
    (448, 374, 374, 223, 293, 3, 'TK-0374-0374-00448', 610.0, 'Confirmed'),
    (449, 375, 375, 226, 7, 3, 'TK-0375-0375-00449', 625.0, 'Boarded'),
    (450, 375, 376, 226, 8, 3, 'TK-0375-0376-00450', 625.0, 'Boarded');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (451, 376, 376, 229, 441, 3, 'TK-0376-0376-00451', 640.0, 'Confirmed'),
    (452, 377, 377, 232, 155, 3, 'TK-0377-0377-00452', 655.0, 'Confirmed'),
    (453, 378, 378, 235, 565, 3, 'TK-0378-0378-00453', 670.0, 'Confirmed'),
    (454, 379, 379, 238, 303, 2, 'TK-0379-0379-00454', 220.0, 'Boarded'),
    (455, 380, 380, 241, 17, 1, 'TK-0380-0380-00455', 230.0, 'Boarded'),
    (456, 380, 381, 241, 18, 1, 'TK-0380-0381-00456', 230.0, 'Boarded'),
    (457, 381, 381, 244, 451, 2, 'TK-0381-0381-00457', 240.0, 'Confirmed'),
    (458, 382, 382, 247, 165, 1, 'TK-0382-0382-00458', 250.0, 'Confirmed'),
    (459, 383, 383, 250, 551, 2, 'TK-0383-0383-00459', 260.0, 'Confirmed'),
    (460, 384, 384, 253, 289, 4, 'TK-0384-0384-00460', 1050.0, 'Boarded'),
    (461, 385, 385, 256, 3, 3, 'TK-0385-0385-00461', 625.0, 'Checked-in'),
    (462, 385, 386, 256, 4, 3, 'TK-0385-0386-00462', 625.0, 'Checked-in'),
    (463, 386, 386, 259, 437, 3, 'TK-0386-0386-00463', 640.0, 'Confirmed'),
    (464, 387, 387, 262, 151, 3, 'TK-0387-0387-00464', 655.0, 'Confirmed'),
    (465, 388, 388, 265, 489, 3, 'TK-0388-0388-00465', 670.0, 'Confirmed'),
    (466, 389, 389, 268, 299, 3, 'TK-0389-0389-00466', 685.0, 'Boarded'),
    (467, 390, 390, 271, 13, 3, 'TK-0390-0390-00467', 550.0, 'Confirmed'),
    (468, 390, 391, 271, 14, 3, 'TK-0390-0391-00468', 550.0, 'Confirmed'),
    (469, 391, 391, 274, 447, 2, 'TK-0391-0391-00469', 190.0, 'Confirmed'),
    (470, 392, 392, 277, 161, 1, 'TK-0392-0392-00470', 200.0, 'Confirmed'),
    (471, 393, 393, 280, 595, 2, 'TK-0393-0393-00471', 210.0, 'Boarded'),
    (472, 394, 394, 283, 309, 1, 'TK-0394-0394-00472', 220.0, 'Checked-in'),
    (473, 395, 395, 286, 23, 2, 'TK-0395-0395-00473', 230.0, 'Confirmed'),
    (474, 395, 396, 286, 24, 2, 'TK-0395-0396-00474', 230.0, 'Confirmed'),
    (475, 396, 396, 289, 433, 4, 'TK-0396-0396-00475', 1100.0, 'Confirmed'),
    (476, 397, 397, 292, 147, 3, 'TK-0397-0397-00476', 655.0, 'Confirmed'),
    (477, 398, 398, 295, 557, 3, 'TK-0398-0398-00477', 670.0, 'Boarded'),
    (478, 399, 399, 298, 295, 3, 'TK-0399-0399-00478', 685.0, 'Checked-in'),
    (479, 400, 400, 1, 9, 3, 'TK-0400-0400-00479', 550.0, 'Boarded'),
    (480, 400, 401, 1, 10, 3, 'TK-0400-0401-00480', 550.0, 'Boarded'),
    (481, 401, 401, 4, 443, 3, 'TK-0401-0401-00481', 565.0, 'Checked-in'),
    (482, 402, 402, 7, 157, 3, 'TK-0402-0402-00482', 580.0, 'Confirmed'),
    (483, 403, 403, 10, 543, 2, 'TK-0403-0403-00483', 310.0, 'Confirmed'),
    (484, 404, 404, 13, 305, 1, 'TK-0404-0404-00484', 320.0, 'Confirmed'),
    (485, 405, 405, 16, 19, 2, 'TK-0405-0405-00485', 180.0, 'Boarded'),
    (486, 405, 406, 16, 20, 2, 'TK-0405-0406-00486', 180.0, 'Boarded'),
    (487, 406, 406, 19, 453, 1, 'TK-0406-0406-00487', 190.0, 'Confirmed'),
    (488, 407, 407, 22, 167, 2, 'TK-0407-0407-00488', 200.0, 'Confirmed'),
    (489, 408, 408, 25, 481, 4, 'TK-0408-0408-00489', 1150.0, 'Confirmed'),
    (490, 409, 409, 28, 291, 3, 'TK-0409-0409-00490', 685.0, 'Boarded'),
    (491, 410, 410, 31, 5, 3, 'TK-0410-0410-00491', 550.0, 'Checked-in'),
    (492, 410, 411, 31, 6, 3, 'TK-0410-0411-00492', 550.0, 'Checked-in'),
    (493, 411, 411, 34, 439, 3, 'TK-0411-0411-00493', 565.0, 'Confirmed'),
    (494, 412, 412, 37, 153, 3, 'TK-0412-0412-00494', 580.0, 'Confirmed'),
    (495, 413, 413, 40, 587, 3, 'TK-0413-0413-00495', 595.0, 'Confirmed'),
    (496, 414, 414, 43, 301, 3, 'TK-0414-0414-00496', 610.0, 'Boarded'),
    (497, 415, 415, 46, 15, 2, 'TK-0415-0415-00497', 280.0, 'Cancelled'),
    (498, 415, 416, 46, 16, 2, 'TK-0415-0416-00498', 280.0, 'Cancelled'),
    (499, 416, 416, 49, 449, 1, 'TK-0416-0416-00499', 290.0, 'Confirmed'),
    (500, 417, 417, 52, 163, 2, 'TK-0417-0417-00500', 300.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (501, 418, 418, 55, 573, 1, 'TK-0418-0418-00501', 310.0, 'Confirmed'),
    (502, 419, 419, 58, 311, 2, 'TK-0419-0419-00502', 320.0, 'Boarded'),
    (503, 420, 420, 61, 1, 4, 'TK-0420-0420-00503', 950.0, 'Confirmed'),
    (504, 420, 421, 61, 2, 4, 'TK-0420-0421-00504', 950.0, 'Confirmed'),
    (505, 421, 421, 64, 435, 3, 'TK-0421-0421-00505', 565.0, 'Confirmed'),
    (506, 422, 422, 67, 149, 3, 'TK-0422-0422-00506', 580.0, 'Confirmed'),
    (507, 423, 423, 70, 535, 3, 'TK-0423-0423-00507', 595.0, 'Boarded'),
    (508, 424, 424, 73, 297, 3, 'TK-0424-0424-00508', 610.0, 'Boarded'),
    (509, 425, 425, 76, 11, 3, 'TK-0425-0425-00509', 625.0, 'Confirmed'),
    (510, 425, 426, 76, 12, 3, 'TK-0425-0426-00510', 625.0, 'Confirmed'),
    (511, 426, 426, 79, 445, 3, 'TK-0426-0426-00511', 640.0, 'Confirmed'),
    (512, 427, 427, 82, 159, 2, 'TK-0427-0427-00512', 250.0, 'Confirmed'),
    (513, 428, 428, 85, 497, 1, 'TK-0428-0428-00513', 260.0, 'Confirmed'),
    (514, 429, 429, 88, 307, 2, 'TK-0429-0429-00514', 270.0, 'Checked-in'),
    (515, 430, 430, 91, 21, 1, 'TK-0430-0430-00515', 280.0, 'Confirmed'),
    (516, 430, 431, 91, 22, 1, 'TK-0430-0431-00516', 280.0, 'Confirmed'),
    (517, 431, 431, 94, 455, 2, 'TK-0431-0431-00517', 290.0, 'Confirmed'),
    (518, 432, 432, 97, 145, 4, 'TK-0432-0432-00518', 1000.0, 'Confirmed'),
    (519, 433, 433, 100, 579, 3, 'TK-0433-0433-00519', 595.0, 'Boarded'),
    (520, 434, 434, 103, 293, 3, 'TK-0434-0434-00520', 610.0, 'Confirmed'),
    (521, 435, 435, 106, 7, 3, 'TK-0435-0435-00521', 625.0, 'Confirmed'),
    (522, 435, 436, 106, 8, 3, 'TK-0435-0436-00522', 625.0, 'Confirmed'),
    (523, 436, 436, 109, 441, 3, 'TK-0436-0436-00523', 640.0, 'Confirmed'),
    (524, 437, 437, 112, 155, 3, 'TK-0437-0437-00524', 655.0, 'Boarded'),
    (525, 438, 438, 115, 565, 3, 'TK-0438-0438-00525', 670.0, 'Checked-in'),
    (526, 439, 439, 118, 303, 2, 'TK-0439-0439-00526', 220.0, 'Confirmed'),
    (527, 440, 440, 121, 17, 1, 'TK-0440-0440-00527', 230.0, 'Confirmed'),
    (528, 440, 441, 121, 18, 1, 'TK-0440-0441-00528', 230.0, 'Confirmed'),
    (529, 441, 441, 124, 451, 2, 'TK-0441-0441-00529', 240.0, 'Confirmed'),
    (530, 442, 442, 127, 165, 1, 'TK-0442-0442-00530', 250.0, 'Boarded'),
    (531, 443, 443, 130, 551, 2, 'TK-0443-0443-00531', 260.0, 'Checked-in'),
    (532, 444, 444, 133, 289, 4, 'TK-0444-0444-00532', 1050.0, 'Confirmed'),
    (533, 445, 445, 136, 3, 3, 'TK-0445-0445-00533', 625.0, 'Confirmed'),
    (534, 445, 446, 136, 4, 3, 'TK-0445-0446-00534', 625.0, 'Confirmed'),
    (535, 446, 446, 139, 437, 3, 'TK-0446-0446-00535', 640.0, 'Confirmed'),
    (536, 447, 447, 142, 151, 3, 'TK-0447-0447-00536', 655.0, 'Boarded'),
    (537, 448, 448, 145, 489, 3, 'TK-0448-0448-00537', 670.0, 'Checked-in'),
    (538, 449, 449, 148, 299, 3, 'TK-0449-0449-00538', 685.0, 'Confirmed'),
    (539, 450, 450, 151, 13, 3, 'TK-0450-0450-00539', 550.0, 'Confirmed'),
    (540, 450, 451, 151, 14, 3, 'TK-0450-0451-00540', 550.0, 'Confirmed'),
    (541, 451, 451, 154, 447, 2, 'TK-0451-0451-00541', 190.0, 'Boarded'),
    (542, 452, 452, 157, 161, 1, 'TK-0452-0452-00542', 200.0, 'Checked-in'),
    (543, 453, 453, 160, 595, 2, 'TK-0453-0453-00543', 210.0, 'Confirmed'),
    (544, 454, 454, 163, 309, 1, 'TK-0454-0454-00544', 220.0, 'Confirmed'),
    (545, 455, 455, 166, 23, 2, 'TK-0455-0455-00545', 230.0, 'Confirmed'),
    (546, 455, 456, 166, 24, 2, 'TK-0455-0456-00546', 230.0, 'Confirmed'),
    (547, 456, 456, 169, 433, 4, 'TK-0456-0456-00547', 1100.0, 'Boarded'),
    (548, 457, 457, 172, 147, 3, 'TK-0457-0457-00548', 655.0, 'Checked-in'),
    (549, 458, 458, 175, 557, 3, 'TK-0458-0458-00549', 670.0, 'Confirmed'),
    (550, 459, 459, 178, 295, 3, 'TK-0459-0459-00550', 685.0, 'Confirmed');
GO

INSERT INTO Ticket (TicketID, BookingID, PassengerID, FlightID, SeatID, FareClassID, TicketNumber, TicketPrice, TicketStatus) VALUES
    (551, 460, 460, 181, 9, 3, 'TK-0460-0460-00551', 550.0, 'Confirmed'),
    (552, 460, 461, 181, 10, 3, 'TK-0460-0461-00552', 550.0, 'Confirmed'),
    (553, 461, 461, 184, 443, 3, 'TK-0461-0461-00553', 565.0, 'Boarded'),
    (554, 462, 462, 187, 157, 3, 'TK-0462-0462-00554', 580.0, 'Confirmed'),
    (555, 463, 463, 190, 543, 2, 'TK-0463-0463-00555', 310.0, 'Confirmed'),
    (556, 464, 464, 193, 305, 1, 'TK-0464-0464-00556', 320.0, 'Confirmed'),
    (557, 465, 465, 196, 19, 2, 'TK-0465-0465-00557', 180.0, 'Boarded'),
    (558, 465, 466, 196, 20, 2, 'TK-0465-0466-00558', 180.0, 'Boarded'),
    (559, 466, 466, 199, 453, 1, 'TK-0466-0466-00559', 190.0, 'Checked-in'),
    (560, 467, 467, 202, 167, 2, 'TK-0467-0467-00560', 200.0, 'Confirmed'),
    (561, 468, 468, 205, 481, 4, 'TK-0468-0468-00561', 1150.0, 'Confirmed'),
    (562, 469, 469, 208, 291, 3, 'TK-0469-0469-00562', 685.0, 'Confirmed'),
    (563, 470, 470, 211, 5, 3, 'TK-0470-0470-00563', 550.0, 'Boarded'),
    (564, 470, 471, 211, 6, 3, 'TK-0470-0471-00564', 550.0, 'Boarded'),
    (565, 471, 471, 214, 439, 3, 'TK-0471-0471-00565', 565.0, 'Checked-in'),
    (566, 472, 472, 217, 153, 3, 'TK-0472-0472-00566', 580.0, 'Confirmed'),
    (567, 473, 473, 220, 587, 3, 'TK-0473-0473-00567', 595.0, 'Confirmed'),
    (568, 474, 474, 223, 301, 3, 'TK-0474-0474-00568', 610.0, 'Confirmed'),
    (569, 475, 475, 226, 15, 2, 'TK-0475-0475-00569', 280.0, 'Boarded'),
    (570, 475, 476, 226, 16, 2, 'TK-0475-0476-00570', 280.0, 'Boarded'),
    (571, 476, 476, 229, 449, 1, 'TK-0476-0476-00571', 290.0, 'Confirmed'),
    (572, 477, 477, 232, 163, 2, 'TK-0477-0477-00572', 300.0, 'Confirmed'),
    (573, 478, 478, 235, 573, 1, 'TK-0478-0478-00573', 310.0, 'Confirmed'),
    (574, 479, 479, 238, 311, 2, 'TK-0479-0479-00574', 320.0, 'Boarded'),
    (575, 480, 480, 241, 1, 4, 'TK-0480-0480-00575', 950.0, 'Boarded'),
    (576, 480, 481, 241, 2, 4, 'TK-0480-0481-00576', 950.0, 'Boarded'),
    (577, 481, 481, 244, 435, 3, 'TK-0481-0481-00577', 565.0, 'Confirmed'),
    (578, 482, 482, 247, 149, 3, 'TK-0482-0482-00578', 580.0, 'Confirmed'),
    (579, 483, 483, 250, 535, 3, 'TK-0483-0483-00579', 595.0, 'Confirmed'),
    (580, 484, 484, 253, 297, 3, 'TK-0484-0484-00580', 610.0, 'Boarded'),
    (581, 485, 485, 256, 11, 3, 'TK-0485-0485-00581', 625.0, 'Checked-in'),
    (582, 485, 486, 256, 12, 3, 'TK-0485-0486-00582', 625.0, 'Checked-in'),
    (583, 486, 486, 259, 445, 3, 'TK-0486-0486-00583', 640.0, 'Confirmed'),
    (584, 487, 487, 262, 159, 2, 'TK-0487-0487-00584', 250.0, 'Confirmed'),
    (585, 488, 488, 265, 497, 1, 'TK-0488-0488-00585', 260.0, 'Confirmed'),
    (586, 489, 489, 268, 307, 2, 'TK-0489-0489-00586', 270.0, 'Boarded'),
    (587, 490, 490, 271, 21, 1, 'TK-0490-0490-00587', 280.0, 'Confirmed'),
    (588, 490, 491, 271, 22, 1, 'TK-0490-0491-00588', 280.0, 'Confirmed'),
    (589, 491, 491, 274, 455, 2, 'TK-0491-0491-00589', 290.0, 'Confirmed'),
    (590, 492, 492, 277, 145, 4, 'TK-0492-0492-00590', 1000.0, 'Confirmed'),
    (591, 493, 493, 280, 579, 3, 'TK-0493-0493-00591', 595.0, 'Boarded'),
    (592, 494, 494, 283, 293, 3, 'TK-0494-0494-00592', 610.0, 'Checked-in'),
    (593, 495, 495, 286, 7, 3, 'TK-0495-0495-00593', 625.0, 'Confirmed'),
    (594, 495, 496, 286, 8, 3, 'TK-0495-0496-00594', 625.0, 'Confirmed'),
    (595, 496, 496, 289, 441, 3, 'TK-0496-0496-00595', 640.0, 'Confirmed'),
    (596, 497, 497, 292, 155, 3, 'TK-0497-0497-00596', 655.0, 'Confirmed'),
    (597, 498, 498, 295, 565, 3, 'TK-0498-0498-00597', 670.0, 'Boarded'),
    (598, 499, 499, 298, 303, 2, 'TK-0499-0499-00598', 220.0, 'Checked-in'),
    (599, 500, 500, 1, 17, 1, 'TK-0500-0500-00599', 230.0, 'Boarded'),
    (600, 500, 501, 1, 18, 1, 'TK-0500-0501-00600', 230.0, 'Boarded');










-- =====================================================================
-- PART 3: QUERIES
-- =====================================================================

-- ---------------- UPDATE and DELETE (Lecture 4) ----------------
UPDATE Flight
SET FlightStatus = 'Delayed'
WHERE FlightID = 10;

UPDATE Passenger
SET Phone = '+92-300-9998877'
WHERE PassengerID = 1;

DELETE FROM Baggage
WHERE BaggageID = 1333;
GO

-- ---------------- Retrieving columns, WHERE, operators (Lecture 5) ----------------
-- All columns
SELECT * FROM Airline;

-- Specific columns
SELECT FullName, Email, Phone
FROM Passenger;

-- Comparison operator
SELECT FlightID, DepartureDateTime, FlightStatus
FROM Flight
WHERE FlightStatus <> 'Scheduled';

-- Logical operators AND, OR, NOT
SELECT *
FROM Aircraft
WHERE AircraftStatus = 'Maintenance'
   OR AircraftStatus = 'Grounded';

SELECT *
FROM Route
WHERE DistanceKM > 1000
  AND NOT DistanceKM > 3000;

-- BETWEEN, IN and arithmetic operators
SELECT PaymentID, BookingID, Amount,
       Amount * 0.05 AS SurchargeAmount,
       Amount + Amount * 0.05 AS TotalWithSurcharge,
       PaymentMethod, PaymentDate
FROM Payment
WHERE Amount BETWEEN 200 AND 800
  AND PaymentMethod IN ('Credit Card', 'Debit Card', 'Bank Transfer')
  AND PaymentStatus = 'Completed'
ORDER BY Amount;

-- NOT IN
SELECT AirportName, City, Country
FROM Airport
WHERE Country NOT IN ('Pakistan', 'Saudi Arabia');

-- LIKE with wildcards % and _
SELECT PassengerID, FullName, Email, PassportNumber
FROM Passenger
WHERE (FullName LIKE 'A%' OR FullName LIKE '%Khan%')
  AND PassportNumber LIKE 'P_%'
ORDER BY FullName;

-- DISTINCT
SELECT DISTINCT Country
FROM Airport;

-- TOP with ORDER BY
SELECT TOP 5 *
FROM Ticket
ORDER BY TicketPrice DESC;

-- ORDER BY two columns
SELECT AirlineID, FullName, Role
FROM CrewMember
ORDER BY AirlineID ASC, FullName DESC;

-- Column alias and table alias
SELECT a.AirportName AS Airport_Name, a.IATACode AS Code
FROM Airport AS a;

-- UNION removes duplicates, UNION ALL keeps them
SELECT FullName FROM Passenger
UNION
SELECT FullName FROM CrewMember;

SELECT FullName FROM Passenger
UNION ALL
SELECT FullName FROM CrewMember;

-- Date functions
SELECT GETDATE() AS TodayDateTime, CURRENT_TIMESTAMP AS CurrentTimeStamp;

SELECT FlightID,
       YEAR(DepartureDateTime) AS FlightYear,
       MONTH(DepartureDateTime) AS FlightMonth,
       DAY(DepartureDateTime) AS FlightDay
FROM Flight
WHERE FlightID <= 10;

-- Lahore to Karachi flights on 16 November 2026
SELECT f.FlightID, al.AirlineName, dep.City AS OriginCity, arr.City AS DestinationCity,
       f.DepartureDateTime, f.ArrivalDateTime, f.FlightStatus
FROM Flight f
JOIN Airline al ON f.AirlineID = al.AirlineID
JOIN Route r ON f.RouteID = r.RouteID
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
WHERE dep.City = 'Lahore'
  AND arr.City = 'Karachi'
  AND YEAR(f.DepartureDateTime) = 2026
  AND MONTH(f.DepartureDateTime) = 11
  AND DAY(f.DepartureDateTime) = 16
ORDER BY f.DepartureDateTime;
GO

-- ---------------- JOINS (Lectures 8 and 9) ----------------
-- INNER JOIN (equi join)
SELECT f.FlightID, al.AirlineName, r.DistanceKM, f.DepartureDateTime, f.FlightStatus
FROM Flight f
INNER JOIN Airline al ON f.AirlineID = al.AirlineID
INNER JOIN Route r ON f.RouteID = r.RouteID
WHERE f.FlightStatus = 'Scheduled'
ORDER BY f.FlightID;

-- Natural join idea (SQL Server has no NATURAL JOIN, so we join the common column)
SELECT f.FlightID, f.AirlineID, al.AirlineName, al.IATACode, al.Country
FROM Flight f
JOIN Airline al ON f.AirlineID = al.AirlineID
WHERE al.Country = 'Pakistan'
ORDER BY f.FlightID;

-- LEFT JOIN
SELECT f.FlightID, f.FlightStatus, t.TicketID, t.TicketNumber, t.TicketPrice
FROM Flight f
LEFT JOIN Ticket t ON f.FlightID = t.FlightID
WHERE f.FlightID BETWEEN 1 AND 5
ORDER BY f.FlightID, t.TicketID;

-- RIGHT JOIN
SELECT m.ModelID, m.ModelName, m.Capacity, a.AircraftID, a.RegistrationNo, a.AircraftStatus
FROM Aircraft a
RIGHT JOIN AircraftModel m ON a.ModelID = m.ModelID
ORDER BY m.Capacity DESC;

-- FULL JOIN
SELECT a.RegistrationNo, f.FlightID
FROM Aircraft a
FULL JOIN Flight f ON a.AircraftID = f.AircraftID;

-- SELF JOIN: pairs of airports in the same country
SELECT a.AirportName AS Airport1, b.AirportName AS Airport2, a.Country
FROM Airport a
JOIN Airport b ON a.Country = b.Country
WHERE a.AirportID < b.AirportID;

-- Rows with no match (IS NULL): aircraft that have no flight
SELECT a.AircraftID, a.RegistrationNo
FROM Aircraft a
LEFT JOIN Flight f ON a.AircraftID = f.AircraftID
WHERE f.FlightID IS NULL;

-- COALESCE: replace NULL with text
SELECT a.RegistrationNo,
       COALESCE(CAST(f.FlightID AS VARCHAR(20)), 'No Flight') AS Flight
FROM Aircraft a
LEFT JOIN Flight f ON a.AircraftID = f.AircraftID;

-- Condition in WHERE (filters the final result)
SELECT a.RegistrationNo, f.FlightID, f.FlightStatus
FROM Aircraft a
LEFT JOIN Flight f ON a.AircraftID = f.AircraftID
WHERE f.FlightStatus = 'Delayed';

-- Condition in ON (keeps all aircraft)
SELECT a.RegistrationNo, f.FlightID, f.FlightStatus
FROM Aircraft a
LEFT JOIN Flight f ON a.AircraftID = f.AircraftID
                  AND f.FlightStatus = 'Delayed';
GO

-- ---------------- Aggregate functions (Lecture 9) ----------------
SELECT COUNT(*) AS TotalTickets,
       SUM(TicketPrice) AS TotalRevenue,
       AVG(TicketPrice) AS AveragePrice,
       MIN(TicketPrice) AS MinimumPrice,
       MAX(TicketPrice) AS MaximumPrice
FROM Ticket;

SELECT COUNT(*) AS AllRows,
       COUNT(f.FlightID) AS MatchedFlights,
       COUNT(DISTINCT a.AircraftID) AS TotalAircraft
FROM Aircraft a
LEFT JOIN Flight f ON a.AircraftID = f.AircraftID;

-- ---------------- GROUP BY and HAVING (Lecture 10) ----------------
-- Without JOIN
SELECT FlightStatus, COUNT(*) AS TotalFlights
FROM Flight
GROUP BY FlightStatus;

SELECT AirlineID, COUNT(*) AS TotalCrew
FROM CrewMember
WHERE EmploymentStatus = 'Active'
GROUP BY AirlineID
HAVING COUNT(*) > 10
ORDER BY TotalCrew DESC;

-- With LEFT JOIN
SELECT al.AirlineName, COUNT(a.AircraftID) AS TotalAircraft
FROM Airline al
LEFT JOIN Aircraft a ON al.AirlineID = a.AirlineID
GROUP BY al.AirlineName;

-- Route revenue: JOIN + WHERE + GROUP BY + HAVING
SELECT r.RouteID, dep.City AS OriginCity, arr.City AS DestinationCity,
       COUNT(t.TicketID) AS TotalTicketsSold,
       SUM(t.TicketPrice) AS TotalRevenue,
       AVG(t.TicketPrice) AS AveragePrice,
       MIN(t.TicketPrice) AS MinimumPrice,
       MAX(t.TicketPrice) AS MaximumPrice
FROM Route r
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
JOIN Flight f ON r.RouteID = f.RouteID
JOIN Ticket t ON f.FlightID = t.FlightID
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY r.RouteID, dep.City, arr.City
HAVING COUNT(t.TicketID) >= 20
   AND SUM(t.TicketPrice) > 5000
ORDER BY TotalRevenue DESC;
GO

-- ---------------- Nested queries / Subqueries (Lecture 6) ----------------
-- Price greater than average
SELECT TicketID, TicketNumber, TicketPrice, TicketStatus
FROM Ticket
WHERE TicketPrice > (SELECT AVG(TicketPrice) FROM Ticket)
ORDER BY TicketPrice DESC;

-- Subquery with =
SELECT TicketNumber, TicketPrice
FROM Ticket
WHERE FareClassID = (SELECT FareClassID FROM FareClass WHERE ClassName = 'First Class');

-- IN
SELECT PassengerID, FullName, Email, PassportNumber
FROM Passenger
WHERE PassengerID IN (SELECT PassengerID FROM Ticket WHERE FareClassID = 3)
ORDER BY PassengerID;

-- NOT IN: free seats on flight 1
SELECT s.SeatID, s.SeatNumber, s.CabinClass, a.RegistrationNo
FROM Flight f
JOIN Aircraft a ON f.AircraftID = a.AircraftID
JOIN Seat s ON a.AircraftID = s.AircraftID
WHERE f.FlightID = 1
  AND s.SeatID NOT IN (SELECT SeatID
                       FROM Ticket
                       WHERE FlightID = 1
                         AND TicketStatus IN ('Issued', 'Confirmed', 'Checked-in', 'Boarded'))
ORDER BY s.SeatNumber;

-- ANY: higher than at least one Economy ticket
SELECT t.TicketID, p.FullName, fc.ClassName, t.TicketPrice
FROM Ticket t
JOIN Passenger p ON t.PassengerID = p.PassengerID
JOIN FareClass fc ON t.FareClassID = fc.FareClassID
WHERE fc.ClassName <> 'Economy'
  AND t.TicketPrice > ANY (SELECT TicketPrice FROM Ticket WHERE FareClassID = 1)
ORDER BY t.TicketPrice;

-- ALL: higher than every Economy ticket
SELECT t.TicketID, p.FullName, fc.ClassName, t.TicketPrice
FROM Ticket t
JOIN Passenger p ON t.PassengerID = p.PassengerID
JOIN FareClass fc ON t.FareClassID = fc.FareClassID
WHERE fc.ClassName <> 'Economy'
  AND t.TicketPrice > ALL (SELECT TicketPrice FROM Ticket WHERE FareClassID = 1)
ORDER BY t.TicketPrice DESC;

-- EXISTS: airlines that have flights
SELECT al.AirlineName
FROM Airline al
WHERE EXISTS (SELECT * FROM Flight f WHERE f.AirlineID = al.AirlineID);

-- NOT EXISTS: airports not used in any route
SELECT ap.AirportName
FROM Airport ap
WHERE NOT EXISTS (SELECT * FROM Route r
                  WHERE r.DepartureAirportID = ap.AirportID
                     OR r.ArrivalAirportID = ap.AirportID);

-- Correlated subquery: highest ticket price in each fare class
SELECT t1.TicketNumber, t1.FareClassID, t1.TicketPrice
FROM Ticket t1
WHERE t1.TicketPrice = (SELECT MAX(t2.TicketPrice)
                        FROM Ticket t2
                        WHERE t2.FareClassID = t1.FareClassID);

-- COUNT in subquery: aircraft used in more than 30 flights
SELECT a.RegistrationNo
FROM Aircraft a
WHERE (SELECT COUNT(*) FROM Flight f WHERE f.AircraftID = a.AircraftID) > 30;

-- DISTINCT with NOT: passengers on delayed flights
SELECT DISTINCT p.PassengerID, p.FullName, p.Email, p.Phone, f.FlightID, f.FlightStatus
FROM Passenger p
JOIN Ticket t ON p.PassengerID = t.PassengerID
JOIN Flight f ON t.FlightID = f.FlightID
WHERE f.FlightStatus = 'Delayed'
  AND NOT (t.TicketStatus = 'Cancelled')
ORDER BY p.FullName;

-- TOP 10 big active aircraft
SELECT TOP 10 a.AircraftID, a.RegistrationNo, al.AirlineName,
       m.Manufacturer, m.ModelName, m.Capacity
FROM Aircraft a
JOIN Airline al ON a.AirlineID = al.AirlineID
JOIN AircraftModel m ON a.ModelID = m.ModelID
WHERE m.Capacity >= 200
  AND a.AircraftStatus = 'Active'
ORDER BY m.Capacity DESC;
GO

-- ---------------- VIEWS: create, alter, drop ----------------
CREATE VIEW vw_FlightScheduleDetails AS
SELECT f.FlightID, al.AirlineName, dep.City AS OriginCity, arr.City AS DestinationCity,
       f.DepartureDateTime, f.ArrivalDateTime, f.FlightStatus
FROM Flight f
JOIN Airline al ON f.AirlineID = al.AirlineID
JOIN Route r ON f.RouteID = r.RouteID
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID;
GO

ALTER VIEW vw_FlightScheduleDetails AS
SELECT f.FlightID, al.AirlineName, dep.City AS OriginCity, arr.City AS DestinationCity,
       f.DepartureDateTime, f.ArrivalDateTime, f.FlightStatus,
       ac.RegistrationNo AS AircraftTailNumber
FROM Flight f
JOIN Airline al ON f.AirlineID = al.AirlineID
JOIN Route r ON f.RouteID = r.RouteID
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
JOIN Aircraft ac ON f.AircraftID = ac.AircraftID;
GO

SELECT TOP 10 * FROM vw_FlightScheduleDetails;
GO

CREATE VIEW vw_TemporaryView AS
SELECT AirlineID, AirlineName, Country FROM Airline;
GO

DROP VIEW vw_TemporaryView;
GO

-- ---------------- DDL and DML on a practice table (Lectures 2 and 4) ----------------
-- A separate table is used so that project data stays safe
CREATE TABLE PracticePassenger (
    PassengerID INT PRIMARY KEY,
    Name        VARCHAR(50) NOT NULL,
    Age         INT CHECK (Age >= 0)
);
GO

INSERT INTO PracticePassenger VALUES (1, 'Ali', 22), (2, 'Sara', 17);
UPDATE PracticePassenger SET Age = 23 WHERE PassengerID = 1;
DELETE FROM PracticePassenger WHERE Age < 18;
SELECT * FROM PracticePassenger;
TRUNCATE TABLE PracticePassenger;                  -- removes all rows
EXEC sp_rename 'PracticePassenger', 'PracticeRecord';   -- RENAME
GO
DROP TABLE PracticeRecord;                         -- removes the table
GO

-- ---------------- TCL: COMMIT, ROLLBACK, SAVEPOINT (Lecture 2) ----------------
BEGIN TRANSACTION;
    UPDATE Passenger SET Phone = '+92-300-1111111' WHERE PassengerID = 2;
COMMIT;

BEGIN TRANSACTION;
    UPDATE Passenger SET Phone = '+92-300-2222222' WHERE PassengerID = 3;
    SAVE TRANSACTION Point1;                        -- savepoint
    UPDATE Passenger SET Phone = '+92-300-3333333' WHERE PassengerID = 4;
    ROLLBACK TRANSACTION Point1;                    -- undo only the last update
ROLLBACK;                                           -- undo the rest
GO

-- ---------------- DCL: GRANT and REVOKE (Lecture 2) ----------------
DROP USER IF EXISTS DemoUser;
CREATE USER DemoUser WITHOUT LOGIN;
GRANT SELECT ON Flight TO DemoUser;
REVOKE SELECT ON Flight FROM DemoUser;
DROP USER DemoUser;
GO

-- =====================================================================
-- PART 4: DATABASE DESIGN THEORY (NORMALIZATION)
-- =====================================================================
/*
INFORMAL DESIGN GUIDELINES
1. Each table stores one thing only (Passenger, Flight, Booking ...).
2. Do not repeat data: airline name is stored once, other tables keep AirlineID.
   This avoids insert, update and delete anomalies.
3. Avoid columns that are mostly NULL.
4. Join tables on primary key / foreign key, so no false (spurious) rows appear.

FUNCTIONAL DEPENDENCY: A -> B means the value of A decides the value of B.
FULL dependency   : column needs the WHOLE composite key.
   FlightCrewAssignment: (FlightID, CrewID) -> AssignedRole
PARTIAL dependency: column needs only PART of the key.
   If we stored CrewName in FlightCrewAssignment, then CrewID -> CrewName
   would be partial. So CrewName (FullName) is kept in CrewMember.

NORMAL FORMS (based on primary key)
1NF: every column has one single value, no repeating groups.
2NF: 1NF and no partial dependency.
3NF: 2NF and no transitive dependency (non-key column -> non-key column).

NOTE: In Flight, FlightID -> AircraftID -> AirlineID is a transitive
dependency, because Aircraft already stores AirlineID. So Flight is in 2NF
but not strictly in 3NF. It can be fixed by removing AirlineID from Flight
and getting the airline through Aircraft.
*/

-- Full dependency example: role depends on flight AND crew member
SELECT fca.FlightID, fca.CrewID, c.FullName, fca.AssignedRole
FROM FlightCrewAssignment fca
JOIN CrewMember c ON fca.CrewID = c.CrewID
WHERE fca.FlightID = 1;

-- Check: flight airline should match aircraft airline (0 rows = data is consistent)
SELECT f.FlightID
FROM Flight f
JOIN Aircraft a ON f.AircraftID = a.AircraftID
WHERE f.AirlineID <> a.AirlineID;
GO

-- =====================================================================
-- PART 5: REPORT AND ANALYSIS QUERIES (Q1 - Q24, easy to difficult)
-- Each query has: the question, the SQL, and a short explanation.
-- Take one screenshot of the output of every query.
-- [REPORT] marks the queries that work as business reports.
-- =====================================================================

-- ---------------------- LEVEL 1: BASIC ----------------------

-- Q1. Which flights are delayed or cancelled?
-- Explanation: WHERE filters only the flights with a problem and ORDER BY puts the earliest first.
SELECT FlightID, DepartureDateTime, ArrivalDateTime, FlightStatus
FROM Flight
WHERE FlightStatus IN ('Delayed', 'Cancelled')
ORDER BY DepartureDateTime;
GO

-- Q2. Which are the 10 most expensive tickets?
-- Explanation: ORDER BY ... DESC sorts from high to low and TOP 10 keeps only the first 10 rows.
SELECT TOP 10 TicketNumber, TicketPrice, TicketStatus
FROM Ticket
ORDER BY TicketPrice DESC;
GO

-- Q3. Which passengers have a name that starts with the letter A? (first 15)
-- Explanation: LIKE 'A%' matches any name that begins with A.
SELECT TOP 15 PassengerID, FullName, Email
FROM Passenger
WHERE FullName LIKE 'A%'
ORDER BY FullName;
GO

-- Q4. Give a summary of all tickets: how many, total sales, average, lowest and highest price.
-- Explanation: Aggregate functions turn many rows into one summary row.
SELECT COUNT(*)         AS TotalTickets,
       SUM(TicketPrice) AS TotalSales,
       AVG(TicketPrice) AS AveragePrice,
       MIN(TicketPrice) AS LowestPrice,
       MAX(TicketPrice) AS HighestPrice
FROM Ticket;
GO

-- Q5. How many flights are there in each status?
-- Explanation: GROUP BY makes one group per status and COUNT(*) counts the flights in it.
SELECT FlightStatus, COUNT(*) AS TotalFlights
FROM Flight
GROUP BY FlightStatus
ORDER BY TotalFlights DESC;
GO

-- ---------------------- LEVEL 2: JOINS AND GROUPING ----------------------

-- Q6. How many flights does each airline operate?
-- Explanation: INNER JOIN brings the airline name from the Airline table, then we count flights per airline.
SELECT al.AirlineName, COUNT(f.FlightID) AS TotalFlights
FROM Airline al
INNER JOIN Flight f ON al.AirlineID = f.AirlineID
GROUP BY al.AirlineName
ORDER BY TotalFlights DESC;
GO

-- Q7. Which flights have sold more than 8 tickets?
-- Explanation: WHERE removes cancelled tickets first, then HAVING keeps only the groups with more than 8 tickets.
SELECT TOP 15 t.FlightID, COUNT(*) AS TicketsSold, SUM(t.TicketPrice) AS Revenue
FROM Ticket t
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY t.FlightID
HAVING COUNT(*) > 8
ORDER BY TicketsSold DESC, t.FlightID;
GO

-- Q8. Show the next 15 scheduled flights with airline, origin and destination city.
-- Explanation: One flight needs data from five tables, so we join Flight, Airline, Route and Airport (two times).
SELECT TOP 15 f.FlightID, al.AirlineName, dep.City AS Origin, arr.City AS Destination,
       f.DepartureDateTime
FROM Flight f
JOIN Airline al ON f.AirlineID = al.AirlineID
JOIN Route r    ON f.RouteID = r.RouteID
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
WHERE f.FlightStatus = 'Scheduled'
ORDER BY f.DepartureDateTime, f.FlightID;
GO

-- Q9. [REPORT] How much money did each fare class earn?
-- Explanation: We join Ticket with FareClass, ignore cancelled tickets and add up the prices per class.
SELECT fc.ClassName, COUNT(t.TicketID) AS TicketsSold, SUM(t.TicketPrice) AS TotalRevenue,
       AVG(t.TicketPrice) AS AveragePrice
FROM FareClass fc
JOIN Ticket t ON fc.FareClassID = t.FareClassID
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY fc.ClassName
ORDER BY TotalRevenue DESC;
GO

-- Q10. How many flights has each aircraft operated, including aircraft that never flew?
-- Explanation: LEFT JOIN keeps all aircraft; the ones without flights get a count of 0.
SELECT a.AircraftID, a.RegistrationNo, a.AircraftStatus, COUNT(f.FlightID) AS FlightsOperated
FROM Aircraft a
LEFT JOIN Flight f ON a.AircraftID = f.AircraftID
GROUP BY a.AircraftID, a.RegistrationNo, a.AircraftStatus
ORDER BY FlightsOperated DESC, a.AircraftID;
GO

-- Q11. How many aircraft do we have of each model?
-- Explanation: RIGHT JOIN keeps every model, even if no aircraft of that model exists.
SELECT m.Manufacturer, m.ModelName, COUNT(a.AircraftID) AS TotalAircraft
FROM Aircraft a
RIGHT JOIN AircraftModel m ON a.ModelID = m.ModelID
GROUP BY m.Manufacturer, m.ModelName
ORDER BY TotalAircraft DESC;
GO

-- ---------------------- LEVEL 3: SUBQUERIES AND SET OPERATIONS ----------------------

-- Q12. Which tickets cost more than the average ticket price? (first 15)
-- Explanation: The inner query finds the average price; the outer query keeps tickets above it.
SELECT TOP 15 TicketNumber, TicketPrice, TicketStatus
FROM Ticket
WHERE TicketPrice > (SELECT AVG(TicketPrice) FROM Ticket)
ORDER BY TicketPrice DESC, TicketNumber;
GO

-- Q13. Which passengers have travelled in First Class? (first 15)
-- Explanation: The subquery finds the First Class tickets; IN keeps passengers whose ID is in that list.
SELECT TOP 15 PassengerID, FullName, Email
FROM Passenger
WHERE PassengerID IN (SELECT PassengerID
                      FROM Ticket
                      WHERE FareClassID = (SELECT FareClassID FROM FareClass WHERE ClassName = 'First Class'))
ORDER BY FullName;
GO

-- Q14. Which airports are not used in any route?
-- Explanation: NOT EXISTS keeps an airport only when no route starts or ends there.
SELECT ap.AirportID, ap.AirportName, ap.City
FROM Airport ap
WHERE NOT EXISTS (SELECT 1
                  FROM Route r
                  WHERE r.DepartureAirportID = ap.AirportID
                     OR r.ArrivalAirportID = ap.AirportID);
GO

-- Q15. Which tickets cost more than the average of their own fare class? (first 15)
-- Explanation: This is a correlated subquery: the inner query runs again for every ticket using that ticket's fare class.
SELECT TOP 15 t1.TicketNumber, t1.FareClassID, t1.TicketPrice
FROM Ticket t1
WHERE t1.TicketPrice > (SELECT AVG(t2.TicketPrice)
                        FROM Ticket t2
                        WHERE t2.FareClassID = t1.FareClassID)
ORDER BY t1.TicketPrice DESC, t1.TicketNumber;
GO

-- Q16. UNION: Which cities are either a departure or an arrival city of any route?
-- Explanation: UNION joins two result lists and removes duplicates.
SELECT dep.City
FROM Route r JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
UNION
SELECT arr.City
FROM Route r JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
ORDER BY City;
GO

-- Q17. INTERSECT: Which cities are both a departure and an arrival city?
-- Explanation: INTERSECT returns only the rows that are present in both lists.
SELECT dep.City
FROM Route r JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
INTERSECT
SELECT arr.City
FROM Route r JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
ORDER BY City;
GO

-- Q18. EXCEPT: Which airports exist in the Airport table but are not used in any route?
-- Explanation: EXCEPT removes from the first list everything that appears in the next lists.
SELECT AirportID, City
FROM Airport
WHERE AirportID IN (SELECT AirportID FROM Airport
                    EXCEPT
                    SELECT DepartureAirportID FROM Route
                    EXCEPT
                    SELECT ArrivalAirportID FROM Route)
ORDER BY City;
GO

-- ---------------------- LEVEL 4: REPORTS (advanced) ----------------------

-- Q19. [REPORT] Route revenue report: which routes earn the most money?
-- Explanation: Five tables are joined, cancelled tickets are ignored, and HAVING keeps only routes with at least 15 tickets sold.
SELECT TOP 10 r.RouteID, dep.City AS Origin, arr.City AS Destination,
       COUNT(t.TicketID)  AS TicketsSold,
       SUM(t.TicketPrice) AS TotalRevenue,
       AVG(t.TicketPrice) AS AveragePrice
FROM Route r
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
JOIN Flight f    ON r.RouteID = f.RouteID
JOIN Ticket t    ON f.FlightID = t.FlightID
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY r.RouteID, dep.City, arr.City
HAVING COUNT(t.TicketID) >= 15
ORDER BY TotalRevenue DESC;
GO

-- Q20. [REPORT] Daily report: how many flights and how much revenue per day? (first 10 days)
-- Explanation: CAST turns the date-time into a date so we can group by day.
SELECT TOP 10 CAST(f.DepartureDateTime AS DATE) AS FlightDay,
       COUNT(DISTINCT f.FlightID) AS Flights,
       COUNT(t.TicketID)          AS TicketsSold,
       SUM(t.TicketPrice)         AS Revenue
FROM Flight f
JOIN Ticket t ON f.FlightID = t.FlightID
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY CAST(f.DepartureDateTime AS DATE)
ORDER BY FlightDay;
GO

-- Q21. [REPORT] Seat occupancy report: how full is each flight? (15 fullest flights)
-- Explanation: Tickets sold divided by the seats of the aircraft gives the load percentage.
SELECT TOP 15 f.FlightID, dep.City AS Origin, arr.City AS Destination,
       COUNT(t.TicketID) AS SeatsSold,
       (SELECT COUNT(*) FROM Seat s WHERE s.AircraftID = f.AircraftID) AS TotalSeats,
       CAST(COUNT(t.TicketID) * 100.0 /
            (SELECT COUNT(*) FROM Seat s WHERE s.AircraftID = f.AircraftID) AS DECIMAL(5,2)) AS LoadPercent
FROM Flight f
JOIN Route r     ON f.RouteID = r.RouteID
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
LEFT JOIN Ticket t ON t.FlightID = f.FlightID
                  AND t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY f.FlightID, f.AircraftID, dep.City, arr.City
ORDER BY LoadPercent DESC, f.FlightID;
GO

-- Q22. [REPORT] Cancellation report: for each cancellation reason, how many cancellations and how much refund?
-- Explanation: LEFT JOIN keeps cancellations that have no refund yet; ISNULL treats the missing refund as 0.
SELECT c.Reason, COUNT(c.CancellationID) AS Cancellations,
       SUM(ISNULL(rf.RefundAmount, 0)) AS TotalRefunded
FROM Cancellation c
LEFT JOIN Refund rf ON c.CancellationID = rf.CancellationID
GROUP BY c.Reason
ORDER BY Cancellations DESC;
GO

-- Q23. [REPORT] Who are the top 10 passengers by money spent?
-- Explanation: We add up each passenger's valid tickets; HAVING keeps passengers with at least 2 tickets.
SELECT TOP 10 p.PassengerID, p.FullName, COUNT(t.TicketID) AS TotalTickets,
       SUM(t.TicketPrice) AS TotalSpent
FROM Passenger p
JOIN Ticket t ON p.PassengerID = t.PassengerID
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY p.PassengerID, p.FullName
HAVING COUNT(t.TicketID) >= 2
ORDER BY TotalSpent DESC, p.PassengerID;
GO

-- Q24. Who are the 3 busiest crew members of each airline?
-- Explanation: A CTE (WITH) counts flights per crew member and ROW_NUMBER() numbers them inside each airline (ties are broken by name).
WITH CrewLoad AS (
    SELECT c.AirlineID, c.CrewID, c.FullName, c.Role, COUNT(*) AS FlightsWorked
    FROM CrewMember c
    JOIN FlightCrewAssignment a ON c.CrewID = a.CrewID
    GROUP BY c.AirlineID, c.CrewID, c.FullName, c.Role
),
Ranked AS (
    SELECT AirlineID, FullName, Role, FlightsWorked,
           ROW_NUMBER() OVER (PARTITION BY AirlineID ORDER BY FlightsWorked DESC, FullName) AS RankInAirline
    FROM CrewLoad
)
SELECT al.AirlineName, r.FullName, r.Role, r.FlightsWorked, r.RankInAirline
FROM Ranked r
JOIN Airline al ON r.AirlineID = al.AirlineID
WHERE r.RankInAirline <= 3
ORDER BY al.AirlineName, r.RankInAirline, r.FullName;
GO

-- =====================================================================
-- PART 6: DATABASE OBJECTS (views, indexes, function, procedures,
--         triggers and transactions)
-- For each object: code, then a test query. Take a screenshot of the test.
-- =====================================================================

-- ---------------------- 6.1 VIEWS ----------------------
-- Why: a view saves a long query under one name, and can hide private columns.

DROP VIEW IF EXISTS vw_RouteRevenue;
GO
-- View 1: route revenue (the long 5-table join of Q19, saved once)
CREATE VIEW vw_RouteRevenue AS
SELECT r.RouteID, dep.City AS Origin, arr.City AS Destination,
       COUNT(t.TicketID)  AS TicketsSold,
       SUM(t.TicketPrice) AS TotalRevenue
FROM Route r
JOIN Airport dep ON r.DepartureAirportID = dep.AirportID
JOIN Airport arr ON r.ArrivalAirportID = arr.AirportID
JOIN Flight f    ON r.RouteID = f.RouteID
JOIN Ticket t    ON f.FlightID = t.FlightID
WHERE t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY r.RouteID, dep.City, arr.City;
GO

DROP VIEW IF EXISTS vw_PassengerPublic;
GO
-- View 2: passenger list for staff who must not see passport, phone or full e-mail
CREATE VIEW vw_PassengerPublic AS
SELECT PassengerID,
       FullName,
       LEFT(Email, 2) + '*****' + SUBSTRING(Email, CHARINDEX('@', Email), 100) AS MaskedEmail,
       LEFT(PassportNumber, 3) + '******' AS MaskedPassport
FROM Passenger;
GO

DROP VIEW IF EXISTS vw_FlightLoad;
GO
-- View 3: how many seats are sold on every flight
CREATE VIEW vw_FlightLoad AS
SELECT f.FlightID, f.FlightStatus,
       COUNT(t.TicketID) AS SeatsSold,
       (SELECT COUNT(*) FROM Seat s WHERE s.AircraftID = f.AircraftID) AS TotalSeats
FROM Flight f
LEFT JOIN Ticket t ON t.FlightID = f.FlightID
                  AND t.TicketStatus NOT IN ('Cancelled', 'Refunded')
GROUP BY f.FlightID, f.FlightStatus, f.AircraftID;
GO

-- Test the views (vw_FlightScheduleDetails was created in Part 3)
SELECT TOP 10 * FROM vw_RouteRevenue ORDER BY TotalRevenue DESC;
SELECT TOP 10 * FROM vw_PassengerPublic;
SELECT TOP 10 * FROM vw_FlightLoad WHERE SeatsSold > 12 ORDER BY SeatsSold DESC, FlightID;
SELECT TOP 10 * FROM vw_FlightScheduleDetails ORDER BY FlightID;
GO

-- ---------------------- 6.2 INDEXES ----------------------
-- Why: an index works like the index of a book, so the database finds rows faster
-- instead of reading the whole table.
CREATE NONCLUSTERED INDEX IX_Passenger_FullName ON Passenger (FullName);
CREATE NONCLUSTERED INDEX IX_Flight_DepartureDateTime ON Flight (DepartureDateTime) INCLUDE (FlightStatus);
GO

-- Test 1: list the new indexes
SELECT OBJECT_NAME(i.object_id) AS TableName, i.name AS IndexName, i.type_desc AS IndexType
FROM sys.indexes i
WHERE i.name IN ('IX_Passenger_FullName', 'IX_Flight_DepartureDateTime');

-- Test 2: search that uses the index (press Ctrl+M first to see the execution plan:
-- it shows "Index Seek", not "Table Scan")
SET STATISTICS IO ON;
SELECT PassengerID, FullName, Email FROM Passenger WHERE FullName = 'Hamza Chaudhry';
SELECT FlightID, FlightStatus FROM Flight WHERE DepartureDateTime >= '2026-11-20' AND DepartureDateTime < '2026-11-21';
SET STATISTICS IO OFF;
GO

-- ---------------------- 6.3 FUNCTIONS ----------------------
-- Why: write the logic once and use it in any query.

DROP FUNCTION IF EXISTS dbo.fn_FlightDurationMinutes;
GO
CREATE FUNCTION dbo.fn_FlightDurationMinutes (@FlightID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Minutes INT;
    SELECT @Minutes = DATEDIFF(MINUTE, DepartureDateTime, ArrivalDateTime)
    FROM Flight
    WHERE FlightID = @FlightID;
    RETURN @Minutes;
END;
GO

DROP FUNCTION IF EXISTS dbo.fn_FlightRevenue;
GO
CREATE FUNCTION dbo.fn_FlightRevenue (@FlightID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);
    SELECT @Total = ISNULL(SUM(TicketPrice), 0)
    FROM Ticket
    WHERE FlightID = @FlightID
      AND TicketStatus NOT IN ('Cancelled', 'Refunded');
    RETURN @Total;
END;
GO

-- Test the functions
SELECT TOP 5 FlightID,
       dbo.fn_FlightDurationMinutes(FlightID) AS DurationMinutes,
       dbo.fn_FlightRevenue(FlightID)         AS Revenue
FROM Flight
ORDER BY FlightID;
GO

-- ---------------------- 6.4 TRIGGERS ----------------------
-- Why: a trigger runs by itself when data is inserted, updated or deleted.

-- Log table for trigger 1
DROP TABLE IF EXISTS FlightStatusLog;
GO
CREATE TABLE FlightStatusLog (
    LogID      INT IDENTITY(1,1) PRIMARY KEY,
    FlightID   INT NOT NULL,
    OldStatus  NVARCHAR(20) NOT NULL,
    NewStatus  NVARCHAR(20) NOT NULL,
    ChangedAt  DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

-- Trigger 1: every time a flight status changes, save the old and new status
DROP TRIGGER IF EXISTS trg_Flight_StatusLog;
GO
CREATE TRIGGER trg_Flight_StatusLog
ON Flight
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO FlightStatusLog (FlightID, OldStatus, NewStatus)
    SELECT d.FlightID, d.FlightStatus, i.FlightStatus
    FROM deleted d
    JOIN inserted i ON d.FlightID = i.FlightID
    WHERE d.FlightStatus <> i.FlightStatus;
END;
GO

-- Trigger 2: when a cancellation is added, the ticket becomes 'Cancelled' automatically
DROP TRIGGER IF EXISTS trg_Cancellation_CancelTicket;
GO
CREATE TRIGGER trg_Cancellation_CancelTicket
ON Cancellation
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Ticket
    SET TicketStatus = 'Cancelled'
    WHERE TicketID IN (SELECT TicketID FROM inserted)
      AND TicketStatus NOT IN ('Cancelled', 'Refunded');
END;
GO

-- Test trigger 1: delay one scheduled flight, then read the log
UPDATE Flight
SET FlightStatus = 'Delayed'
WHERE FlightID = (SELECT TOP 1 FlightID FROM Flight WHERE FlightStatus = 'Scheduled' ORDER BY FlightID);

SELECT * FROM FlightStatusLog;
GO

-- Test trigger 2: before, insert a cancellation, after
SELECT TicketID, TicketStatus FROM Ticket WHERE TicketID = 3;        -- BEFORE: Confirmed

INSERT INTO Cancellation (TicketID, Reason, CancellationStatus)
VALUES (3, 'Passenger request', 'Requested');

SELECT TicketID, TicketStatus FROM Ticket WHERE TicketID = 3;        -- AFTER: Cancelled (done by the trigger)
GO


-- ---------------------- 6.5 TRANSACTIONS (COMMIT, ROLLBACK, SAVEPOINT) ----------------------
-- Why: a transaction makes a group of changes "all or nothing".

-- Demo 1: COMMIT - give a 10% discount on ticket 1 and on its booking payment together
SELECT t.TicketPrice, p.Amount AS PaymentAmount
FROM Ticket t JOIN Payment p ON t.BookingID = p.BookingID
WHERE t.TicketID = 1;                                   -- BEFORE

BEGIN TRANSACTION;
    UPDATE Ticket  SET TicketPrice = TicketPrice * 0.90 WHERE TicketID = 1;
    UPDATE Payment SET Amount      = Amount * 0.90      WHERE BookingID = 1;
COMMIT TRANSACTION;                                     -- changes are saved

SELECT t.TicketPrice, p.Amount AS PaymentAmount
FROM Ticket t JOIN Payment p ON t.BookingID = p.BookingID
WHERE t.TicketID = 1;                                   -- AFTER
GO

-- Demo 2: ROLLBACK - a DELETE without WHERE by mistake, then undo it
SELECT COUNT(*) AS BaggageBefore FROM Baggage;

BEGIN TRANSACTION;
    DELETE FROM Baggage;                                -- mistake: deletes every row
    SELECT COUNT(*) AS BaggageInsideTransaction FROM Baggage;   -- 0
ROLLBACK TRANSACTION;                                   -- undo everything

SELECT COUNT(*) AS BaggageAfterRollback FROM Baggage;   -- same as before
GO

-- Demo 3: SAVEPOINT - undo only a part of the transaction
BEGIN TRANSACTION;
    UPDATE Baggage SET BaggageFee = BaggageFee + 5 WHERE TicketID = 1;    -- step 1 (we want this)
    SAVE TRANSACTION AfterFeeUpdate;                                      -- savepoint
    DELETE FROM Baggage WHERE TicketID = 1;                               -- step 2 (a mistake)
    ROLLBACK TRANSACTION AfterFeeUpdate;                                  -- undo only step 2
COMMIT TRANSACTION;                                                       -- step 1 is saved

SELECT BaggageID, TicketID, BaggageFee FROM Baggage WHERE TicketID = 1;   -- row exists, fee is +5
GO











