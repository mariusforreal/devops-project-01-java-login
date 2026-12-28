CREATE TABLE IF NOT EXISTS Employee (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50)  NOT NULL,
    last_name  VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) NOT NULL,
    username   VARCHAR(50)  NOT NULL,
    password   VARCHAR(255) NOT NULL,
    regdate    DATE         NOT NULL,
    CONSTRAINT uq_employee_username UNIQUE (username),
    CONSTRAINT uq_employee_email UNIQUE (email)
);
