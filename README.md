# Book Bank Management System

DBMS project using SQLite to manage campus textbook lending and returns.

## Features
- Student and book records with relational constraints.
- Loans for 14 days; maximum three open loans per student.
- Automatic stock updates and Rs. 2 per overdue day.
- Views and queries for available books, pending returns and fines.
- Indexed open-loan and due-date lookups.

## Run the project
Install SQLite 3 and run this command in a terminal from the repository folder:

    sqlite3 bookbank.db < bookbank.sql

The script creates the schema, demonstrates a synthetic loan and late return, and runs reports. The sample loan has a three-day overdue period and a Rs. 6 fine. No private student records or report are included.

## Expected outcome
A more organised and transparent book bank with accurate availability, lending and fine records, reducing manual record keeping.
