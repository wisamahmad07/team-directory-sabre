# Sabre Team Directory Application

# ColdFusion + React Integration Project

This project is a simple Team Directory application built to demonstrate how a ColdFusion backend can be integrated with a modern React frontend. It reflects a real-world setup where legacy backend systems expose APIs consumed by modern web interfaces.

---

## Project Overview

The application allows users to view a list of team members through a clean React interface while data is served from a ColdFusion REST API backed by a SQLite database.

Key highlights:

- ColdFusion REST API using CFML
- SQLite database for lightweight data storage
- React frontend built with Material-UI
- Proper CORS handling between frontend and backend
- Clear separation of backend and frontend concerns

---

## Project Structure (Structure made from chatgpt)

team-directory-sabre/
├── backend/
│ ├── Application.cfc
│ ├── api/
│ │ ├── employees.cfc
│ │ └── simple.cfc
│ ├── database.cfc
│ └── team_directory.db
├── database/
│ └── create_database.sql
├── frontend/
│ ├── public/
│ ├── src/
│ │ ├── components/
│ │ │ └── EmployeeList.jsx
│ │ ├── services/
│ │ │ └── api.js
│ │ ├── App.js
│ │ └── index.js
│ └── package.json
└── README.md

---

## Setup Instructions

### Prerequisites

- ColdFusion Server (Adobe ColdFusion 2018+ or Lucee), running on port `8500`
- SQLite JDBC Driver  
  Download from: https://github.com/xerial/sqlite-jdbc/releases  
  Place the JAR file in ColdFusion’s `lib` or `WEB-INF/lib` directory
- Node.js version 16 or later

---

## Database Setup

You can use the provided database file or create a new one.

Option 1:  
Copy `backend/team_directory.db` into your ColdFusion webroot.

Option 2:  
Create a new database using the SQL script:

sqlite3 team_directory.db < database/create_database.sql

## Backend Setup

- Deploy the `backend` folder inside your ColdFusion webroot
- Ensure the ColdFusion server is running
- Verify API access via:
  http://localhost:8500/api/employees

## Frontend Setup

Navigate to the frontend directory:

cd frontend

Install dependencies:

npm install

Start the development server:

npm start

Open the application in your browser:

http://localhost:3000

## Notes

- The frontend communicates with the ColdFusion API using REST calls.
- CORS is configured in `Application.cfc` to allow local development.
- This setup is intended for development and demonstration purposes.

---

## Outcome

This project demonstrates the ability to work with legacy backend technologies while building modern frontend applications, a common requirement in enterprise environments.
