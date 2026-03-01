Rover Database Mockup 🐾
A relational database design for a pet-sitting platform, modeled after Rover. This project focuses on back-end architecture, data integrity, and efficient relational modeling to handle complex interactions between pet owners, sitters, and bookings.

🚀 Overview
The goal of this mockup was to design a scalable system that manages the "three-way" relationship between Users (Owners/Sitters), Pets, and Service Appointments. I focused on creating a normalized schema that prevents data redundancy.

🛠 Tech Stack
SQL Dialect: MySQL

Environment: VS Code

Design Tools: MySQL Workbench for ERD modeling

📊 Database Architecture
I implemented a 3rd Normal Form (3NF) schema to ensure high data integrity. 

Key features include:

Many-to-Many Relationships: Handled via bridge tables for bookings (connecting Owners, Sitters, and specific Pets).

Data Integrity: Used foreign key constraints and ON DELETE CASCADE triggers to manage pet medical records and user profiles securely.

Optimization: Developed indexed queries for filtering sitters by service type (boarding, walking) and geographic location.


📂 Project Structure
Bash
├── sql/
│   ├── schema.sql          # Table definitions and constraints
│   └── seed_data.sql       # Mock data for testing queries
├── docs/
│   └── rover_erd.png       # Entity-Relationship Diagram
└── README.md


🔍 Featured Queries
In schema.sql, you’ll find complex queries I wrote to handle:

Sitter Availability: Filtering sitters who are active and match specific pet requirements.

Booking History: Aggregating total spend and service frequency for specific users.



🎓 Academic Context
This project was developed as part of my Database Management coursework at Florida International University. It served as a practical application of relational algebra and schema optimization.