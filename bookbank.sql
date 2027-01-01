PRAGMA foreign_keys=ON;

-- Book Bank DBMS PBL: SQLite, 14-day loans, maximum 3, Rs. 2/day fine.
CREATE TABLE IF NOT EXISTS student (
 student_id TEXT PRIMARY KEY, name TEXT NOT NULL, department TEXT NOT NULL,
 year INTEGER NOT NULL CHECK(year BETWEEN 1 AND 4)
);
CREATE TABLE IF NOT EXISTS book (
 book_id INTEGER PRIMARY KEY, title TEXT NOT NULL, author TEXT NOT NULL,
 subject TEXT NOT NULL, total_copies INTEGER NOT NULL CHECK(total_copies>0),
 available_copies INTEGER NOT NULL CHECK(available_copies BETWEEN 0 AND total_copies)
);
CREATE TABLE IF NOT EXISTS issue (
 issue_id INTEGER PRIMARY KEY, student_id TEXT NOT NULL REFERENCES student(student_id),
 book_id INTEGER NOT NULL REFERENCES book(book_id),
 issue_date TEXT NOT NULL DEFAULT CURRENT_DATE,
 due_date TEXT GENERATED ALWAYS AS (date(issue_date,'+14 days')) STORED,
 return_date TEXT CHECK(return_date IS NULL OR return_date>=issue_date)
);
CREATE TABLE IF NOT EXISTS fine (
 fine_id INTEGER PRIMARY KEY, issue_id INTEGER NOT NULL UNIQUE REFERENCES issue(issue_id),
 amount INTEGER NOT NULL CHECK(amount>0), paid TEXT NOT NULL DEFAULT 'NO' CHECK(paid IN ('YES','NO'))
);
CREATE INDEX IF NOT EXISTS idx_open_loans ON issue(student_id) WHERE return_date IS NULL;
CREATE INDEX IF NOT EXISTS idx_due_date ON issue(due_date) WHERE return_date IS NULL;
CREATE TRIGGER IF NOT EXISTS trg_limit BEFORE INSERT ON issue
WHEN (SELECT COUNT(*) FROM issue WHERE student_id=NEW.student_id AND return_date IS NULL)>=3
BEGIN SELECT RAISE(ABORT,'Limit reached: maximum 3 open loans'); END;
CREATE TRIGGER IF NOT EXISTS trg_stock_check BEFORE INSERT ON issue
WHEN (SELECT available_copies FROM book WHERE book_id=NEW.book_id)=0
BEGIN SELECT RAISE(ABORT,'No copies available'); END;
CREATE TRIGGER IF NOT EXISTS trg_issue AFTER INSERT ON issue
WHEN NEW.return_date IS NULL
BEGIN UPDATE book SET available_copies=available_copies-1 WHERE book_id=NEW.book_id; END;
CREATE TRIGGER IF NOT EXISTS trg_return AFTER UPDATE OF return_date ON issue
WHEN OLD.return_date IS NULL AND NEW.return_date IS NOT NULL
BEGIN
 UPDATE book SET available_copies=available_copies+1 WHERE book_id=NEW.book_id;
 INSERT INTO fine(issue_id,amount)
 SELECT NEW.issue_id,2*CAST(julianday(NEW.return_date)-julianday(NEW.due_date) AS INTEGER)
 WHERE NEW.return_date>NEW.due_date;
END;
CREATE TRIGGER IF NOT EXISTS trg_no_reopen BEFORE UPDATE OF return_date ON issue
WHEN OLD.return_date IS NOT NULL AND NEW.return_date IS NOT OLD.return_date
BEGIN SELECT RAISE(ABORT,'Returned loans cannot be modified'); END;
CREATE VIEW IF NOT EXISTS v_available_books AS
 SELECT book_id,title,author,available_copies FROM book WHERE available_copies>0;
CREATE VIEW IF NOT EXISTS v_pending_returns AS
 SELECT i.issue_id,s.name,b.title,i.issue_date,i.due_date
 FROM issue i JOIN student s ON s.student_id=i.student_id
 JOIN book b ON b.book_id=i.book_id WHERE i.return_date IS NULL;

-- Synthetic demo data only (no actual student records).
INSERT OR IGNORE INTO student VALUES('DEMO-001','Demo Student','CSE',2);
INSERT OR IGNORE INTO book VALUES(101,'Database System Concepts','Silberschatz','DBMS',3,3);
INSERT OR IGNORE INTO issue(issue_id,student_id,book_id,issue_date) VALUES(1,'DEMO-001',101,'2026-11-01');
UPDATE issue SET return_date='2026-11-18' WHERE issue_id=1 AND return_date IS NULL;

-- Reports
SELECT * FROM v_available_books;
SELECT * FROM v_pending_returns;
SELECT * FROM fine;
SELECT * FROM v_pending_returns WHERE due_date < date('now');
