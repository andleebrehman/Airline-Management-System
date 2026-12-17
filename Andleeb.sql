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


















