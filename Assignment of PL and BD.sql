
 Table Creation Scripts

sql
// Create database
CREATE DATABASE IF NOT EXISTS university_library;
USE university_library;

// STUDENTS table
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    department VARCHAR(50) NOT NULL,
    year INT CHECK (year BETWEEN 1 AND 5),
    enrollment_date DATE NOT NULL,
    status ENUM('active', 'graduated', 'suspended') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_department (department),
    INDEX idx_status (status)
);

// BOOKS table
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100) NOT NULL,
    publisher VARCHAR(100),
    publication_year YEAR,
    category VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL,
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    price DECIMAL(10,2),
    location VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_department (department),
    INDEX idx_author (author)
);

// BORROWS table
CREATE TABLE borrows (
    borrow_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    fine_amount DECIMAL(10,2) DEFAULT 0.00,
    status ENUM('borrowed', 'returned', 'overdue') DEFAULT 'borrowed',
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    INDEX idx_borrow_date (borrow_date),
    INDEX idx_due_date (due_date),
    INDEX idx_student_book (student_id, book_id),
    CONSTRAINT chk_dates CHECK (due_date >= borrow_date)
);

// LIBRARY_STAFF table
CREATE TABLE library_staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role ENUM('librarian', 'assistant', 'admin') DEFAULT 'assistant',
    department VARCHAR(50),
    hire_date DATE NOT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

// Insert sample data
INSERT INTO students (name, email, department, year, enrollment_date, status) VALUES
('Alice Johnson', 'alice.johnson@auca.ac.rw', 'Computer Science', 3, '2022-09-01', 'active'),
('Bob Smith', 'bob.smith@auca.ac.rw', 'Business', 2, '2023-09-01', 'active'),
('Carol Davis', 'carol.davis@auca.ac.rw', 'Engineering', 4, '2021-09-01', 'active'),
('David Wilson', 'david.wilson@auca.ac.rw', 'Medicine', 5, '2020-09-01', 'active'),
('Eva Brown', 'eva.brown@auca.ac.rw', 'Arts', 1, '2024-09-01', 'active'),
('Frank Miller', 'frank.miller@auca.ac.rw', 'Computer Science', 3, '2022-09-01', 'active'),
('Grace Lee', 'grace.lee@auca.ac.rw', 'Business', 2, '2023-09-01', 'active');

INSERT INTO books (isbn, title, author, publisher, publication_year, category, department, total_copies, available_copies, price) VALUES
('9780134685991', 'Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', 2019, 'Textbook', 'Computer Science', 10, 8, 120.00),
('9780078022159', 'Financial Accounting', 'Robert Libby', 'McGraw-Hill', 2020, 'Textbook', 'Business', 8, 6, 95.00),
('9781119496649', 'Engineering Mechanics', 'J. L. Meriam', 'Wiley', 2021, 'Textbook', 'Engineering', 6, 4, 110.00),
('9780323359569', 'Medical Terminology', 'Peggy Leonard', 'Elsevier', 2022, 'Reference', 'Medicine', 5, 5, 85.00),
('9780061120084', 'To Kill a Mockingbird', 'Harper Lee', 'HarperCollins', 1960, 'Fiction', 'Arts', 3, 2, 15.00),
('9780545582886', 'Harry Potter and the Sorcerers Stone', 'J.K. Rowling', 'Scholastic', 1997, 'Fiction', 'Arts', 5, 3, 20.00),
('9780135166307', 'Introduction to Algorithms', 'Thomas Cormen', 'MIT Press', 2022, 'Textbook', 'Computer Science', 7, 5, 150.00);

INSERT INTO borrows (student_id, book_id, borrow_date, due_date, return_date, fine_amount, status) VALUES
(1, 1, '2024-01-10', '2024-02-10', '2024-02-05', 0.00, 'returned'),
(1, 7, '2024-01-15', '2024-02-15', '2024-02-10', 0.00, 'returned'),
(2, 2, '2024-01-12', '2024-02-12', '2024-02-20', 8.00, 'returned'),
(3, 3, '2024-01-18', '2024-02-18', NULL, 15.00, 'overdue'),
(1, 5, '2024-02-01', '2024-03-01', '2024-02-28', 0.00, 'returned'),
(4, 4, '2024-02-05', '2024-03-05', '2024-03-03', 0.00, 'returned'),
(5, 6, '2024-02-10', '2024-03-10', NULL, 0.00, 'borrowed'),
(6, 1, '2024-02-15', '2024-03-15', NULL, 0.00, 'borrowed'),
(7, 2, '2024-02-18', '2024-03-18', NULL, 0.00, 'borrowed'),
(1, 7, '2024-02-20', '2024-03-20', NULL, 0.00, 'borrowed');

INSERT INTO library_staff (name, email, role, department, hire_date, status) VALUES
('John Librarian', 'john.librarian@auca.ac.rw', 'librarian', 'Computer Science', '2020-01-15', 'active'),
('Mary Assistant', 'mary.assistant@auca.ac.rw', 'assistant', 'Business', '2021-03-10', 'active'),
('Peter Admin', 'peter.admin@auca.ac.rw', 'admin', NULL, '2019-06-01', 'active');

1. INNER JOIN - Active Borrowings with Student Details

// Get all currently borrowed books with student information
SELECT 
    b.borrow_id,
    s.name AS student_name,
    s.department AS student_dept,
    bk.title AS book_title,
    bk.author,
    b.borrow_date,
    b.due_date,
    DATEDIFF(CURDATE(), b.due_date) AS days_overdue
FROM borrows b
INNER JOIN students s ON b.student_id = s.student_id
INNER JOIN books bk ON b.book_id = bk.book_id
WHERE b.status IN ('borrowed', 'overdue')
    AND b.return_date IS NULL
ORDER BY b.due_date ASC;

//Business Interpretation: This query shows all books currently borrowed by students, 
helping librarians track active loans and identify overdue books that need follow-up.

2. LEFT JOIN - Students Who Never Borrowed Books

// Find students who have never borrowed any books
SELECT 
    s.student_id,
    s.name,
    s.department,
    s.enrollment_date,
    s.year,
    COUNT(b.borrow_id) AS total_borrowings
FROM students s
LEFT JOIN borrows b ON s.student_id = b.student_id
WHERE s.status = 'active'
GROUP BY s.student_id, s.name, s.department, s.enrollment_date, s.year
HAVING total_borrowings = 0
ORDER BY s.enrollment_date DESC;

 //Business Interpretation: Identifies active students who haven't used library services.
 The library can reach out to these students with orientation sessions or promotions to
  increase resource utilization.

  3. RIGHT JOIN - Books Never Borrowed

  //Find books that have never been borrowed
    SELECT 
    bk.book_id,
    bk.title,
    bk.author,
    bk.category,
    bk.department,
    bk.total_copies,
    bk.available_copies,
    MAX(b.borrow_date) AS last_borrowed
FROM borrows b
RIGHT JOIN books bk ON b.book_id = bk.book_id
WHERE b.borrow_id IS NULL
ORDER BY bk.department, bk.category;

//Business Interpretation: Identifies underutilized books in the collection.
 This helps librarians make decisions about book retention, relocation,
  or removal to free up shelf space.

4. FULL OUTER JOIN (Simulated in MySQL) - Complete Student-Book Analysis

//Simulate FULL OUTER JOIN to see all students and their borrowing history
   SELECT 
    COALESCE(s.student_id, bk.book_id) AS id,
    s.name AS student_name,
    bk.title AS book_title,
    b.borrow_date,
    b.return_date,
    CASE 
        WHEN s.student_id IS NULL THEN 'Book without borrower'
        WHEN bk.book_id IS NULL THEN 'Student without book'
        WHEN b.borrow_id IS NULL THEN 'Student not borrowed this book'
        ELSE 'Borrowing record exists'
    END AS record_status
FROM students s
LEFT JOIN borrows b ON s.student_id = b.student_id
LEFT JOIN books bk ON b.book_id = bk.book_id
WHERE s.student_id IN (1, 2, 3)  -- Sample students for demonstration
   OR bk.book_id IN (1, 2, 3)    -- Sample books for demonstration
UNION
SELECT 
    COALESCE(s.student_id, bk.book_id) AS id,
    s.name AS student_name,
    bk.title AS book_title,
    b.borrow_date,
    b.return_date,
    CASE 
        WHEN s.student_id IS NULL THEN 'Book without borrower'
        WHEN bk.book_id IS NULL THEN 'Student without book'
        WHEN b.borrow_id IS NULL THEN 'Student not borrowed this book'
        ELSE 'Borrowing record exists'
    END AS record_status
FROM students s
RIGHT JOIN borrows b ON s.student_id = b.student_id
RIGHT JOIN books bk ON b.book_id = bk.book_id
WHERE s.student_id IN (1, 2, 3)
   OR bk.book_id IN (1, 2, 3);

//Business Interpretation: Provides a complete view of student-book relationships,
    helping identify patterns in borrowing behavior and gaps in book utilization.

    5. SELF JOIN - Compare Students in Same Department

    //Compare borrowing patterns of students in the same department
SELECT 
    s1.name AS student1,
    s1.year AS year1,
    s2.name AS student2,
    s2.year AS year2,
    s1.department,
    COUNT(DISTINCT b1.book_id) AS student1_borrowings,
    COUNT(DISTINCT b2.book_id) AS student2_borrowings,
    ABS(COUNT(DISTINCT b1.book_id) - COUNT(DISTINCT b2.book_id)) AS borrowing_difference
FROM students s1
INNER JOIN students s2 ON s1.department = s2.department 
    AND s1.student_id < s2.student_id  -- Avoid duplicates
LEFT JOIN borrows b1 ON s1.student_id = b1.student_id
    AND b1.borrow_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
LEFT JOIN borrows b2 ON s2.student_id = b2.student_id
    AND b2.borrow_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
WHERE s1.status = 'active' 
    AND s2.status = 'active'
    AND s1.year = s2.year  -- Compare students in same year
GROUP BY s1.student_id, s2.student_id, s1.name, s2.name, s1.department, s1.year, s2.year
HAVABS(COUNT(DISTINCT b1.book_id) - COUNT(DISTINCT b2.book_id)) >= 3
ORDER BY s1.department, borrowing_difference DESC;

//Business Interpretation: Compares library usage among peers in the same
 department and year. 
Helps identify students who may need encouragement to use library 
resources more effectively.

Part B: Window Functions Implementation

1. Ranking Functions - Top Books by Department

// Rank books within each department based on borrowing frequency
SELECT 
    department,
    title,
    author,
    total_borrowings,
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY total_borrowings DESC) AS dept_rank,
    RANK() OVER (ORDER BY total_borrowings DESC) AS overall_rank,
    DENSE_RANK() OVER (ORDER BY total_borrowings DESC) AS dense_overall_rank,
    PERCENT_RANK() OVER (ORDER BY total_borrowings DESC) * 100 AS borrowing_percentile
FROM (
    SELECT 
        b.department,
        bk.title,
        bk.author,
        COUNT(br.borrow_id) AS total_borrowings,
        COUNT(DISTINCT br.student_id) AS unique_students
    FROM books bk
    LEFT JOIN borrows br ON bk.book_id = br.book_id
    GROUP BY bk.book_id, bk.title, bk.author, b.department
) AS book_stats
WHERE total_borrowings > 0
ORDER BY department, dept_rank;

//Interpretation: Identifies the most popular books in each department. 
Library management can use this to purchase additional copies of high-demand
 books and consider removing rarely borrowed books.

 2. Aggregate Window Functions - Monthly Borrowing Trends

 //Running totals and moving averages of monthly borrowing activity
SELECT 
    DATE_FORMAT(borrow_date, '%Y-%m') AS borrow_month,
    COUNT(borrow_id) AS monthly_borrowings,
    COUNT(DISTINCT student_id) AS unique_students,
    -- Running total of borrowings
    SUM(COUNT(borrow_id)) OVER (ORDER BY DATE_FORMAT(borrow_date, '%Y-%m') 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
    -- 3-month moving average
    AVG(COUNT(borrow_id)) OVER (ORDER BY DATE_FORMAT(borrow_date, '%Y-%m') 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3m,
    -- Minimum in rolling 3-month window
    MIN(COUNT(borrow_id)) OVER (ORDER BY DATE_FORMAT(borrow_date, '%Y-%m') 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS min_3m,
    -- Maximum in rolling 3-month window
    MAX(COUNT(borrow_id)) OVER (ORDER BY DATE_FORMAT(borrow_date, '%Y-%m') 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS max_3m
FROM borrows
WHERE borrow_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(borrow_date, '%Y-%m')
ORDER BY borrow_month;

//Interpretation: Shows borrowing trends over time with running totals 
and smoothed averages. 
Helps predict future demand and identify seasonal patterns (e.g., exam periods).

3. Navigation Functions - Month-over-Month Growth Analysis3. Navigation Functions
 - Month-over-Month Growth Analysis

 //Compare monthly borrowing activity with previous and following months
WITH monthly_stats AS (
    SELECT 
        DATE_FORMAT(borrow_date, '%Y-%m') AS activity_month,
        COUNT(borrow_id) AS total_borrowings,
        COUNT(DISTINCT student_id) AS active_students,
        SUM(CASE WHEN return_date > due_date THEN 1 ELSE 0 END) AS overdue_count
    FROM borrows
    GROUP BY DATE_FORMAT(borrow_date, '%Y-%m')
)
SELECT 
    activity_month,
    total_borrowings,
    active_students,
    overdue_count,
    LAG(total_borrowings, 1) OVER (ORDER BY activity_month) AS previous_month,
    total_borrowings - LAG(total_borrowings, 1) OVER (ORDER BY activity_month) AS monthly_change,
    ROUND((total_borrowings - LAG(total_borrowings, 1) OVER (ORDER BY activity_month)) / 
        LAG(total_borrowings, 1) OVER (ORDER BY activity_month) * 100, 2) AS growth_pct,
    LEAD(total_borrowings, 1) OVER (ORDER BY activity_month) AS next_month,
    ROUND(AVG(total_borrowings) OVER (ORDER BY activity_month 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS trailing_3m_avg
FROM monthly_stats
ORDER BY activity_month DESC;

//Interpretation: Analyzes month-over-month changes in library usage. 
Helps identify growth trends, peak periods,
 and the effectiveness of library promotion activities.

 4. Distribution Functions - Student Segmentation

 // Segment students into quartiles based on their borrowing activity
SELECT 
    student_id,
    name,
    department,
    year,
    total_borrowings,
    total_overdue,
    days_since_last_borrow,
    //segment into 4 borrowing frequency quartiles
    NTILE(4) OVER (ORDER BY total_borrowings DESC) AS frequency_quartile,
    // Segment into 4 recency quartiles
    NTILE(4) OVER (ORDER BY days_since_last_borrow) AS recency_quartile,
    // Cumulative distribution of borrowings
    ROUND(CUME_DIST() OVER (ORDER BY total_borrowings DESC) * 100, 2) AS borrowing_percentile,
    //Student engagement score
    ROUND((CUME_DIST() OVER (ORDER BY total_borrowings DESC) * 0.7 + 
           (1 - CUME_DIST() OVER (ORDER BY days_since_last_borrow)) * 0.3) * 100, 2) AS engagement_score
FROM (
    SELECT 
        s.student_id,
        s.name,
        s.department,
        s.year,
        COUNT(b.borrow_id) AS total_borrowings,
        SUM(CASE WHEN b.return_date > b.due_date THEN 1 ELSE 0 END) AS total_overdue,
        DATEDIFF(CURDATE(), MAX(b.borrow_date)) AS days_since_last_borrow
    FROM students s
    LEFT JOIN borrows b ON s.student_id = b.student_id
        AND b.borrow_date >= DATE_SUB(CURDATE(), INTERVAL 365 DAY)
    WHERE s.status = 'active'
    GROUP BY s.student_id, s.name, s.department, s.year
) AS student_stats
ORDER BY total_borrowings DESC, days_since_last_borrow;

//Interpretation: Segments students based on their library usage patterns. 
Allows targeted communication: top quartile students get VIP privileges, 
middle quartiles get regular updates, and bottom quartiles get re-engagement campaigns.