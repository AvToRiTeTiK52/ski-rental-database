# SkiRentalDB — Ski Equipment Rental Database

Relational database designed and implemented in **Microsoft SQL Server (T-SQL)** for managing ski equipment inventory, customers, rental orders, and price history auditing.

## Database Schema (ER Diagram)
![Database Schema](erd.png)

## Project Structure
1. `01_schema.sql` — Database creation, tables with `IDENTITY` Primary Keys, Foreign Keys, `CHECK` constraints, many-to-many junction table (`RentalItems`), and unique/non-clustered indexes.
2. `02_seed_data_and_dml.sql` — Multi-row `INSERT` sample data, targeted `UPDATE` statements, conditional `DELETE`, and `TRUNCATE TABLE`.
3. `03_select_and_aggregations.sql` — Analytical queries using `COUNT`, `SUM`, `AVG`, `GROUP BY`, `ORDER BY` (`ASC`/`DESC`), and pagination (`OFFSET` / `FETCH NEXT`).
4. `04_joins_and_views.sql` — Two-table `LEFT JOIN`, three-table `INNER JOIN`, and reusable multi-table view (`vw_RentalSummaryByCustomer`).
5. `05_programmability.sql` — Scalar function (`fn_CalculateRentalCost`), audit trigger (`trg_Equipment_PriceAudit`), stored procedure (`sp_CompleteRental`), and manual transaction with `TRY...CATCH` and `ROLLBACK`.

## How to Run
Execute the `.sql` scripts sequentially from `01_schema.sql` to `05_programmability.sql` in SQL Server Management Studio (SSMS) or Azure Data Studio.
