-- Project:  Rover Pet Sitting Platform
-- Purpose:  Define and initialize the relational schema for
--           managing users, pets, services, and bookings.
-- Notes:    All tables use UNSIGNED INTEGER primary keys with
--           AUTO_INCREMENT where the entity owns its identity.
--           Owner and Sitter share User's PK via a supertype/
--           subtype (ISA) pattern — no surrogate key duplication.

CREATE DATABASE IF NOT EXISTS rover_project;
USE rover_project;


-- Drop in reverse dependency order to avoid FK constraint violations.
-- Booking → Service/Pet → Sitter/Owner → User
DROP TABLE IF EXISTS Booking, Service, Pet, Sitter, Owner, User;


-- Table: User
-- Supertype entity for all platform participants.
-- Both Owner and Sitter rows must first exist here, enforcing
-- a single source of truth for shared identity attributes.
-- UNIQUE on email_address enforces one account per identity.
-- password_hash stores a bcrypt/argon2 digest — never plaintext.
-- is_active supports soft deletes without losing referential history.

CREATE TABLE User (
    user_ID         INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
    first_name      VARCHAR(50)  NOT NULL,
    last_name       VARCHAR(50)  NOT NULL,
    email_address   VARCHAR(255) NOT NULL UNIQUE,   -- Enforces one account per email
    password_hash   VARCHAR(255) NOT NULL,           -- Store digest only, never raw password
    home_address    VARCHAR(255) NOT NULL,
    phone_number    VARCHAR(15)  NOT NULL,
    is_active       BOOLEAN DEFAULT TRUE,            -- Soft delete flag; preserves booking history
    PRIMARY KEY (user_ID)
);


-- Table: Owner
-- Subtype of User (ISA relationship).
-- owner_ID is NOT AUTO_INCREMENT — it is a shared PK/FK that
-- directly references User(user_ID), enforcing a strict 1:1
-- relationship. A User must be inserted first, then promoted
-- to an Owner by inserting the same ID here.
-- payment_token should reference a vault token (e.g. Stripe)

CREATE TABLE Owner (
    owner_ID            INTEGER UNSIGNED NOT NULL,
    emergency_contact   VARCHAR(20)  NOT NULL,
    payment_type        VARCHAR(20)  NOT NULL,      -- e.g. 'credit', 'paypal', 'venmo'
    payment_token       VARCHAR(255) NOT NULL,      -- Tokenized reference, not raw card data
    PRIMARY KEY (owner_ID),
    -- CASCADE ensures Owner record is cleaned up if the parent User is deleted/updated
    FOREIGN KEY (owner_ID) REFERENCES User(user_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- Table: Sitter
-- Subtype of User (ISA relationship), symmetric to Owner.
-- A single User can be both an Owner and a Sitter simultaneously
-- since both subtypes reference the same User PK independently.
-- background_check_status tracks workflow state (e.g. 'pending', 'approved', 'rejected')

CREATE TABLE Sitter (
    sitter_ID               INTEGER UNSIGNED NOT NULL,
    years_experience        TINYINT UNSIGNED,           -- Nullable: new sitters may have none
    bio                     TEXT         NOT NULL,
    background_check_status VARCHAR(20)  NOT NULL,
    PRIMARY KEY (sitter_ID),
    FOREIGN KEY (sitter_ID) REFERENCES User(user_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- Table: Pet
-- Owned by an Owner; cannot exist without a valid owner_ID.
-- pet_weight uses DECIMAL(5,2) for precision up to 999.99 lbs —
-- allows sitters to know whether it is a size they have experience with
-- AUTO_INCREMENT here because Pet has its own identity
-- independent of User (unlike Owner/Sitter subtypes).

CREATE TABLE Pet (
    pet_ID      INTEGER UNSIGNED    NOT NULL AUTO_INCREMENT,
    pet_type    VARCHAR(15)         NOT NULL,   -- e.g. 'Dog', 'Cat', 'Bird'
    pet_name    VARCHAR(20)         NOT NULL,
    pet_age     INTEGER UNSIGNED    NOT NULL,   -- Age in years; UNSIGNED prevents negative values
    pet_weight  DECIMAL(5, 2),                  -- Nullable: weight may be unknown at registration
    owner_ID    INTEGER UNSIGNED    NOT NULL,
    PRIMARY KEY (pet_ID),
    -- Cascading delete: if Owner is removed, all their pets are removed too
    FOREIGN KEY (owner_ID) REFERENCES Owner(owner_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- Table: Service
-- Represents a specific service created by a Sitter.
-- Each Sitter can offer multiple services (1:N relationship).
-- rate uses DECIMAL(10,2) for precise monetary storage —
-- service_type might be: 'dog walking', 'boarding', 'drop-in', etc.

CREATE TABLE Service (
    service_ID      INTEGER UNSIGNED    NOT NULL AUTO_INCREMENT,
    sitter_ID       INTEGER UNSIGNED    NOT NULL,
    service_type    VARCHAR(20)         NOT NULL,
    rate            DECIMAL(10, 2)      NOT NULL,   -- Always use DECIMAL for currency
    PRIMARY KEY (service_ID),
    -- Removing a Sitter cascades to remove their listed services
    FOREIGN KEY (sitter_ID) REFERENCES Sitter(sitter_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


-- Table: Booking
-- Intersection/associative entity linking Pet ↔ Service.
-- Resolves the M:N relationship between pets and services.
-- total_price is stored (denormalized intentionally) to preserve
-- the agreed-upon price at booking time, separate from any
-- future rate changes on the Service record.
-- status tracks lifecycle: e.g. 'pending', 'confirmed', 'completed', 'cancelled'

CREATE TABLE Booking (
    booking_ID      INTEGER UNSIGNED    NOT NULL AUTO_INCREMENT,
    pet_ID          INTEGER UNSIGNED    NOT NULL,
    service_ID      INTEGER UNSIGNED    NOT NULL,
    booking_date    DATE                NOT NULL,
    total_price     DECIMAL(10, 2)      NOT NULL,   -- Snapshot of price at booking time
    status          VARCHAR(20)         NOT NULL,
    PRIMARY KEY (booking_ID),
    -- Pet deletion cascades to remove all associated bookings
    FOREIGN KEY (pet_ID) REFERENCES Pet(pet_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    -- Service deletion cascades to remove all associated bookings
    FOREIGN KEY (service_ID) REFERENCES Service(service_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);



-- Integrity Tests
-- These are commented out but serve as regression checks.
-- Run them manually to verify constraint enforcement.


-- Test 1: UNIQUE Constraint Violation on email_address
-- Expected behavior: INSERT fails with "Duplicate entry" error.
-- This validates that the UNIQUE index on email_address correctly
-- prevents two accounts from sharing the same email identity.

-- INSERT INTO User (first_name, last_name, email_address, password_hash, home_address, phone_number)
-- VALUES ('Yarelly', 'Bustos', 'yarelly@fiu.edu', 'hash123', '123 FIU Way', '305-555-0199');


-- Test 2: Foreign Key Constraint Violation on owner_ID
-- Expected behavior: INSERT fails with "Cannot add or update a child row" error.
-- Verifies referential integrity — a Pet cannot be registered
-- to an owner_ID that does not exist in the Owner table.

-- INSERT INTO Pet (pet_type, pet_name, pet_age, pet_weight, owner_ID)
-- VALUES ('Dog', 'Ghost', 3, 45.0, 999);
