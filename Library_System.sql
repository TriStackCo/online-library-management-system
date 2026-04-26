--CREATE TABLES
CREATE TABLE UserTypes (
    UserTypeID INT IDENTITY(1,1) PRIMARY KEY,
    Type VARCHAR(30) NOT NULL UNIQUE
    CHECK (Type IN ('Member', 'Admin'))
);

CREATE TABLE BorrowingPolicies (
    PolicyID INT IDENTITY(1,1) PRIMARY KEY,
    MaxBooksAllowed INT NOT NULL CHECK (MaxBooksAllowed > 0),
    MaxBorrowDays INT NOT NULL CHECK (MaxBorrowDays > 0),
    FinePerDay DECIMAL(10,2) NOT NULL CHECK (FinePerDay > 0)
);

CREATE TABLE UserBorrowingPolicy (
    UserTypeID INT NOT NULL,
    PolicyID INT NOT NULL,
    FOREIGN KEY (UserTypeID) REFERENCES UserTypes(UserTypeID),
    FOREIGN KEY (PolicyID) REFERENCES BorrowingPolicies(PolicyID),
    PRIMARY KEY (UserTypeID, PolicyID)
);

CREATE TABLE CategoryPolicies (
    CategoryPolicyID INT IDENTITY(1,1) PRIMARY KEY,
    IsBorrowable BIT NOT NULL DEFAULT 1
);

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    CategoryPolicyID INT NOT NULL,
    FOREIGN KEY (CategoryPolicyID) REFERENCES CategoryPolicies(CategoryPolicyID)
);

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(20) NOT NULL,
    MiddleName VARCHAR(20) NULL,
    LastName VARCHAR(20) NOT NULL,
    Email VARCHAR(50) NOT NULL UNIQUE CHECK (Email LIKE '%@%.%'),
    Phone VARCHAR(15) NOT NULL CHECK (LEN(Phone) BETWEEN 10 AND 15),
    UserTypeID INT NOT NULL,
    RegistrationDate DATE DEFAULT CAST(GETDATE() AS DATE),
    Status VARCHAR(20) NOT NULL DEFAULT 'Active'
    CHECK (Status IN ('Active', 'Suspended')),
    FOREIGN KEY (UserTypeID) REFERENCES UserTypes(UserTypeID)
);

CREATE TABLE Books (
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    ISBN VARCHAR(20) NOT NULL UNIQUE CHECK (LEN(ISBN) IN (10,13)),
    Author VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    TotalCopies INT NOT NULL CHECK (TotalCopies >= 0),
    AvailableCopies INT NOT NULL CHECK (AvailableCopies >= 0),
    ReviewCount INT NOT NULL DEFAULT 0,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    CHECK (AvailableCopies <= TotalCopies)
);

CREATE TABLE Transactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    BookID INT NOT NULL,
    IssueDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    DueDate DATE NOT NULL,
    ReturnDate DATE,
    Status VARCHAR(20) NOT NULL
    CHECK (Status IN ('Borrowed', 'Returned', 'Overdue', 'Lost')),
    FOREIGN KEY (UserID)  REFERENCES Users(UserID),
    FOREIGN KEY (BookID)  REFERENCES Books(BookID)
);

CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    BookID INT NOT NULL,
    ReservationDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    Status VARCHAR(20) NOT NULL
    CHECK (Status IN ('Completed', 'Active', 'Cancelled')),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);

CREATE TABLE OverdueFines (
    FineID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT NOT NULL,
    FineAmount DECIMAL(10,2) NOT NULL CHECK (FineAmount > 0),
    PaidStatus VARCHAR(20) NOT NULL CHECK (PaidStatus IN ('Paid', 'Unpaid')),
    PaidDate DATE,
    FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID)
);

CREATE TABLE LostBooks (
    LostID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT NOT NULL,
    ReportedDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FineAmount DECIMAL(10,2) NOT NULL CHECK (FineAmount > 0),
    PaidStatus VARCHAR(30) CHECK (PaidStatus IN ('Paid', 'Unpaid')),
    FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID)
);

CREATE TABLE Reviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT NOT NULL,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    ReviewText VARCHAR(1000),
    ReviewDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID)
);

CREATE TABLE Notifications (
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    Message VARCHAR(500) NOT NULL,
    Type VARCHAR(30) NOT NULL
    CHECK (Type IN ('Due Reminder', 'Overdue', 'Reservation', 'Lost')),
    DateSent DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

CREATE TABLE AuditLogs (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    ActionType VARCHAR(50) NOT NULL CHECK (ActionType IN ('Update', 'Add', 'Delete')),
    EntityAffected VARCHAR(50) NOT NULL,
    Details VARCHAR(1000) NOT NULL,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
CREATE TABLE UserPasswords (
    UserID   INT PRIMARY KEY,
    Password VARCHAR(255) NOT NULL,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

-- INSERT SAMPLE DATA

INSERT INTO UserTypes (Type) VALUES
('Admin'), ('Member');

INSERT INTO BorrowingPolicies (MaxBooksAllowed, MaxBorrowDays, FinePerDay)
VALUES (5,14,20.00),(2,7,50.00);

INSERT INTO CategoryPolicies (IsBorrowable) VALUES (1),(0);

INSERT INTO Categories (CategoryName, CategoryPolicyID) VALUES
('Fiction',1),('Science',1),('History',1),
('Technology',1),('Reference',2),
('Islamic Studies',1),('Mathematics',1);

INSERT INTO UserBorrowingPolicy VALUES
(2,1),(1,1);

INSERT INTO Users (FirstName, MiddleName, LastName, Email, Phone, UserTypeID, Status) VALUES
('Sara',   'Fatima', 'Ahmed',     'sara.admin@library.com', '03001112222', 1, 'Active'),
('Ali',    NULL,     'Hassan',    'ali.hassan@gmail.com',   '03011234567', 2, 'Active'),
('Ayesha', 'Raza',   'Khan',      'ayesha.khan@gmail.com',  '03021234567', 2, 'Active'),
('Usman',  NULL,     'Tariq',     'usman.tariq@gmail.com',  '03031234567', 2, 'Active'),
('Fatima', 'Ahmed',  'Malik',     'fatima.malik@gmail.com', '03041234567', 2, 'Active'),
('Bilal',  NULL,     'Raza',      'bilal.raza@gmail.com',   '03051234567', 2, 'Suspended');

INSERT INTO Books (Title, ISBN, Author, CategoryID, TotalCopies, AvailableCopies, ReviewCount) VALUES
('Harry Potter and the Sorcerer''s Stone', '9780439708180', 'J.K. Rowling',       1, 5, 4, 0),
('A Brief History of Time',               '9780553380163', 'Stephen Hawking',     2, 3, 3, 1),
('Sapiens',                               '9780062316097', 'Yuval Noah Harari',   3, 4, 4, 1),
('Clean Code',                            '9780132350884', 'Robert C. Martin',    4, 2, 2, 0),
('Oxford English Dictionary',             '9780198611868', 'Oxford Press',        5, 2, 2, 0),
('The Alchemist',                         '9780062315007', 'Paulo Coelho',        1, 4, 4, 1),
('Introduction to Algorithms',            '9780262033848', 'Cormen',              7, 3, 2, 0),
('The Great Gatsby',                      '9780743273565', 'F. Scott Fitzgerald', 1, 3, 2, 0),
('Riyad as-Salihin',                      '9789960897714', 'Imam Nawawi',         6, 3, 3, 0),
('Physics for Scientists',                '9781133947271', 'Serway',              2, 2, 1, 0);

INSERT INTO Transactions (UserID, BookID, IssueDate, DueDate, ReturnDate, Status) VALUES
(2, 8,  '2026-03-01', '2026-03-15', NULL,         'Borrowed'),
(3, 10, '2026-03-10', '2026-03-24', NULL,         'Overdue'),
(4, 1,  '2026-03-15', '2026-03-29', NULL,         'Borrowed'),
(2, 3,  '2026-02-01', '2026-02-15', '2026-02-14', 'Returned'),
(3, 6,  '2026-02-05', '2026-02-19', '2026-02-25', 'Returned'),
(5, 2,  '2026-01-10', '2026-01-24', '2026-01-23', 'Returned'),
(4, 7,  '2026-01-15', '2026-01-29', NULL,         'Lost');

INSERT INTO Reservations (UserID, BookID, ReservationDate, Status) VALUES
(5, 8,  '2026-03-16', 'Active'),
(2, 10, '2026-03-20', 'Active'),
(3, 4,  '2026-02-10', 'Cancelled'),
(4, 6,  '2026-01-20', 'Completed');

INSERT INTO OverdueFines VALUES
(5, 120.00, 'Paid',    '2026-03-01'),
(2, 40.00,  'Unpaid', NULL),
(1, 220.00, 'Unpaid', NULL);

INSERT INTO LostBooks VALUES
(7, '2026-02-05', 500.00, 'Unpaid');

INSERT INTO Reviews (TransactionID, Rating, ReviewText) VALUES
(4, 5, 'Excellent book'),
(5, 4, 'Very nice read'),
(6, 5, 'Great content');

INSERT INTO Notifications (UserID, Message, Type) VALUES
(2, 'Book due soon',           'Due Reminder'),
(2, 'Book overdue',            'Overdue'),
(3, 'Overdue notice',          'Overdue'),
(5, 'Reserved book available', 'Reservation');

INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details) VALUES
(1, 'Add',    'Books', 'Added Harry Potter'),
(1, 'Add',    'Users', 'Added Ali'),
(1, 'Update', 'Users', 'Suspended Bilal'),
(1, 'Update', 'Books', 'Updated copies');

INSERT INTO UserPasswords (UserID, Password) 
VALUES (1, 'Admin@1234'),    
(2, 'Ali#5678'),      
(3, 'Ayesha@9012'),   
(4, 'Usman#3456'),    
(5, 'Fatima@7890'),   
(6, 'Bilal#1234');    

-- QUERIES

--search books
GO
CREATE VIEW vw_searchBooks AS
SELECT
    B.BookID,
    B.Title,
    B.Author,
    B.ISBN,
    B.TotalCopies,
    B.AvailableCopies,
    B.ReviewCount,
    C.CategoryName,
    CP.IsBorrowable
FROM Books B
JOIN Categories C    ON B.CategoryID      = C.CategoryID
JOIN CategoryPolicies CP ON C.CategoryPolicyID = CP.CategoryPolicyID;
GO

CREATE PROCEDURE sp_searchBooksByTitle
    @Title VARCHAR(100)
AS
BEGIN
    SELECT
        BookID,
        Title,
        Author,
        ISBN,
        CategoryName,
        AvailableCopies,
        TotalCopies,
        IsBorrowable,
        ReviewCount
    FROM vw_searchBooks
    WHERE Title LIKE '%' + @Title + '%'
    ORDER BY Title ASC;
END;
GO

CREATE PROCEDURE sp_searchBooksByAuthor
    @Author VARCHAR(100)
AS
BEGIN
    SELECT
        BookID,
        Title,
        Author,
        ISBN,
        CategoryName,
        AvailableCopies,
        TotalCopies,
        IsBorrowable,
        ReviewCount
    FROM vw_searchBooks
    WHERE Author LIKE '%' + @Author + '%'
    ORDER BY Author ASC;
END;
GO

CREATE PROCEDURE sp_searchBooksByISBN
    @ISBN VARCHAR(20)
AS
BEGIN
    SELECT
        BookID,
        Title,
        Author,
        ISBN,
        CategoryName,
        AvailableCopies,
        TotalCopies,
        IsBorrowable,
        ReviewCount
    FROM vw_searchBooks
    WHERE ISBN LIKE '%' + @ISBN + '%'
    ORDER BY Title ASC;
END;
GO

CREATE PROCEDURE sp_searchBooksByCategory
    @CategoryName VARCHAR(100)
AS
BEGIN
    SELECT
        BookID,
        Title,
        Author,
        ISBN,
        CategoryName,
        AvailableCopies,
        TotalCopies,
        IsBorrowable,
        ReviewCount
    FROM vw_searchBooks
    WHERE CategoryName LIKE '%' + @CategoryName + '%'
    ORDER BY CategoryName ASC, Title ASC;
END;
GO

--view book details
CREATE VIEW vw_viewBookDetails AS
SELECT
    B.BookID,
    B.Title,
    B.Author,
    B.ISBN,
    C.CategoryName,
    B.TotalCopies,
    B.AvailableCopies,
    B.ReviewCount,
    CASE
        WHEN CP.IsBorrowable = 0 THEN 'Not Borrowable'
        WHEN B.AvailableCopies > 0 THEN 'Available'
        ELSE 'Not Available'
    END AS AvailabilityStatus,
    CASE
        WHEN CP.IsBorrowable = 1 THEN 'Yes'
        ELSE 'No'
    END AS IsBorrowable
FROM Books B
JOIN Categories C        ON B.CategoryID       = C.CategoryID
JOIN CategoryPolicies CP ON C.CategoryPolicyID = CP.CategoryPolicyID;
GO

CREATE PROCEDURE sp_viewBookDetails
    @BookID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @BookID)
    BEGIN
        RAISERROR('Book does not exist.', 16, 1)
        RETURN
    END

    SELECT
        BookID,
        Title,
        Author,
        ISBN,
        CategoryName,
        TotalCopies,
        AvailableCopies,
        AvailabilityStatus,
        IsBorrowable,
        ReviewCount
    FROM vw_viewBookDetails
    WHERE BookID = @BookID;
END;
GO

--check availability
CREATE VIEW vw_checkAvailability AS
SELECT
    B.BookID,
    B.Title,
    B.TotalCopies,
    B.AvailableCopies,
    CASE
        WHEN CP.IsBorrowable = 0 THEN 'Not Borrowable'
        WHEN B.AvailableCopies > 0 THEN 'Available'
        ELSE 'Fully Borrowed'
    END AS AvailabilityStatus,
    (
        SELECT COUNT(*)
        FROM Reservations R
        WHERE R.BookID = B.BookID
        AND R.Status = 'Active'
    ) AS PeopleWaiting
FROM Books B
JOIN Categories C        ON B.CategoryID       = C.CategoryID
JOIN CategoryPolicies CP ON C.CategoryPolicyID = CP.CategoryPolicyID;
GO

CREATE PROCEDURE sp_checkAvailability
    @BookID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @BookID)
    BEGIN
        RAISERROR('Book does not exist.', 16, 1)
        RETURN
    END

    SELECT
        BookID,
        Title,
        TotalCopies,
        AvailableCopies,
        AvailabilityStatus,
        PeopleWaiting
    FROM vw_checkAvailability
    WHERE BookID = @BookID;
END;
GO

--view reviews of a book
CREATE VIEW vw_viewBookReviews AS
SELECT
    R.ReviewID,
    B.BookID,
    B.Title,
    CASE
        WHEN U.MiddleName IS NOT NULL
        THEN U.FirstName + ' ' + U.MiddleName + ' ' + U.LastName
        ELSE U.FirstName + ' ' + U.LastName
    END AS ReviewerName,
    R.Rating,
    R.ReviewText,
    R.ReviewDate
FROM Reviews R
JOIN Transactions T ON R.TransactionID = T.TransactionID
JOIN Users U        ON T.UserID        = U.UserID
JOIN Books B        ON T.BookID        = B.BookID;
GO

CREATE PROCEDURE sp_viewBookReviews
    @BookID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @BookID)
    BEGIN
        RAISERROR('Book does not exist.', 16, 1)
        RETURN
    END

    SELECT
        ReviewID,
        Title,
        ReviewerName,
        Rating,
        ReviewText,
        ReviewDate
    FROM vw_viewBookReviews
    WHERE BookID = @BookID
    ORDER BY ReviewDate DESC;
END;
GO

--show all categories
CREATE VIEW vw_showAllCategories AS
SELECT
    C.CategoryID,
    C.CategoryName,
    CASE
        WHEN CP.IsBorrowable = 1 THEN 'Yes'
        ELSE 'No'
    END AS IsBorrowable,
    COUNT(B.BookID) AS TotalBooks
FROM Categories C
JOIN CategoryPolicies CP ON C.CategoryPolicyID = CP.CategoryPolicyID
LEFT JOIN Books B         ON C.CategoryID       = B.CategoryID
GROUP BY
    C.CategoryID,
    C.CategoryName,
    CP.IsBorrowable;
GO

CREATE PROCEDURE sp_showAllCategories
AS
BEGIN
    SELECT
        CategoryID,
        CategoryName,
        IsBorrowable,
        TotalBooks
    FROM vw_showAllCategories
    ORDER BY CategoryName ASC;
END;
GO


--show books of a specific category
CREATE PROCEDURE sp_showBooksByCategory
    @CategoryName VARCHAR(100)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Categories WHERE CategoryName = @CategoryName)
    BEGIN
        RAISERROR('Category does not exist.', 16, 1)
        RETURN
    END

    SELECT
        BookID,
        Title,
        Author,
        ISBN,
        CategoryName,
        TotalCopies,
        AvailableCopies,
        CASE
            WHEN IsBorrowable = 0 THEN 'Not Borrowable'
            WHEN AvailableCopies > 0 THEN 'Available'
            ELSE 'Fully Borrowed'
        END AS AvailabilityStatus,
        ReviewCount
    FROM vw_searchBooks
    WHERE CategoryName = @CategoryName
    ORDER BY Title ASC;
END;
GO

--show borrowable and unborrowable books
CREATE VIEW vw_borrowableCategories AS

SELECT
    C.CategoryID,
    C.CategoryName,
    'Borrowable'     AS BorrowStatus,
    COUNT(B.BookID)  AS TotalBooks
FROM Categories C
JOIN CategoryPolicies CP ON C.CategoryPolicyID = CP.CategoryPolicyID
LEFT JOIN Books B         ON C.CategoryID       = B.CategoryID
WHERE CP.IsBorrowable = 1
GROUP BY C.CategoryID, C.CategoryName

UNION

SELECT
    C.CategoryID,
    C.CategoryName,
    'Non-Borrowable'  AS BorrowStatus,
    COUNT(B.BookID)   AS TotalBooks
FROM Categories C
JOIN CategoryPolicies CP ON C.CategoryPolicyID = CP.CategoryPolicyID
LEFT JOIN Books B         ON C.CategoryID       = B.CategoryID
WHERE CP.IsBorrowable = 0
GROUP BY C.CategoryID, C.CategoryName;
GO

CREATE PROCEDURE sp_showBorrowableCategories
AS
BEGIN
    SELECT
        CategoryID,
        CategoryName,
        BorrowStatus,
        TotalBooks
    FROM vw_borrowableCategories
    ORDER BY BorrowStatus ASC, CategoryName ASC;
END;
GO

--write review after returning a book
CREATE PROCEDURE sp_writeReview
    @UserID     INT,
    @BookID     INT,
    @Rating     INT,
    @ReviewText VARCHAR(1000) = NULL
AS
BEGIN
    DECLARE @TransactionID INT

    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @UserID)
    BEGIN
        RAISERROR('User does not exist.', 16, 1)
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @BookID)
    BEGIN
        RAISERROR('Book does not exist.', 16, 1)
        RETURN
    END

    SELECT TOP 1 @TransactionID = TransactionID
    FROM Transactions
    WHERE UserID = @UserID AND BookID = @BookID
    ORDER BY IssueDate DESC

    IF @TransactionID IS NULL
    BEGIN
        RAISERROR('No borrowing record found. You must borrow a book before reviewing it.', 16, 1)
        RETURN
    END

    IF EXISTS (SELECT 1 FROM Reviews WHERE TransactionID = @TransactionID)
    BEGIN
        RAISERROR('You have already submitted a review for this book.', 16, 1)
        RETURN
    END

    IF @Rating < 1 OR @Rating > 5
    BEGIN
        RAISERROR('Rating must be between 1 and 5.', 16, 1)
        RETURN
    END

    INSERT INTO Reviews (TransactionID, Rating, ReviewText, ReviewDate)
    VALUES (@TransactionID, @Rating, @ReviewText, CAST(GETDATE() AS DATE))

    UPDATE Books
    SET ReviewCount = ReviewCount + 1
    WHERE BookID = @BookID

    PRINT 'Review submitted successfully.'
END;
GO


--view specific user review
CREATE VIEW vw_viewMyReviews AS
SELECT
    R.ReviewID,
    U.UserID,
    CASE
        WHEN U.MiddleName IS NOT NULL
        THEN U.FirstName + ' ' + U.MiddleName + ' ' + U.LastName
        ELSE U.FirstName + ' ' + U.LastName
    END AS ReviewerName,
    B.BookID,
    B.Title,
    R.Rating,
    R.ReviewText,
    R.ReviewDate
FROM Reviews R
JOIN Transactions T ON R.TransactionID = T.TransactionID
JOIN Users U        ON T.UserID        = U.UserID
JOIN Books B        ON T.BookID        = B.BookID;
GO

CREATE PROCEDURE sp_viewMyReviews
    @UserID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @UserID)
    BEGIN
        RAISERROR('User does not exist.', 16, 1)
        RETURN
    END

    SELECT
        ReviewID,
        ReviewerName,
        BookID,
        Title,
        Rating,
        ReviewText,
        ReviewDate
    FROM vw_viewMyReviews
    WHERE UserID = @UserID
    ORDER BY ReviewDate DESC;
END;
GO

--show average rating of book
CREATE VIEW vw_bookAverageRating AS
SELECT
    B.BookID,
    B.Title,
    COUNT(R.ReviewID)           AS TotalReviews,
    CAST(AVG(CAST(R.Rating AS DECIMAL(3,2)))
         AS DECIMAL(3,2))       AS AverageRating,
    MAX(R.Rating)               AS HighestRating,
    MIN(R.Rating)               AS LowestRating
FROM Books B
JOIN Transactions T ON T.BookID        = B.BookID
JOIN Reviews R      ON R.TransactionID = T.TransactionID
GROUP BY B.BookID, B.Title;
GO

CREATE PROCEDURE sp_showAverageRating
    @BookID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @BookID)
    BEGIN
        RAISERROR('Book does not exist.', 16, 1)
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM vw_bookAverageRating WHERE BookID = @BookID)
    BEGIN
        RAISERROR('No reviews found for this book.', 16, 1)
        RETURN
    END

    SELECT
        BookID,
        Title,
        TotalReviews,
        AverageRating,
        HighestRating,
        LowestRating
    FROM vw_bookAverageRating
    WHERE BookID = @BookID;
END;
GO

--SHOW TOP-RATED BOOKS
CREATE PROCEDURE sp_showTopRatedBooks
    @TopN INT = 5
AS
BEGIN
    SELECT TOP (@TopN)
        BookID,
        Title,
        TotalReviews,
        AverageRating,
        HighestRating,
        LowestRating
    FROM vw_bookAverageRating
    ORDER BY AverageRating DESC, TotalReviews DESC;
END;
GO

--show books with no reviews
CREATE VIEW vw_booksWithNoReviews AS
SELECT
    B.BookID,
    B.Title,
    B.Author,
    C.CategoryName,
    B.TotalCopies,
    B.AvailableCopies
FROM Books B
JOIN Categories C   ON B.CategoryID    = C.CategoryID
LEFT JOIN Transactions T ON T.BookID   = B.BookID
LEFT JOIN Reviews R      ON R.TransactionID = T.TransactionID
WHERE R.ReviewID IS NULL

EXCEPT

SELECT
    B.BookID,
    B.Title,
    B.Author,
    C.CategoryName,
    B.TotalCopies,
    B.AvailableCopies
FROM Books B
JOIN Categories C   ON B.CategoryID    = C.CategoryID
JOIN Transactions T ON T.BookID        = B.BookID
JOIN Reviews R      ON R.TransactionID = T.TransactionID;
GO

CREATE PROCEDURE sp_showBooksWithNoReviews
AS
BEGIN
    SELECT
        BookID,
        Title,
        Author,
        CategoryName,
        TotalCopies,
        AvailableCopies
    FROM vw_booksWithNoReviews
    ORDER BY CategoryName ASC, Title ASC;
END;
GO

-- view profile
GO
CREATE VIEW vw_UserProfile AS
SELECT
    U.UserID,
    U.FirstName,
    U.MiddleName,
    U.LastName,
    CASE 
        WHEN U.MiddleName IS NOT NULL 
        THEN U.FirstName + ' ' + U.MiddleName + ' ' + U.LastName
        ELSE U.FirstName + ' ' + U.LastName
    END AS FullName,
    U.Email,
    U.Phone,
    U.RegistrationDate,
    U.Status,
    UT.Type AS UserType
FROM Users U
JOIN UserTypes UT ON U.UserTypeID = UT.UserTypeID

GO
CREATE PROCEDURE sp_viewProfile 
    @UserId INT
AS
BEGIN
    SELECT UP.*
    FROM vw_UserProfile UP
    WHERE UP.UserID = @UserId;
END;

--borrow a book:
GO
CREATE PROCEDURE sp_borrowBook
    @UserID INT,
    @BookID INT
AS
BEGIN
    DECLARE @UserStatus VARCHAR(20)
    DECLARE @AvailableCopies INT
    DECLARE @MaxBooksAllowed INT
    DECLARE @MaxBorrowDays INT
    DECLARE @CurrentlyBorrowed INT
    DECLARE @DueDate DATE

    SELECT @AvailableCopies = AvailableCopies
    FROM Books
    WHERE BookID = @BookID

    SELECT @UserStatus = Status
    FROM Users
    WHERE UserID = @UserID

    IF @UserStatus = 'Suspended'
    BEGIN
        RAISERROR('Your account is suspended. You cannot borrow books', 16, 1)
        RETURN
    END

    IF @AvailableCopies IS NULL
    BEGIN
        RAISERROR('Book does not exist.', 16, 1)
        RETURN
    END

    IF @AvailableCopies = 0
    BEGIN
        RAISERROR('No copies available for borrowing.', 16, 1)
        RETURN
    END

    SELECT
        @MaxBooksAllowed = BP.MaxBooksAllowed,
        @MaxBorrowDays = BP.MaxBorrowDays
    FROM Users U
    JOIN UserBorrowingPolicy UBP ON U.UserTypeID  = UBP.UserTypeID
    JOIN BorrowingPolicies   BP  ON UBP.PolicyID  = BP.PolicyID
    WHERE U.UserID = @UserID

    SELECT @CurrentlyBorrowed = COUNT(*)
    FROM Transactions
    WHERE UserID = @UserID
    AND Status = 'Borrowed'

    IF @CurrentlyBorrowed >= @MaxBooksAllowed
    BEGIN
        RAISERROR('You have reached your borrowing limit.', 16, 1)
        RETURN
    END

    SET @DueDate = DATEADD(DAY, @MaxBorrowDays, CAST(GETDATE() AS DATE))


    INSERT INTO Transactions (UserID, BookID, IssueDate, DueDate, Status)
    VALUES (@UserID, @BookID, CAST(GETDATE() AS DATE), @DueDate, 'Borrowed')

    UPDATE Reservations
    SET Status = 'Completed'
    WHERE UserID = @UserID
    AND BookID = @BookID
    AND Status = 'Active'

    UPDATE Books
    SET AvailableCopies = AvailableCopies - 1
    WHERE BookID = @BookID
END

--return book
GO
CREATE PROCEDURE sp_returnBook
    @UserID INT,
    @BookID INT
AS
BEGIN
    DECLARE @UserStatus INT 
    DECLARE @TransactionID  INT
    DECLARE @DueDate DATE
    DECLARE @Status VARCHAR(20)
    DECLARE @FinePerDay DECIMAL(10,2)
    DECLARE @OverdueDays INT
    DECLARE @FineAmount DECIMAL(10,2)
    DECLARE @WaitingUserID INT

    SELECT @UserStatus = Status
    FROM Users
    WHERE UserID = @UserID

    IF @UserStatus = 'Suspended'
    BEGIN
        RAISERROR('Your account is suspended. You cannot borrow books', 16, 1)
        RETURN
    END

    SELECT TOP 1
        @TransactionID = TransactionID,
        @DueDate = DueDate,
        @Status = Status
    FROM Transactions
    WHERE UserID = @UserID AND BookID = @BookID
    AND Status = 'Borrowed'
    ORDER BY IssueDate DESC

    IF @TransactionID IS NULL
    BEGIN
        RAISERROR('Transaction not found.', 16, 1)
        RETURN
    END

    UPDATE Transactions
    SET
        ReturnDate = CAST(GETDATE() AS DATE),
        Status     = CASE
                        WHEN CAST(GETDATE() AS DATE) > DueDate
                        THEN 'Overdue'
                        ELSE 'Returned'
                     END
    WHERE TransactionID = @TransactionID

    UPDATE Books
    SET AvailableCopies = AvailableCopies + 1
    WHERE BookID = @BookID

    SET @OverdueDays = DATEDIFF(DAY, @DueDate, CAST(GETDATE() AS DATE))

    IF @OverdueDays > 0
    BEGIN
        SELECT @FinePerDay = BP.FinePerDay
        FROM Users U
        JOIN UserBorrowingPolicy UBP ON U.UserTypeID = UBP.UserTypeID
        JOIN BorrowingPolicies BP ON UBP.PolicyID = BP.PolicyID
        WHERE U.UserID = @UserID

        SET @FineAmount = @OverdueDays * @FinePerDay

        INSERT INTO OverdueFines (TransactionID, FineAmount, PaidStatus)
        VALUES (@TransactionID, @FineAmount, 'Unpaid')

        INSERT INTO Notifications (UserID, Message, Type)
        VALUES (
            @UserID,
            'A fine has been imposed on you for delaying the return of the book. Please pay it by the due date.',
            'Overdue'
        )
    END

    SELECT TOP 1 @WaitingUserID = UserID
    FROM Reservations
    WHERE BookID = @BookID AND Status = 'Active'
    ORDER BY ReservationDate ASC

    IF @WaitingUserID IS NOT NULL
    BEGIN
        INSERT INTO Notifications (UserID, Message, Type)
        VALUES (
            @WaitingUserID,
            'A copy of the book you reserved is now available. Please borrow it soon.',
            'Reservation'
        )
    END
END

--view borrowed books
GO
CREATE VIEW vw_viewBorrowedBooks AS
SELECT T.TransactionID, T.UserID, B.BookID, B.Title, B.Author, 
       T.IssueDate, T.DueDate, T.Status
FROM Transactions T
JOIN Books B ON T.BookID = B.BookID
WHERE T.Status = 'Borrowed'


GO
CREATE PROCEDURE sp_viewBorrowedBooks
    @UserID INT
AS
BEGIN
    SELECT*
    FROM vw_viewBorrowedBooks
    WHERE UserID = @UserID
END


--view borrowing history
GO
CREATE VIEW vw_viewBorrowingHistory AS
SELECT 
    T.TransactionID, T.UserID, B.BookID, B.Title, B.Author, 
    T.IssueDate, T.DueDate, T.ReturnDate, T.Status,
    ODF.FineAmount, ODF.PaidStatus
FROM Transactions T
JOIN Books B ON T.BookID = B.BookID
LEFT JOIN OverdueFines ODF ON T.TransactionID = ODF.TransactionID

GO
CREATE PROCEDURE sp_viewBorrowingHistory
    @UserID INT
AS
BEGIN
    SELECT *
    FROM vw_viewBorrowingHistory
    WHERE UserID = @UserID
    ORDER BY IssueDate DESC
END

--report a lost book
GO
CREATE PROCEDURE sp_reportLostBook
    @UserID INT,
    @BookID INT
AS
BEGIN
    DECLARE @TransationID INT
    DECLARE @Status VARCHAR(20)
    DECLARE @FinePerDay DECIMAL(10,2)
    DECLARE @MaxDays INT
    DECLARE @FineAmount DECIMAL(10,2)

    SELECT TOP 1 @TransationID = T.TransactionID, @Status = T.Status
    FROM Transactions T
    WHERE T.UserID = @UserID AND T.BookID = @BookID
    AND T.Status = 'Borrowed'
    ORDER BY T.IssueDate DESC

    IF @TransationID IS NULL
    BEGIN
        RAISERROR('Transaction not found.', 16, 1)
        RETURN
    END

    IF @Status != 'Borrowed'
    BEGIN
        RAISERROR('Only currently borrowed books can be reported as lost.', 16, 1)
        RETURN
    END

    UPDATE Transactions 
    SET Status = 'Lost'
    WHERE TransactionID = @TransationID

    SELECT
        @FinePerDay = BP.FinePerDay, @MaxDays = BP.MaxBorrowDays
    FROM Users U
    JOIN UserBorrowingPolicy UBP ON U.UserTypeID = UBP.UserTypeID
    JOIN BorrowingPolicies BP ON UBP.PolicyID = BP.PolicyID
    WHERE U.UserID = @UserID

    SET @FineAmount = @FinePerDay * @MaxDays

    INSERT INTO LostBooks (TransactionID, ReportedDate, FineAmount, PaidStatus)
    VALUES (@TransationID, CAST(GETDATE() AS DATE), @FineAmount, 'Unpaid');

    INSERT INTO Notifications (UserID, Message, Type)
    VALUES (
        @UserID,
        'A fine has been imposed on you for reporting a lost book. Please ensure it is paid timely',
        'Lost'
    )

    UPDATE Books 
    SET TotalCopies = TotalCopies - 1
    WHERE BookID = @BookID

END

--Reserve book if unavailable
GO
CREATE PROCEDURE sp_reserveBook
    @UserID INT,
    @BookID INT
AS
BEGIN
    DECLARE @AvailableCopies INT
    DECLARE @AlreadyReserved INT

    SELECT @AvailableCopies = B.AvailableCopies
    FROM Books B
    WHERE B.BookID = @BookID

    IF @AvailableCopies IS NULL
    BEGIN
        RAISERROR('Requested book does not exist.', 16, 1)
        RETURN
    END

    IF @AvailableCopies > 0
    BEGIN
        RAISERROR('Book is currently available. You can borrow it directly.', 16, 1)
        RETURN
    END

    SELECT @AlreadyReserved = COUNT(*)
    FROM Reservations
    WHERE UserID = @UserID
    AND BookID = @BookID
    AND Status = 'Active'

    IF @AlreadyReserved > 0
    BEGIN
        RAISERROR('You already have an active reservation for this book.', 16, 1)
        RETURN
    END

    IF @AvailableCopies <= 0
    BEGIN
        INSERT INTO Reservations(UserID, BookID, ReservationDate, Status)
        VALUES (@UserID, @BookID, CAST(GETDATE() AS DATE) , 'Active')
    END
END

--view reservation by id
GO
CREATE VIEW vw_viewReservations AS
SELECT R.ReservationID, R.UserID,R.BookID, R.ReservationDate, R.Status
FROM Reservations R

GO
CREATE PROCEDURE sp_viewReservations
    @UserID INT
AS
BEGIN
    SELECT* 
    FROM vw_viewReservations
    WHERE UserID = @UserID
END

---view active reservations
GO
CREATE PROCEDURE sp_viewActiveReservations
AS
BEGIN
    SELECT* 
    FROM Reservations R
    WHERE R.Status = 'Active'
END

--cancel reservations
GO
CREATE PROCEDURE sp_cancelReservation
    @UserID INT,
    @ReservationID INT
AS
BEGIN
    DECLARE @CurrentStatus VARCHAR(20)
    DECLARE @OwnerUserID INT

    SELECT
        @CurrentStatus = Status,
        @OwnerUserID = UserID
    FROM Reservations
    WHERE ReservationID = @ReservationID

    IF @CurrentStatus IS NULL
    BEGIN
        RAISERROR('Reservation not found.', 16, 1)
        RETURN
    END

    IF @OwnerUserID != @UserID
    BEGIN
        RAISERROR('You are not authorized to cancel this reservation.', 16, 1)
        RETURN
    END

    IF @CurrentStatus != 'Active'
    BEGIN
        RAISERROR('Only active reservations can be cancelled.', 16, 1)
        RETURN
    END

    UPDATE Reservations
    SET Status = 'Cancelled'
    WHERE ReservationID = @ReservationID
END


---logging cancel reservation
GO
CREATE TRIGGER trg_logCancelReservation
ON Reservations
AFTER UPDATE
AS
BEGIN
    DECLARE @UserID INT
    DECLARE @BookID INT
    DECLARE @ReservationID INT
    DECLARE @Details VARCHAR(1000)

    SELECT
        @UserID = i.UserID,
        @BookID = i.BookID,
        @ReservationID = i.ReservationID
    FROM INSERTED i
    JOIN DELETED d ON i.ReservationID = d.ReservationID
    WHERE i.Status = 'Cancelled' AND d.Status = 'Active'

    IF @UserID IS NOT NULL
    BEGIN
        SET @Details = 'AdminID: ' + CAST(@UserID AS VARCHAR) +
                       ' cancelled reservation for BookID: ' + CAST(@BookID AS VARCHAR) +
                       ' | ReservationID: ' + CAST(@ReservationID AS VARCHAR) +
                       ' | CancelledDate: ' + CAST(CAST(GETDATE() AS DATE) AS VARCHAR)

        INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details)
        VALUES (@UserID, 'Delete', 'Reservations', @Details)
    END
END

--view users with overdue books
GO
CREATE VIEW vw_viewOverdueUsers AS
SELECT
    U.UserID,
    U.FirstName,
    U.MiddleName,
    U.LastName,
    CASE 
        WHEN U.MiddleName IS NOT NULL 
        THEN U.FirstName + ' ' + U.MiddleName + ' ' + U.LastName
        ELSE U.FirstName + ' ' + U.LastName
    END AS FullName,
    U.Email,
    U.Phone,
    B.Title AS OverdueBook,
    T.TransactionID,
    T.IssueDate,
    T.DueDate,
    DATEDIFF(DAY, T.DueDate, CAST(GETDATE() AS DATE)) AS DaysOverdue
FROM Users U
JOIN Transactions T ON U.UserID = T.UserID
JOIN Books B ON T.BookID = B.BookID
WHERE T.Status IN ('Borrowed', 'Overdue')
AND CAST(GETDATE() AS DATE) > T.DueDate

GO
CREATE PROCEDURE sp_viewOverdueUsers
AS
BEGIN
    SELECT *
    FROM vw_viewOverdueUsers
    ORDER BY DaysOverdue DESC
END


--logging add,delete & update in Books
GO
CREATE TRIGGER trg_auditBook
ON Books
AFTER INSERT, UPDATE
AS
BEGIN
    -- Read the AdminID that was set in the SP
    DECLARE @adminUserID INT = CAST(SUBSTRING(CONTEXT_INFO(), 1, 4) AS INT)

    DECLARE @action VARCHAR(50)

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @action = 'Update'
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @action = 'Add'

    INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details)
    SELECT @adminUserID, @action, 'Books', CONCAT('BookID: ', ISNULL(CAST(i.BookID AS VARCHAR), CAST(d.BookID AS VARCHAR)),
                                                  ' | Title: ',  ISNULL(i.Title, d.Title),
                                                  ' | ISBN: ',   ISNULL(i.ISBN, d.ISBN),
                                                  ' | Copies: ', ISNULL(CAST(i.TotalCopies AS VARCHAR), CAST(d.TotalCopies AS VARCHAR)))
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.BookID = d.BookID
END

--adding a book
GO
CREATE PROCEDURE sp_addBook
    @title VARCHAR(100), @ISBN VARCHAR(20),
    @author VARCHAR(100), @categoryID INT,
    @totalCopies INT, @addedBy INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY

        --passing this to trigger so that audit log can be proper 
        DECLARE @AdminID VARBINARY(128) = CAST(@addedBy AS VARBINARY(128))
        SET CONTEXT_INFO @AdminID

        IF (@totalCopies <= 0)
           RAISERROR('Total copies for a new book can not be 0',16,1)

        INSERT INTO Books (Title, ISBN, Author, CategoryID, TotalCopies, AvailableCopies)
        VALUES (@title, @ISBN, @author, @categoryID, @totalCopies, @totalCopies)

        DECLARE @NewBookID INT = SCOPE_IDENTITY()

        COMMIT TRANSACTION
        SELECT @NewBookID AS NewBookID

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev INT = ERROR_SEVERITY()
        DECLARE @ErrState INT = ERROR_STATE()

        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END

--update a book
GO 
CREATE PROCEDURE sp_updateBookDetails
    @bookID INT, @title VARCHAR(100) = NULL,
    @author VARCHAR(100) = NULL, @categoryID INT = NULL,
    @updatedBy INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @bookID)
            RAISERROR('Book not found', 16, 1)

        ELSE IF @categoryID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Categories WHERE CategoryID = @categoryID)
            RAISERROR('Category not found', 16, 1)

        ELSE IF @categoryID IS NOT NULL AND EXISTS (
            SELECT 1 FROM Categories c
            WHERE c.CategoryID = @categoryID 
            AND EXISTS (
                SELECT 1 FROM CategoryPolicies cp
                WHERE cp.CategoryPolicyID = c.CategoryPolicyID 
                AND cp.IsBorrowable = 0
            )
        )
        BEGIN       
            IF EXISTS (
                SELECT 1 FROM Transactions
                WHERE BookID = @bookID AND Status IN ('Borrowed', 'Overdue')
            )
                RAISERROR('Cannot change category to non-borrowable as book is currently borrowed', 16, 1)

            ELSE IF EXISTS (
                SELECT 1 FROM Reservations
                WHERE BookID = @bookID AND Status = 'Active'
            )
                RAISERROR('Cannot change category to non-borrowable as book has active reservations', 16, 1)

        END
       
           DECLARE @AdminID VARBINARY(128) = CAST(@updatedBy AS VARBINARY(128))
           SET CONTEXT_INFO @AdminID

            UPDATE Books
            SET
                Title      = ISNULL(@title, Title),
                Author     = ISNULL(@author, Author),
                CategoryID = ISNULL(@categoryID, CategoryID)
            WHERE BookID = @bookID

            COMMIT TRANSACTION
       
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev INT = ERROR_SEVERITY()
        DECLARE @ErrState INT = ERROR_STATE()

        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--managing book copies
GO
CREATE PROCEDURE sp_manageBookCopies
    @bookID INT, @totalCopies INT,
    @updatedBy INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        DECLARE @borrowedCopies INT

        IF NOT EXISTS (SELECT 1 FROM Books WHERE BookID = @bookID)
            RAISERROR('Book not found', 16, 1)

        ELSE
        BEGIN
            SELECT @borrowedCopies = COUNT(*)
            FROM Transactions
            WHERE BookID = @bookID AND Status IN ('Borrowed', 'Overdue')

            IF @totalCopies < @borrowedCopies
                RAISERROR('Total copies cannot be less than currently borrowed copies', 16, 1)

        END

        DECLARE @AdminID VARBINARY(128) = CAST(@updatedBy AS VARBINARY(128))
        SET CONTEXT_INFO @AdminID

        UPDATE Books
        SET
            TotalCopies     = @totalCopies,
            AvailableCopies = @totalCopies - @borrowedCopies
        WHERE BookID = @bookID

        COMMIT TRANSACTION

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev INT = ERROR_SEVERITY()
        DECLARE @ErrState INT = ERROR_STATE()

        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--logging add,delete & update in Categories
GO
CREATE TRIGGER trg_auditCategory
ON Categories
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @adminUserID INT = CAST(SUBSTRING(CONTEXT_INFO(), 1, 4) AS INT)

    DECLARE @action VARCHAR(50)

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @action = 'Update'
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @action = 'Add'

    INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details)
    SELECT
        @adminUserID,
        @action,
        'Categories',
        CONCAT(
            'CategoryID: ',      ISNULL(CAST(i.CategoryID AS VARCHAR),   CAST(d.CategoryID AS VARCHAR)),
            ' | Name: ',         ISNULL(i.CategoryName,                  d.CategoryName),
            ' | PolicyID: ',     ISNULL(CAST(i.CategoryPolicyID AS VARCHAR), CAST(d.CategoryPolicyID AS VARCHAR))
        )
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.CategoryID = d.CategoryID
END
GO

--add a category
GO
CREATE PROCEDURE sp_addCategory
    @categoryName VARCHAR(100),
    @isBorrowable BIT,
    @addedBy      INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        DECLARE @AdminID VARBINARY(128) = CAST(@addedBy AS VARBINARY(128))
        SET CONTEXT_INFO @AdminID

        IF (@categoryName IS NULL OR LTRIM(RTRIM(@categoryName)) = '')
            RAISERROR('Category name cannot be empty.', 16, 1)

        DECLARE @PolicyID INT
        SELECT @PolicyID = CategoryPolicyID
        FROM CategoryPolicies
        WHERE IsBorrowable = @isBorrowable

        INSERT INTO Categories (CategoryName, CategoryPolicyID)
        VALUES (@categoryName, @PolicyID)

        DECLARE @NewCategoryID INT = SCOPE_IDENTITY()

        COMMIT TRANSACTION
        SELECT @NewCategoryID AS NewCategoryID

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION
        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--update a category
GO
CREATE PROCEDURE sp_updateCategory
    @categoryID   INT,
    @categoryName VARCHAR(100) = NULL,
    @isBorrowable BIT          = NULL,
    @updatedBy    INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        DECLARE @AdminID VARBINARY(128) = CAST(@updatedBy AS VARBINARY(128))
        SET CONTEXT_INFO @AdminID

        IF NOT EXISTS (SELECT 1 FROM Categories WHERE CategoryID = @categoryID)
            RAISERROR('Category not found.', 16, 1)

        IF @isBorrowable = 0
        BEGIN
            IF EXISTS (
                SELECT 1
                FROM Transactions t
                JOIN Books b ON t.BookID = b.BookID
                WHERE b.CategoryID = @categoryID
                  AND t.Status = 'Borrowed'
            )
                RAISERROR('Cannot mark non-borrowable: books in this category are currently borrowed.', 16, 1)

            IF EXISTS (
                SELECT 1
                FROM Reservations r
                JOIN Books b ON r.BookID = b.BookID
                WHERE b.CategoryID = @categoryID
                  AND r.Status = 'Active'
            )
                RAISERROR('Cannot mark non-borrowable: active reservations exist for books in this category.', 16, 1)
        END

        DECLARE @TargetPolicyID INT = NULL
        IF @isBorrowable IS NOT NULL
        BEGIN
            SELECT @TargetPolicyID = CategoryPolicyID
            FROM CategoryPolicies
            WHERE IsBorrowable = @isBorrowable

        END

        UPDATE Categories
        SET
            CategoryName     = COALESCE(@categoryName,    CategoryName),
            CategoryPolicyID = COALESCE(@TargetPolicyID,  CategoryPolicyID)
        WHERE CategoryID = @categoryID

        COMMIT TRANSACTION

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION
        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

---view all transactions
CREATE VIEW vw_allTransactions
AS
    SELECT t.TransactionID, u.UserID, u.FirstName + ' ' + u.LastName  AS MemberName, b.BookID,
        b.Title AS BookTitle, b.Author, t.IssueDate,t.DueDate, t.ReturnDate,t.Status
    FROM Transactions t
    JOIN Users u ON t.UserID = u.UserID
    JOIN Books b ON t.BookID = b.BookID
GO


---view lost books
GO
CREATE VIEW vw_lostBooks
AS
    SELECT lb.LostID, lb.ReportedDate,u.UserID, u.FirstName + ' ' + u.LastName AS MemberName,
        b.BookID,b.Title AS BookTitle, b.Author, lb.FineAmount, lb.PaidStatus AS PaymentStatus
    FROM LostBooks lb
    JOIN Transactions t ON lb.TransactionID = t.TransactionID
    JOIN Users u ON t.UserID = u.UserID
    JOIN Books b ON t.BookID = b.BookID
GO

--viewing notifications
GO
CREATE VIEW vw_checkNotifications
AS
SELECT n.NotificationID,n.UserID, u.FirstName + ' ' + u.LastName AS Name, n.Message, n.Type,n.DateSent
FROM Notifications n
JOIN Users u ON n.UserID = u.UserID
GO

--viewing all fines
GO
CREATE VIEW vw_checkAllFines
AS
SELECT f.FineID, 'Overdue' AS FineType, t.UserID, u.FirstName + ' ' + u.LastName AS MemberName, b.Title AS BookTitle, f.FineAmount, f.PaidStatus
FROM OverdueFines f
JOIN Transactions t ON f.TransactionID = t.TransactionID
JOIN Users u ON t.UserID = u.UserID
JOIN Books b ON t.BookID = b.BookID

UNION ALL

SELECT lb.LostID, 'Lost' AS FineType, t.UserID, u.FirstName + ' ' + u.LastName   AS MemberName,b.Title AS BookTitle, lb.FineAmount, lb.PaidStatus
FROM LostBooks lb
JOIN Transactions t ON lb.TransactionID = t.TransactionID
JOIN Users u ON t.UserID = u.UserID
JOIN Books b ON t.BookID = b.BookID
GO

CREATE PROCEDURE sp_getFines
    @UserID INT = NULL,
    @PaidStatus VARCHAR(10) = NULL,
    @FineType VARCHAR(10) = NULL
AS
BEGIN
    SELECT * FROM vw_checkAllFines
    WHERE (@UserID IS NULL OR UserID = @UserID)
      AND (@PaidStatus IS NULL OR PaidStatus = @PaidStatus)
      AND (@FineType IS NULL OR FineType = @FineType)
END

--logging add,delete & update in BorrowingPolicy 
GO
CREATE TRIGGER trg_auditBorrowingPolicy
ON BorrowingPolicies
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @adminUserID INT = CAST(SUBSTRING(CONTEXT_INFO(), 1, 4) AS INT)

    DECLARE @action VARCHAR(50)

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @action = 'Update'
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @action = 'Add'

    INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details)
    SELECT
        @adminUserID,
        @action,
        'Borrowing Policy',
        CONCAT(
            'PolicyID: ', ISNULL(CAST(i.PolicyID AS VARCHAR), CAST(d.PolicyID AS VARCHAR)),
            ' | Maximum books allowed: ', ISNULL(i.MaxBooksAllowed, d.MaxBooksAllowed),
            ' | FinePerDay: ', ISNULL(CAST(i.FinePerDay AS VARCHAR), CAST(d.FinePerDay AS VARCHAR))
        )
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.PolicyID = d.PolicyID
END
GO

---adding a policy
GO
CREATE PROCEDURE sp_defineBorrowingPolicy
    @maxBooksAllowed INT,
    @maxBorrowDays   INT,
    @finePerDay      DECIMAL(10,2),
    @addedBy         INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        DECLARE @AdminID VARBINARY(128) = CAST(@addedBy AS VARBINARY(128))
        SET CONTEXT_INFO @AdminID

        IF @maxBooksAllowed <= 0
            RAISERROR('MaxBooksAllowed must be greater than 0.', 16, 1)

        IF @maxBorrowDays <= 0
            RAISERROR('MaxBorrowDays must be greater than 0.', 16, 1)

        IF @finePerDay <= 0
            RAISERROR('FinePerDay must be greater than 0.', 16, 1)

        INSERT INTO BorrowingPolicies (MaxBooksAllowed, MaxBorrowDays, FinePerDay)
        VALUES (@maxBooksAllowed, @maxBorrowDays, @finePerDay)

        DECLARE @NewPolicyID INT = SCOPE_IDENTITY()

        COMMIT TRANSACTION
        SELECT @NewPolicyID AS NewPolicyID

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION
        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--updating a policy
GO
CREATE PROCEDURE sp_updateBorrowingPolicy
    @policyID        INT,
    @maxBooksAllowed INT          = NULL,
    @maxBorrowDays   INT          = NULL,
    @finePerDay      DECIMAL(10,2)= NULL,
    @updatedBy       INT
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        DECLARE @AdminID VARBINARY(128) = CAST(@updatedBy AS VARBINARY(128))
        SET CONTEXT_INFO @AdminID

        IF NOT EXISTS (SELECT 1 FROM BorrowingPolicies WHERE PolicyID = @policyID)
            RAISERROR('Borrowing policy not found.', 16, 1)

        IF @maxBooksAllowed IS NOT NULL AND @maxBooksAllowed <= 0
            RAISERROR('MaxBooksAllowed must be greater than 0.', 16, 1)

        IF @maxBorrowDays IS NOT NULL AND @maxBorrowDays <= 0
            RAISERROR('MaxBorrowDays must be greater than 0.', 16, 1)

        IF @finePerDay IS NOT NULL AND @finePerDay <= 0
            RAISERROR('FinePerDay must be greater than 0.', 16, 1)

        UPDATE BorrowingPolicies
        SET
            MaxBooksAllowed = COALESCE(@maxBooksAllowed, MaxBooksAllowed),
            MaxBorrowDays   = COALESCE(@maxBorrowDays,   MaxBorrowDays),
            FinePerDay      = COALESCE(@finePerDay,       FinePerDay)
        WHERE PolicyID = @policyID

        COMMIT TRANSACTION

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION
        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--logging add,update, delete a user
GO
CREATE TRIGGER trg_auditUser
ON Users
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @adminUserID INT 

    IF CONTEXT_INFO() IS NULL
        SET @adminUserID = 0
    ELSE
        SET @adminUserID = CAST(SUBSTRING(CONTEXT_INFO(), 1, 4) AS INT)


    DECLARE @action VARCHAR(50)

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @action = 'Update'
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @action = 'Add'

    INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details)
    SELECT
        CASE WHEN @adminUserID = 0
             THEN i.UserID
             ELSE @adminUserID
        END,
        @action,
        'Users',
        CONCAT(
            'UserID: ',    ISNULL(CAST(i.UserID   AS VARCHAR), CAST(d.UserID   AS VARCHAR)),
            ' | Name: ',   ISNULL(i.FirstName,                 d.FirstName),
            ' | Email: ',  ISNULL(i.Email,                     d.Email),
            ' | Status: ', ISNULL(i.Status,                    d.Status)
        )
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.UserID = d.UserID
END
GO

--adding a user
GO
CREATE PROCEDURE sp_addingUser
    @firstName  VARCHAR(20),
    @middleName VARCHAR(20) = NULL,
    @lastName   VARCHAR(20),
    @email      VARCHAR(50),
    @phone      VARCHAR(15),
    @password   VARCHAR(255),
    @userTypeID INT         = NULL,
    @addedBy    INT         = NULL
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY

        EXEC sp_validatePassword @Password = @password

        IF @addedBy IS NULL
            SET @userTypeID = 2
        ELSE
        BEGIN
            SET @userTypeID = ISNULL(@userTypeID, 2)
            DECLARE @AdminID VARBINARY(128) = CAST(@addedBy AS VARBINARY(128))
            SET CONTEXT_INFO @AdminID
        END

        IF (@firstName IS NULL OR LTRIM(RTRIM(@firstName)) = '')
            RAISERROR('First name cannot be empty.', 16, 1)

        IF (@lastName IS NULL OR LTRIM(RTRIM(@lastName)) = '')
            RAISERROR('Last name cannot be empty.', 16, 1)

        IF (@email NOT LIKE '%@%.%')
            RAISERROR('Invalid email format.', 16, 1)

        IF EXISTS (SELECT 1 FROM Users WHERE Email = @email)
            RAISERROR('An account with this email already exists.', 16, 1)

        IF (LEN(@phone) NOT BETWEEN 10 AND 15)
            RAISERROR('Phone number must be between 10 and 15 characters.', 16, 1)

        IF NOT EXISTS (SELECT 1 FROM UserTypes WHERE UserTypeID = @userTypeID)
            RAISERROR('Invalid user type.', 16, 1)

        INSERT INTO Users (FirstName, MiddleName, LastName, Email, Phone, UserTypeID)
        VALUES (@firstName, @middleName, @lastName, @email, @phone, @userTypeID)

        DECLARE @NewUserID INT = SCOPE_IDENTITY()

        INSERT INTO UserPasswords (UserID, Password)
        VALUES (@NewUserID, @password)

        COMMIT TRANSACTION
        SELECT @NewUserID AS NewUserID

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION

        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--update profile
GO
CREATE PROCEDURE sp_updateProfile
    @UserID     INT,
    @FirstName  VARCHAR(20)  = NULL,
    @MiddleName VARCHAR(20)  = NULL,
    @LastName   VARCHAR(20)  = NULL,
    @Phone      VARCHAR(15)  = NULL,
    @Email      VARCHAR(50)  = NULL,
    @Password   VARCHAR(255) = NULL,
    @updatedBy  INT          = NULL
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY

        IF @Password IS NOT NULL
            EXEC sp_validatePassword @Password = @Password

        DECLARE @Admin VARBINARY(128) = CAST(@updatedBy AS VARBINARY(128))
        SET CONTEXT_INFO @Admin

        UPDATE Users
        SET
            FirstName  = COALESCE(@FirstName,  FirstName),
            MiddleName = COALESCE(@MiddleName, MiddleName),
            LastName   = COALESCE(@LastName,   LastName),
            Phone      = COALESCE(@Phone,      Phone),
            Email      = COALESCE(@Email,      Email)
        WHERE UserID = @UserID

        IF @Password IS NOT NULL
        BEGIN
            UPDATE UserPasswords
            SET Password  = @Password
            WHERE UserID = @UserID
        END

        COMMIT TRANSACTION

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION

        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

---suspending or activating a user
GO
DROP PROCEDURE IF EXISTS sp_changeUserStatus
GO
CREATE PROCEDURE sp_changeUserStatus
    @targetUserID INT,      
    @newStatus    VARCHAR(20), 
    @adminID      INT       
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY

        IF NOT EXISTS (SELECT 1 FROM Users WHERE UserID = @targetUserID)
            RAISERROR('Target user does not exist.', 16, 1)

        IF @newStatus NOT IN ('Active', 'Suspended')
            RAISERROR('Invalid status. Use Active or Suspended.', 16, 1)

        DECLARE @Admin VARBINARY(128) = CAST(@adminID AS VARBINARY(128))
        SET CONTEXT_INFO @Admin

        UPDATE Users
        SET Status = @newStatus
        WHERE UserID = @targetUserID

        COMMIT TRANSACTION

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev INT = ERROR_SEVERITY()
        DECLARE @ErrState INT = ERROR_STATE()

        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END
GO

--ALtering the trigger auditBooks
GO
ALTER TRIGGER trg_auditBook
ON Books
AFTER INSERT, UPDATE
AS
BEGIN
    DECLARE @adminUserID INT

    -- Safely read CONTEXT_INFO — if NULL or zero, skip audit
    IF CONTEXT_INFO() IS NULL
        SET @adminUserID = NULL
    ELSE
        SET @adminUserID = CAST(SUBSTRING(CONTEXT_INFO(), 1, 4) AS INT)

    -- Only log if a valid admin ID was set (skip member-triggered updates)
    IF @adminUserID IS NULL OR @adminUserID = 0
        RETURN

    DECLARE @action VARCHAR(50)
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @action = 'Update'
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @action = 'Add'

    INSERT INTO AuditLogs (UserID, ActionType, EntityAffected, Details)
    SELECT @adminUserID, @action, 'Books',
        CONCAT('BookID: ', ISNULL(CAST(i.BookID AS VARCHAR), CAST(d.BookID AS VARCHAR)),
               ' | Title: ',  ISNULL(i.Title,  d.Title),
               ' | ISBN: ',   ISNULL(i.ISBN,   d.ISBN),
               ' | Copies: ', ISNULL(CAST(i.TotalCopies AS VARCHAR), CAST(d.TotalCopies AS VARCHAR)))
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.BookID = d.BookID
END
GO

--Altering the procedure returnBook
GO
ALTER PROCEDURE sp_returnBook
    @UserID INT,
    @BookID INT
AS
BEGIN
    DECLARE @UserStatus VARCHAR(20)   -- ← was INT, must be VARCHAR
    DECLARE @TransactionID INT
    DECLARE @DueDate DATE
    DECLARE @Status VARCHAR(20)
    DECLARE @FinePerDay DECIMAL(10,2)
    DECLARE @OverdueDays INT
    DECLARE @FineAmount DECIMAL(10,2)
    DECLARE @WaitingUserID INT

    SELECT @UserStatus = Status
    FROM Users
    WHERE UserID = @UserID

    IF @UserStatus = 'Suspended'
    BEGIN
        RAISERROR('Your account is suspended. You cannot return books', 16, 1)
        RETURN
    END

    SELECT TOP 1
        @TransactionID = TransactionID,
        @DueDate = DueDate,
        @Status = Status
    FROM Transactions
    WHERE UserID = @UserID AND BookID = @BookID
    AND Status = 'Borrowed'
    ORDER BY IssueDate DESC

    IF @TransactionID IS NULL
    BEGIN
        RAISERROR('Transaction not found.', 16, 1)
        RETURN
    END

    UPDATE Transactions
    SET
        ReturnDate = CAST(GETDATE() AS DATE),
        Status     = CASE
                        WHEN CAST(GETDATE() AS DATE) > DueDate
                        THEN 'Overdue'
                        ELSE 'Returned'
                     END
    WHERE TransactionID = @TransactionID

    UPDATE Books
    SET AvailableCopies = AvailableCopies + 1
    WHERE BookID = @BookID

    SET @OverdueDays = DATEDIFF(DAY, @DueDate, CAST(GETDATE() AS DATE))

    IF @OverdueDays > 0
    BEGIN
        SELECT @FinePerDay = BP.FinePerDay
        FROM Users U
        JOIN UserBorrowingPolicy UBP ON U.UserTypeID = UBP.UserTypeID
        JOIN BorrowingPolicies BP ON UBP.PolicyID = BP.PolicyID
        WHERE U.UserID = @UserID

        SET @FineAmount = @OverdueDays * @FinePerDay

        INSERT INTO OverdueFines (TransactionID, FineAmount, PaidStatus)
        VALUES (@TransactionID, @FineAmount, 'Unpaid')

        INSERT INTO Notifications (UserID, Message, Type)
        VALUES (@UserID, 'A fine has been imposed on you for delaying the return of the book.', 'Overdue')
    END

    SELECT TOP 1 @WaitingUserID = UserID
    FROM Reservations
    WHERE BookID = @BookID AND Status = 'Active'
    ORDER BY ReservationDate ASC

    IF @WaitingUserID IS NOT NULL
    BEGIN
        INSERT INTO Notifications (UserID, Message, Type)
        VALUES (@WaitingUserID, 'A copy of the book you reserved is now available.', 'Reservation')
    END
END
GO

--Adding New PROCEDURE sp_getUserByEmail and PROCEDURE sp_verifyPassword
GO
CREATE PROCEDURE sp_getUserByEmail
    @Email VARCHAR(50)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = @Email)
    BEGIN
        RAISERROR('User not found.', 16, 1)
        RETURN
    END

    SELECT 
        UP.UserID,
        UP.FullName,
        UP.FirstName,
        UP.MiddleName,
        UP.LastName,
        UP.Email,
        UP.Phone,
        UP.Status,
        UP.UserType,
        UP.RegistrationDate
    FROM vw_UserProfile UP
    WHERE UP.Email = @Email
END
GO

CREATE PROCEDURE sp_verifyPassword
    @Email    VARCHAR(50),
    @Password VARCHAR(255)
AS
BEGIN
    SELECT 1 AS Match
    FROM UserPasswords UP
    JOIN Users U ON UP.UserID = U.UserID
    WHERE U.Email = @Email 
    AND UP.Password = @Password
END
GO

--Altering my user as validate password procedure does not exist
ALTER PROCEDURE sp_addingUser
    @firstName  VARCHAR(20),
    @middleName VARCHAR(20) = NULL,
    @lastName   VARCHAR(20),
    @email      VARCHAR(50),
    @phone      VARCHAR(15),
    @password   VARCHAR(255),
    @userTypeID INT         = NULL,
    @addedBy    INT         = NULL
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        IF @addedBy IS NULL
            SET @userTypeID = 2
        ELSE
        BEGIN
            SET @userTypeID = ISNULL(@userTypeID, 2)
            DECLARE @AdminID VARBINARY(128) = CAST(@addedBy AS VARBINARY(128))
            SET CONTEXT_INFO @AdminID
        END

        IF (@firstName IS NULL OR LTRIM(RTRIM(@firstName)) = '')
            RAISERROR('First name cannot be empty.', 16, 1)

        IF (@lastName IS NULL OR LTRIM(RTRIM(@lastName)) = '')
            RAISERROR('Last name cannot be empty.', 16, 1)

        IF (@email NOT LIKE '%@%.%')
            RAISERROR('Invalid email format.', 16, 1)

        IF EXISTS (SELECT 1 FROM Users WHERE Email = @email)
            RAISERROR('An account with this email already exists.', 16, 1)

        IF (LEN(@phone) NOT BETWEEN 10 AND 15)
            RAISERROR('Phone number must be between 10 and 15 characters.', 16, 1)

        IF NOT EXISTS (SELECT 1 FROM UserTypes WHERE UserTypeID = @userTypeID)
            RAISERROR('Invalid user type.', 16, 1)

        INSERT INTO Users (FirstName, MiddleName, LastName, Email, Phone, UserTypeID)
        VALUES (@firstName, @middleName, @lastName, @email, @phone, @userTypeID)

        DECLARE @NewUserID INT = SCOPE_IDENTITY()

        INSERT INTO UserPasswords (UserID, Password)
        VALUES (@NewUserID, @password)

        COMMIT TRANSACTION
        SELECT @NewUserID AS NewUserID

    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION
        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_STATE()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END

--Altering update profile as now validate password does not exist:
ALTER PROCEDURE sp_updateProfile
    @UserID     INT,
    @FirstName  VARCHAR(20)  = NULL,
    @MiddleName VARCHAR(20)  = NULL,
    @LastName   VARCHAR(20)  = NULL,
    @Phone      VARCHAR(15)  = NULL,
    @Email      VARCHAR(50)  = NULL,
    @Password   VARCHAR(255) = NULL,
    @updatedBy  INT          = NULL
AS
BEGIN
    BEGIN TRANSACTION
    BEGIN TRY
        DECLARE @Admin VARBINARY(128) = CAST(@updatedBy AS VARBINARY(128))
        SET CONTEXT_INFO @Admin

        UPDATE Users
        SET
            FirstName  = COALESCE(@FirstName,  FirstName),
            MiddleName = COALESCE(@MiddleName, MiddleName),
            LastName   = COALESCE(@LastName,   LastName),
            Phone      = COALESCE(@Phone,      Phone),
            Email      = COALESCE(@Email,      Email)
        WHERE UserID = @UserID

        IF @Password IS NOT NULL
        BEGIN
            UPDATE UserPasswords
            SET Password = @Password
            WHERE UserID = @UserID
        END

        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION
        DECLARE @ErrMsg   NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrSev   INT            = ERROR_SEVERITY()
        DECLARE @ErrState INT            = ERROR_State()
        RAISERROR(@ErrMsg, @ErrSev, @ErrState)
    END CATCH
END

--Now inserting hashed passwords in userpassword table
INSERT INTO UserPasswords (UserID, Password) VALUES
(1, '$2b$10$RblZqff3hQc0WA.ejW1VQeJ/PRdLt5sm7FWimk0n0V9eyDV.eVynK'),
(2, '$2b$10$asou32i68tvX.Dw2EDrODOb1LkSMD7AW0S1BNmflk0p4U49pbVf36'),
(3, '$2b$10$PpG6ugY3W5wMngb/Vq9Jk.qUvZSEvRO93xT.9ypXRQeB2FJmFZm6O'),
(4, '$2b$10$zPEoWxnGf3TuvHj2A5Svre0wqIBpN3zs2pDjDBouVmihgNwUxex12'),
(5, '$2b$10$CILinIbwH3sN9uG0b7C8wuFecC1QG79iixqAkJdJcc.b/VqUO1aJa'),
(6, '$2b$10$fz7rhlCz7xCkfyqsJYxtPeEvgUljikD.d8szRg/ySfs32RCEnQKU.');

--adding a new procedure to get passwords from the user:
GO
CREATE PROCEDURE sp_getPasswordByUserID
    @UserID INT
AS
BEGIN
    SELECT Password
    FROM UserPasswords
    WHERE UserID = @UserID
END
GO


SELECT UserID, Password FROM UserPasswords ORDER BY UserID