-- =====================================================================
--  CMPE343 Term Project - Disaster Management System (Türkiye)
--  File 1 of 4: DDL - CREATE TABLE statements with all constraints
--  DBMS: PostgreSQL (tested on PostgreSQL 16; runs on Supabase)
--  Real data: disasters from EM-DAT (CRED / UCLouvain, www.emdat.be),
--             province populations from TÜİK (2023 address-based registry)
-- =====================================================================

-- Drop in reverse dependency order so the script can be re-run safely
DROP TABLE IF EXISTS donation            CASCADE;
DROP TABLE IF EXISTS supply_distribution CASCADE;
DROP TABLE IF EXISTS supply              CASCADE;
DROP TABLE IF EXISTS team_assignment     CASCADE;
DROP TABLE IF EXISTS rescue_team         CASCADE;
DROP TABLE IF EXISTS victim              CASCADE;
DROP TABLE IF EXISTS shelter             CASCADE;
DROP TABLE IF EXISTS disaster            CASCADE;
DROP TABLE IF EXISTS disaster_type       CASCADE;
DROP TABLE IF EXISTS region              CASCADE;

-- ---------------------------------------------------------------------
-- 1. REGION: the 81 provinces of Türkiye
-- ---------------------------------------------------------------------
CREATE TABLE region (
    region_id          SERIAL        PRIMARY KEY,
    region_name        VARCHAR(40)   NOT NULL UNIQUE,
    geographic_region  VARCHAR(25)   NOT NULL
                       CHECK (geographic_region IN ('Marmara','Aegean','Mediterranean','Central Anatolia',
                                                    'Black Sea','Eastern Anatolia','Southeastern Anatolia')),
    population         INT           NOT NULL CHECK (population > 0),
    risk_level         VARCHAR(10)   NOT NULL DEFAULT 'Low'
                       CHECK (risk_level IN ('Low','Medium','High'))
);

-- ---------------------------------------------------------------------
-- 2. DISASTER_TYPE: lookup table of disaster categories
-- ---------------------------------------------------------------------
CREATE TABLE disaster_type (
    type_id      SERIAL        PRIMARY KEY,
    type_name    VARCHAR(40)   NOT NULL UNIQUE,
    category     VARCHAR(10)   NOT NULL CHECK (category IN ('Natural','Man-made')),
    description  VARCHAR(200)
);

-- ---------------------------------------------------------------------
-- 3. DISASTER: real events in Türkiye 2000-2025 (EM-DAT official figures)
--    severity: 1 = <10 deaths, 2 = 10-49, 3 = 50-199, 4 = 200-999, 5 = 1000+
-- ---------------------------------------------------------------------
CREATE TABLE disaster (
    disaster_id           SERIAL        PRIMARY KEY,
    emdat_disno           VARCHAR(15)   NOT NULL UNIQUE,         -- EM-DAT event id (traceability)
    disaster_name         VARCHAR(100)  NOT NULL UNIQUE,
    type_id               INT           NOT NULL
                          REFERENCES disaster_type(type_id) ON DELETE RESTRICT,
    region_id             INT           NOT NULL
                          REFERENCES region(region_id) ON DELETE RESTRICT,
    start_date            DATE          NOT NULL,
    end_date              DATE,
    severity              SMALLINT      NOT NULL DEFAULT 1 CHECK (severity BETWEEN 1 AND 5),
    status                VARCHAR(10)   NOT NULL DEFAULT 'Active'
                          CHECK (status IN ('Active','Recovery','Closed')),
    deaths                INT           CHECK (deaths   >= 0),     -- NULL = not reported
    injured               INT           CHECK (injured  >= 0),
    affected              BIGINT        CHECK (affected >= 0),
    estimated_damage_usd  NUMERIC(15,0) CHECK (estimated_damage_usd >= 0),
    CONSTRAINT chk_disaster_dates CHECK (end_date IS NULL OR end_date >= start_date)
);

-- ---------------------------------------------------------------------
-- 4. SHELTER: shelters opened for a disaster, in a province
-- ---------------------------------------------------------------------
CREATE TABLE shelter (
    shelter_id      SERIAL        PRIMARY KEY,
    shelter_name    VARCHAR(100)  NOT NULL UNIQUE,
    region_id       INT           NOT NULL
                    REFERENCES region(region_id) ON DELETE RESTRICT,
    disaster_id     INT           NOT NULL
                    REFERENCES disaster(disaster_id) ON DELETE RESTRICT,
    address         VARCHAR(150),
    shelter_type    VARCHAR(20)   NOT NULL
                    CHECK (shelter_type IN ('Tent City','Container City','School','Sports Hall',
                                            'Mosque Courtyard','Community Hall','Dormitory','Hotel')),
    capacity        INT           NOT NULL CHECK (capacity > 0),
    peak_occupancy  INT           NOT NULL DEFAULT 0,
    opened_date     DATE          NOT NULL DEFAULT CURRENT_DATE,
    closed_date     DATE,
    status          VARCHAR(10)   NOT NULL DEFAULT 'Open' CHECK (status IN ('Open','Closed')),
    CONSTRAINT chk_occupancy      CHECK (peak_occupancy BETWEEN 0 AND capacity),
    CONSTRAINT chk_shelter_dates  CHECK (closed_date IS NULL OR closed_date >= opened_date),
    CONSTRAINT chk_shelter_status CHECK ((status = 'Open') = (closed_date IS NULL))
);

-- ---------------------------------------------------------------------
-- 5. VICTIM: individuals registered by the system (a sample - official
--    totals are in DISASTER.deaths / injured / affected)
-- ---------------------------------------------------------------------
CREATE TABLE victim (
    victim_id         SERIAL       PRIMARY KEY,
    first_name        VARCHAR(50)  NOT NULL,
    last_name         VARCHAR(50)  NOT NULL,
    gender            CHAR(1)      NOT NULL CHECK (gender IN ('M','F')),
    birth_date        DATE,
    phone             VARCHAR(20)  UNIQUE,
    disaster_id       INT          NOT NULL
                      REFERENCES disaster(disaster_id) ON DELETE CASCADE,
    shelter_id        INT
                      REFERENCES shelter(shelter_id) ON DELETE SET NULL,     -- NULL = not in a shelter
    condition_status  VARCHAR(10)  NOT NULL DEFAULT 'Safe'
                      CHECK (condition_status IN ('Safe','Injured','Critical','Missing')),
    registered_at     DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT chk_birth_before_registration CHECK (birth_date IS NULL OR birth_date <= registered_at),
    CONSTRAINT chk_missing_not_sheltered     CHECK (NOT (condition_status = 'Missing' AND shelter_id IS NOT NULL))
);

-- ---------------------------------------------------------------------
-- 6. RESCUE_TEAM: response teams (fictional names) and their home province
-- ---------------------------------------------------------------------
CREATE TABLE rescue_team (
    team_id         SERIAL        PRIMARY KEY,
    team_name       VARCHAR(100)  NOT NULL UNIQUE,
    specialization  VARCHAR(25)   NOT NULL
                    CHECK (specialization IN ('Search and Rescue','Water Rescue','Medical','Firefighting',
                                              'Mine Rescue','Logistics','Psychosocial Support')),
    base_region_id  INT           NOT NULL
                    REFERENCES region(region_id) ON DELETE RESTRICT,
    member_count    INT           NOT NULL CHECK (member_count > 0),
    is_available    BOOLEAN       NOT NULL DEFAULT TRUE
);

-- ---------------------------------------------------------------------
-- 7. TEAM_ASSIGNMENT: many-to-many link between RESCUE_TEAM and DISASTER
-- ---------------------------------------------------------------------
CREATE TABLE team_assignment (
    assignment_id     SERIAL        PRIMARY KEY,
    team_id           INT           NOT NULL
                      REFERENCES rescue_team(team_id) ON DELETE CASCADE,
    disaster_id       INT           NOT NULL
                      REFERENCES disaster(disaster_id) ON DELETE CASCADE,
    assigned_date     DATE          NOT NULL DEFAULT CURRENT_DATE,
    released_date     DATE,                                      -- NULL = still deployed
    role_description  VARCHAR(200),
    CONSTRAINT uq_team_per_disaster  UNIQUE (team_id, disaster_id),
    CONSTRAINT chk_assignment_dates  CHECK (released_date IS NULL OR released_date >= assigned_date)
);

-- ---------------------------------------------------------------------
-- 8. SUPPLY: catalogue of relief items and stock in the central warehouse
-- ---------------------------------------------------------------------
CREATE TABLE supply (
    supply_id       SERIAL         PRIMARY KEY,
    supply_name     VARCHAR(50)    NOT NULL UNIQUE,
    category        VARCHAR(15)    NOT NULL
                    CHECK (category IN ('Water','Food','Shelter','Medical','Hygiene','Fuel','Equipment')),
    unit            VARCHAR(15)    NOT NULL,
    unit_cost       NUMERIC(10,2)  NOT NULL CHECK (unit_cost > 0),
    stock_quantity  INT            NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

-- ---------------------------------------------------------------------
-- 9. SUPPLY_DISTRIBUTION: which supply went to which shelter, how much, when
--    (the disaster is known through the shelter: no redundant disaster_id)
-- ---------------------------------------------------------------------
CREATE TABLE supply_distribution (
    distribution_id    SERIAL  PRIMARY KEY,
    supply_id          INT     NOT NULL
                       REFERENCES supply(supply_id) ON DELETE RESTRICT,
    shelter_id         INT     NOT NULL
                       REFERENCES shelter(shelter_id) ON DELETE CASCADE,
    quantity           INT     NOT NULL CHECK (quantity > 0),
    distribution_date  DATE    NOT NULL DEFAULT CURRENT_DATE
);

-- ---------------------------------------------------------------------
-- 10. DONATION: money given for a disaster
-- ---------------------------------------------------------------------
CREATE TABLE donation (
    donation_id     SERIAL         PRIMARY KEY,
    donor_name      VARCHAR(100)   NOT NULL,
    donor_type      VARCHAR(15)    NOT NULL
                    CHECK (donor_type IN ('Individual','Company','NGO','Government')),
    amount          NUMERIC(14,2)  NOT NULL CHECK (amount > 0),
    donation_date   DATE           NOT NULL DEFAULT CURRENT_DATE,
    disaster_id     INT            NOT NULL
                    REFERENCES disaster(disaster_id) ON DELETE RESTRICT,
    payment_method  VARCHAR(15)    NOT NULL DEFAULT 'Bank Transfer'
                    CHECK (payment_method IN ('Bank Transfer','Credit Card','Online Wallet','Cash'))
);
