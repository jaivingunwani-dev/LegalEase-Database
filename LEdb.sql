-- ============================================================================
-- LEGALEASE DATABASE 
-- ============================================================================

-- ============================================================================
-- PART 1: DATABASE INITIALIZATION & DDL (PHASE 3)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS LegalEase_DB;
USE LegalEase_DB;

-- 1. User_Account
CREATE TABLE User_Account (
    User_ID           INT          NOT NULL AUTO_INCREMENT,
    First_Name        VARCHAR(80)  NOT NULL,
    Last_Name         VARCHAR(80)  NOT NULL,
    Email             VARCHAR(254) NOT NULL,
    Phone             VARCHAR(25)  NOT NULL,
    City              VARCHAR(100) NULL,
    State             VARCHAR(100) NULL,
    Postal_Code       VARCHAR(20)  NULL,
    Registration_Date DATE         NOT NULL,
    Account_Status    VARCHAR(10)  NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_user_account PRIMARY KEY (User_ID),
    CONSTRAINT uq_user_email   UNIQUE (Email),
    CONSTRAINT chk_user_status CHECK (Account_Status IN ('Active', 'Inactive'))
);

-- 2. Lawyer
CREATE TABLE Lawyer (
    Lawyer_ID           INT          NOT NULL AUTO_INCREMENT,
    First_Name          VARCHAR(80)  NOT NULL,
    Last_Name           VARCHAR(80)  NOT NULL,
    Email               VARCHAR(254) NOT NULL,
    Phone               VARCHAR(25)  NOT NULL,
    Experience_Years    INT          NOT NULL,
    Location            VARCHAR(200) NOT NULL,
    Profile_Description TEXT         NULL,
    Verification_Status VARCHAR(10)  NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_lawyer               PRIMARY KEY (Lawyer_ID),
    CONSTRAINT uq_lawyer_email         UNIQUE (Email),
    CONSTRAINT chk_lawyer_experience   CHECK (Experience_Years >= 0),
    CONSTRAINT chk_lawyer_verification CHECK (Verification_Status IN ('Pending', 'Verified', 'Rejected'))
);

-- 3. Specialization
CREATE TABLE Specialization (
    Specialization_ID   INT          NOT NULL AUTO_INCREMENT,
    Specialization_Name VARCHAR(120) NOT NULL,
    Description         TEXT         NULL,
    CONSTRAINT pk_specialization      PRIMARY KEY (Specialization_ID),
    CONSTRAINT uq_specialization_name UNIQUE (Specialization_Name)
);

-- 4. Lawyer_Specialization
CREATE TABLE Lawyer_Specialization (
    Lawyer_ID              INT     NOT NULL,
    Specialization_ID      INT     NOT NULL,
    Primary_Specialization BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_lawyer_specialization PRIMARY KEY (Lawyer_ID, Specialization_ID),
    CONSTRAINT fk_lawspec_lawyer FOREIGN KEY (Lawyer_ID)
        REFERENCES Lawyer (Lawyer_ID)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT fk_lawspec_specialization FOREIGN KEY (Specialization_ID)
        REFERENCES Specialization (Specialization_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT
);

-- 5. Guide_Category
CREATE TABLE Guide_Category (
    Category_ID   INT          NOT NULL AUTO_INCREMENT,
    Category_Name VARCHAR(120) NOT NULL,
    Description   TEXT         NULL,
    CONSTRAINT pk_guide_category PRIMARY KEY (Category_ID),
    CONSTRAINT uq_category_name  UNIQUE (Category_Name)
);

-- 6. Legal_Guide
CREATE TABLE Legal_Guide (
    Guide_ID     INT          NOT NULL AUTO_INCREMENT,
    Title        VARCHAR(200) NOT NULL,
    Content      LONGTEXT     NOT NULL,
    Category_ID  INT          NOT NULL,
    Created_Date DATE         NOT NULL,
    Status       VARCHAR(10)  NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_legal_guide    PRIMARY KEY (Guide_ID),
    CONSTRAINT fk_guide_category FOREIGN KEY (Category_ID)
        REFERENCES Guide_Category (Category_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_guide_status  CHECK (Status IN ('Active', 'Inactive'))
);

-- 7. Guide_Topic
CREATE TABLE Guide_Topic (
    Topic_ID    INT          NOT NULL AUTO_INCREMENT,
    Topic_Name  VARCHAR(150) NOT NULL,
    Description TEXT         NULL,
    CONSTRAINT pk_guide_topic PRIMARY KEY (Topic_ID),
    CONSTRAINT uq_topic_name  UNIQUE (Topic_Name)
);

-- 8. Guide_Topic_Mapping
CREATE TABLE Guide_Topic_Mapping (
    Guide_ID        INT         NOT NULL,
    Topic_ID        INT         NOT NULL,
    Relevance_Level VARCHAR(10) NOT NULL DEFAULT 'Secondary',
    CONSTRAINT pk_guide_topic_mapping PRIMARY KEY (Guide_ID, Topic_ID),
    CONSTRAINT fk_gtm_guide FOREIGN KEY (Guide_ID)
        REFERENCES Legal_Guide (Guide_ID)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT fk_gtm_topic FOREIGN KEY (Topic_ID)
        REFERENCES Guide_Topic (Topic_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_gtm_relevance CHECK (Relevance_Level IN ('Primary', 'Secondary'))
);

-- 9. Search_Record
CREATE TABLE Search_Record (
    Search_ID         INT          NOT NULL AUTO_INCREMENT,
    User_ID           INT          NOT NULL,
    Specialization_ID INT          NULL,
    Location          VARCHAR(200) NULL,
    Search_DateTime   DATETIME     NOT NULL,
    CONSTRAINT pk_search_record PRIMARY KEY (Search_ID),
    CONSTRAINT fk_search_user FOREIGN KEY (User_ID)
        REFERENCES User_Account (User_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_search_specialization FOREIGN KEY (Specialization_ID)
        REFERENCES Specialization (Specialization_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_search_criteria CHECK (Specialization_ID IS NOT NULL OR Location IS NOT NULL)
);

-- 10. Search_Result
CREATE TABLE Search_Result (
    Search_Result_ID INT      NOT NULL AUTO_INCREMENT,
    Search_ID        INT      NOT NULL,
    Lawyer_ID        INT      NOT NULL,
    Result_Position  INT      NOT NULL,
    Result_DateTime  DATETIME NOT NULL,
    CONSTRAINT pk_search_result      PRIMARY KEY (Search_Result_ID),
    CONSTRAINT uq_search_result_pair UNIQUE (Search_ID, Lawyer_ID),
    CONSTRAINT fk_result_search FOREIGN KEY (Search_ID)
        REFERENCES Search_Record (Search_ID)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT fk_result_lawyer FOREIGN KEY (Lawyer_ID)
        REFERENCES Lawyer (Lawyer_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_result_position   CHECK (Result_Position > 0)
);


-- ============================================================================
-- PART 2: SAMPLE DATA INSERTION (PHASE 3)
-- ============================================================================

INSERT INTO User_Account (First_Name, Last_Name, Email, Phone, City, State, Postal_Code, Registration_Date, Account_Status) VALUES
('Aarav', 'Sharma', 'aarav.sharma@example.com', '+91-9876543210', 'Chandigarh', 'Chandigarh', '160017', '2026-01-15', 'Active'),
('Priya', 'Verma', 'priya.verma@example.com', '+91-9812345678', 'Patiala', 'Punjab', '147001', '2026-02-10', 'Active'),
('Rohan', 'Kapoor', 'rohan.kapoor@example.com', '+91-9988776655', 'New Delhi', 'Delhi', '110001', '2026-03-05', 'Inactive');

INSERT INTO Lawyer (First_Name, Last_Name, Email, Phone, Experience_Years, Location, Profile_Description, Verification_Status) VALUES
('Vikram', 'Mehta', 'v.mehta@lawfirm.in', '+91-9811122233', 12, 'Chandigarh', 'Senior advocate specializing in criminal defense and civil litigation.', 'Verified'),
('Ananya', 'Nair', 'ananya.nair@legalcare.in', '+91-9822233344', 8, 'New Delhi', 'Corporate and intellectual property legal consultant.', 'Verified'),
('Kabir', 'Gill', 'kabir.gill@punjablaw.in', '+91-9833344455', 5, 'Patiala', 'Family law and property dispute practitioner.', 'Pending');

INSERT INTO Specialization (Specialization_Name, Description) VALUES
('Criminal Law', 'Defense and prosecution of criminal offenses.'),
('Corporate Law', 'Business formation, compliance, mergers, and contracts.'),
('Family Law', 'Divorce, child custody, adoption, and domestic matters.'),
('Property Law', 'Real estate transactions, title disputes, and tenancy.');

INSERT INTO Lawyer_Specialization (Lawyer_ID, Specialization_ID, Primary_Specialization) VALUES
(1, 1, TRUE),
(1, 4, FALSE),
(2, 2, TRUE),
(3, 3, TRUE),
(3, 4, FALSE);

INSERT INTO Guide_Category (Category_Name, Description) VALUES
('Property & Real Estate', 'Legal procedures for buying, selling, and renting property.'),
('Family & Personal Law', 'Guides on marriage, inheritance, and family disputes.'),
('Business & Startups', 'Company registration, contracts, and compliance basics.');

INSERT INTO Legal_Guide (Title, Content, Category_ID, Created_Date, Status) VALUES
('Tenant Rights and Rental Agreements in India', 'Detailed guide covering lease registration, security deposits, and eviction notices...', 1, '2026-02-01', 'Active'),
('Steps to Register a Private Limited Company', 'Comprehensive checklist for incorporation, DSC, DIN, and MOA/AOA filing...', 3, '2026-02-20', 'Active'),
('Understanding Mutual Consent Divorce', 'Overview of legal cooling-off periods and documentation required...', 2, '2026-03-12', 'Inactive');

INSERT INTO Guide_Topic (Topic_Name, Description) VALUES
('Rental Agreements', 'Drafting and legal validity of residential/commercial leases.'),
('Eviction Laws', 'Legal grounds and notice requirements for tenant eviction.'),
('Company Incorporation', 'Legal steps to form a corporate entity.'),
('Divorce Procedure', 'Court filing and mediation steps for marriage dissolution.');

INSERT INTO Guide_Topic_Mapping (Guide_ID, Topic_ID, Relevance_Level) VALUES
(1, 1, 'Primary'),
(1, 2, 'Secondary'),
(2, 3, 'Primary'),
(3, 4, 'Primary');

INSERT INTO Search_Record (User_ID, Specialization_ID, Location, Search_DateTime) VALUES
(1, 1, 'Chandigarh', '2026-04-01 10:15:00'),
(2, 4, 'Patiala', '2026-04-02 14:30:00'),
(1, NULL, 'New Delhi', '2026-04-05 18:45:00');

-- Note: Search_Result row (2, 3, 1, ...) is inserted BEFORE Trigger 1 is created 
-- because Lawyer 3 ('Kabir Gill') has Verification_Status = 'Pending'.
INSERT INTO Search_Result (Search_ID, Lawyer_ID, Result_Position, Result_DateTime) VALUES
(1, 1, 1, '2026-04-01 10:15:02'),
(2, 3, 1, '2026-04-02 14:30:01'),
(2, 1, 2, '2026-04-02 14:30:01'),
(3, 2, 1, '2026-04-05 18:45:03');


-- ============================================================================
-- PART 3: STORED FUNCTIONS (PHASE 4)
-- ============================================================================

DELIMITER $$

-- Function 1: fn_search_result_count
DROP FUNCTION IF EXISTS fn_search_result_count$$

CREATE FUNCTION fn_search_result_count(p_search_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;

    SELECT COUNT(*)
      INTO v_total
      FROM Search_Result
     WHERE Search_ID = p_search_id;

    RETURN v_total;
END$$

-- Function 2: fn_lawyer_experience_level
DROP FUNCTION IF EXISTS fn_lawyer_experience_level$$

CREATE FUNCTION fn_lawyer_experience_level(p_years INT)
RETURNS VARCHAR(20)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_level VARCHAR(20);

    IF p_years < 0 THEN
        SET v_level = 'Invalid';
    ELSEIF p_years <= 2 THEN
        SET v_level = 'Beginner';
    ELSEIF p_years <= 7 THEN
        SET v_level = 'Experienced';
    ELSE
        SET v_level = 'Senior';
    END IF;

    RETURN v_level;
END$$

DELIMITER ;


-- ============================================================================
-- PART 4: TRIGGERS 
-- ============================================================================

DELIMITER $$

-- Trigger 1: trg_validate_search_result_insert
DROP TRIGGER IF EXISTS trg_validate_search_result_insert$$

CREATE TRIGGER trg_validate_search_result_insert
BEFORE INSERT ON Search_Result
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10);
    DECLARE v_specialization_id INT;

    SELECT Verification_Status
      INTO v_status
      FROM Lawyer
     WHERE Lawyer_ID = NEW.Lawyer_ID;

    IF v_status <> 'Verified' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only verified lawyers can appear in search results';
    END IF;

    SELECT Specialization_ID
      INTO v_specialization_id
      FROM Search_Record
     WHERE Search_ID = NEW.Search_ID;

    IF v_specialization_id IS NOT NULL
       AND NOT EXISTS (
           SELECT 1
             FROM Lawyer_Specialization
            WHERE Lawyer_ID = NEW.Lawyer_ID
              AND Specialization_ID = v_specialization_id
       ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lawyer is not linked to the searched specialization';
    END IF;
END$$

-- Trigger 2: trg_validate_lawyer_verification_update
DROP TRIGGER IF EXISTS trg_validate_lawyer_verification_update$$

CREATE TRIGGER trg_validate_lawyer_verification_update
BEFORE UPDATE ON Lawyer
FOR EACH ROW
BEGIN
    IF NEW.Verification_Status = 'Verified'
       AND OLD.Verification_Status <> 'Verified'
       AND NOT EXISTS (
           SELECT 1
             FROM Lawyer_Specialization
            WHERE Lawyer_ID = NEW.Lawyer_ID
       ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A lawyer must have at least one specialization before verification';
    END IF;
END$$

DELIMITER ;


-- ============================================================================
-- PART 5: CURSORS & STORED PROCEDURES (PHASE 4)
-- ============================================================================

DELIMITER $$

-- Procedure 1: sp_user_search_activity
DROP PROCEDURE IF EXISTS sp_user_search_activity$$

CREATE PROCEDURE sp_user_search_activity()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_user_id INT;
    DECLARE v_user_name VARCHAR(170);
    DECLARE v_search_count INT;

    DECLARE user_cursor CURSOR FOR
        SELECT u.User_ID,
               CONCAT(u.First_Name, ' ', u.Last_Name),
               COUNT(sr.Search_ID)
          FROM User_Account u
          LEFT JOIN Search_Record sr
            ON u.User_ID = sr.User_ID
         WHERE u.Account_Status = 'Active'
         GROUP BY u.User_ID, u.First_Name, u.Last_Name
         ORDER BY u.User_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_user_search_activity;

    CREATE TEMPORARY TABLE tmp_user_search_activity (
        User_ID INT,
        User_Name VARCHAR(170),
        Total_Searches INT
    );

    OPEN user_cursor;

    user_loop: LOOP
        FETCH user_cursor
         INTO v_user_id, v_user_name, v_search_count;

        IF v_done = 1 THEN
            LEAVE user_loop;
        END IF;

        INSERT INTO tmp_user_search_activity
        VALUES (v_user_id, v_user_name, v_search_count);
    END LOOP;

    CLOSE user_cursor;

    SELECT *
      FROM tmp_user_search_activity
     ORDER BY User_ID;

    DROP TEMPORARY TABLE tmp_user_search_activity;
END$$

-- Procedure 2: sp_verified_lawyer_specialization_report
DROP PROCEDURE IF EXISTS sp_verified_lawyer_specialization_report$$

CREATE PROCEDURE sp_verified_lawyer_specialization_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_lawyer_id INT;
    DECLARE v_lawyer_name VARCHAR(170);
    DECLARE v_specialization_count INT;

    DECLARE lawyer_cursor CURSOR FOR
        SELECT l.Lawyer_ID,
               CONCAT(l.First_Name, ' ', l.Last_Name),
               COUNT(ls.Specialization_ID)
          FROM Lawyer l
          LEFT JOIN Lawyer_Specialization ls
            ON l.Lawyer_ID = ls.Lawyer_ID
         WHERE l.Verification_Status = 'Verified'
         GROUP BY l.Lawyer_ID, l.First_Name, l.Last_Name
         ORDER BY l.Lawyer_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_lawyer_specialization_report;

    CREATE TEMPORARY TABLE tmp_lawyer_specialization_report (
        Lawyer_ID INT,
        Lawyer_Name VARCHAR(170),
        Total_Specializations INT
    );

    OPEN lawyer_cursor;

    lawyer_loop: LOOP
        FETCH lawyer_cursor
         INTO v_lawyer_id, v_lawyer_name, v_specialization_count;

        IF v_done = 1 THEN
            LEAVE lawyer_loop;
        END IF;

        INSERT INTO tmp_lawyer_specialization_report
        VALUES (v_lawyer_id, v_lawyer_name, v_specialization_count);
    END LOOP;

    CLOSE lawyer_cursor;

    SELECT *
      FROM tmp_lawyer_specialization_report
     ORDER BY Lawyer_ID;

    DROP TEMPORARY TABLE tmp_lawyer_specialization_report;
END$$

-- Procedure 3: sp_record_user_search (TRANSACTION MANAGEMENT)
-- Creates a search record and its first search result as one atomic operation.
-- If either INSERT fails, the EXIT HANDLER rolls back the whole transaction.
DROP PROCEDURE IF EXISTS sp_record_user_search$$

CREATE PROCEDURE sp_record_user_search(
    IN p_user_id INT,
    IN p_specialization_id INT,
    IN p_location VARCHAR(200),
    IN p_lawyer_id INT,
    IN p_result_position INT
)
BEGIN
    DECLARE v_search_id INT;

    -- If any SQL error occurs, undo all changes made in this transaction.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Step 1: Create the user's search record.
    INSERT INTO Search_Record
        (User_ID, Specialization_ID, Location, Search_DateTime)
    VALUES
        (p_user_id, p_specialization_id, p_location, NOW());

    -- Capture the Search_ID generated by the previous INSERT.
    SET v_search_id = LAST_INSERT_ID();

    -- Step 2: Store one lawyer returned for that search.
    -- Existing trigger rules still apply (lawyer must be verified and
    -- must match the requested specialization, when one is provided).
    INSERT INTO Search_Result
        (Search_ID, Lawyer_ID, Result_Position, Result_DateTime)
    VALUES
        (v_search_id, p_lawyer_id, p_result_position, NOW());

    -- Both INSERT statements succeeded, so permanently save both changes.
    COMMIT;

    SELECT v_search_id AS Created_Search_ID;
END$$

DELIMITER ;


-- ============================================================================
-- PART 6: VERIFICATION & TESTING QUERIES (PHASE 4)
-- ============================================================================

-- Verify database objects exist
SHOW FUNCTION STATUS WHERE Db = 'LegalEase_DB';
SHOW TRIGGERS;
SHOW PROCEDURE STATUS WHERE Db = 'LegalEase_DB';

-- Execute stored functions and procedures
SELECT fn_search_result_count(1) AS Total_Search_Results;
SELECT fn_lawyer_experience_level(8) AS Experience_Level;
CALL sp_user_search_activity();
CALL sp_verified_lawyer_specialization_report();

-- Optional transaction test (valid sample values):
-- User 1 is active; Lawyer 1 is verified and has Specialization 1.
-- Uncomment to create one Search_Record and one Search_Result together.
-- CALL sp_record_user_search(1, 1, 'Chandigarh', 1, 1);


INSERT INTO Search_Result (Search_ID, Lawyer_ID, Result_Position, Result_DateTime)
VALUES (1, 3, 99, NOW());

/*

-- OPTIONAL NEGATIVE TRIGGER TESTS 


-- Test Trigger 1 (Unverified Lawyer_ID = 3 in Search_ID = 1 -> Expect SQLSTATE 45000):
-- INSERT INTO Search_Result (Search_ID, Lawyer_ID, Result_Position, Result_DateTime)
-- VALUES (1, 3, 99, NOW());

-- Test Trigger 2 (Lawyer without specialization -> Expect SQLSTATE 45000):
-- UPDATE Lawyer SET Verification_Status = 'Verified' WHERE Lawyer_ID = <id_without_spec>;
*/

