
# Disaster Management System

CMPE343 Database Systems term project, Fall 2026–2027, Cyprus International University.

A PostgreSQL database for a disaster-response agency in Türkiye: disasters, shelters, victims, rescue teams, supplies and donations. 10 tables, 2,230 rows, hosted on Supabase.

## Team

| Student no. | Name | Contribution |
| --- | --- | --- |
| 22603782 | Mohamed Doumbia | Database design, data insertion, report |
| 22410251 | Wadie Hawwash | Database design, data insertion, GitHub, presentation |
| 22406324 | Ismail Benkmil | INSERT, UPDATE, DELETE and integrity tests |
| 22603123 | Joshua Oluwaseun Opaleke | 15 SQL queries |
| 22405740 | Yahya Bouali | Entity-relationship diagram |

## Repository structure

| Folder | Contents |
| --- | --- |
| `1_Database_Design_and_Data_Insertion` | `SQL/01_create_tables.sql`, `SQL/02_insert_data.sql`, the tables in Excel, the data documentation and 11 table screenshots |
| `2_DML_Insert_Update_Delete` | `03_dml.sql`, the DML report and 8 before/after screenshots |
| `3_Queries` | `04_queries.sql` and 21 result screenshots |
| `4_ERD` | The entity-relationship diagram |
| `5_Final_Report & Presentation` | The full report (PDF and Word) and the presentation (PowerPoint) |

## How to run

Run the SQL files in this order in PostgreSQL (or the Supabase SQL Editor):

1. `01_create_tables.sql`: creates the 10 tables with all keys and constraints
2. `02_insert_data.sql`: loads all 2,230 rows
3. `03_dml.sql`: INSERT, UPDATE, DELETE and constraint tests
4. `04_queries.sql`: the 15 queries

## Data sources

- **EM-DAT**, the International Disaster Database, CRED / UCLouvain, www.emdat.be (export of 14 December 2026): the 105 disasters in Türkiye, 2000–2025.
- **TÜİK**, Turkish Statistical Institute: 2023 population of the 81 provinces.

Shelters, victims, rescue teams, supplies and donations are realistic sample data generated for the project. All names of people, teams and organisations are fictional. The raw EM-DAT export is not included; only the derived tables are.
