-- Create Employees table
CREATE TABLE IF NOT EXISTS Employees (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    FirstName TEXT NOT NULL,
    LastName TEXT NOT NULL,
    Role TEXT NOT NULL,
    Department TEXT,
    Email TEXT,
    Phone TEXT,
    HireDate DATE DEFAULT CURRENT_DATE,
    IsActive INTEGER DEFAULT 1
);

-- Insert sample data
INSERT INTO
    Employees (
        FirstName,
        LastName,
        Role,
        Department,
        Email,
        Phone
    )
VALUES (
        'John',
        'Doe',
        'Senior Developer',
        'Engineering',
        'john.doe@sabre.com',
        '+1 (555) 123-4567'
    ),
    (
        'Jane',
        'Smith',
        'Product Manager',
        'Product Management',
        'jane.smith@sabre.com',
        '+1 (555) 234-5678'
    ),
    (
        'Robert',
        'Johnson',
        'QA Engineer',
        'Quality Assurance',
        'robert.johnson@sabre.com',
        '+1 (555) 345-6789'
    ),
    (
        'Sarah',
        'Williams',
        'UX Designer',
        'Design',
        'sarah.williams@sabre.com',
        '+1 (555) 456-7890'
    ),
    (
        'Michael',
        'Brown',
        'DevOps Engineer',
        'Operations',
        'michael.brown@sabre.com',
        '+1 (555) 567-8901'
    ),
    (
        'Emily',
        'Davis',
        'Frontend Developer',
        'Engineering',
        'emily.davis@sabre.com',
        '+1 (555) 678-9012'
    ),
    (
        'David',
        'Miller',
        'Backend Developer',
        'Engineering',
        'david.miller@sabre.com',
        '+1 (555) 789-0123'
    ),
    (
        'Lisa',
        'Wilson',
        'Scrum Master',
        'Project Management',
        'lisa.wilson@sabre.com',
        '+1 (555) 890-1234'
    );

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_employees_name ON Employees (LastName, FirstName);

CREATE INDEX IF NOT EXISTS idx_employees_role ON Employees (Role);

CREATE INDEX IF NOT EXISTS idx_employees_department ON Employees (Department);

CREATE INDEX IF NOT EXISTS idx_employees_active ON Employees (IsActive);