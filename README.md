# Student Consultation Booking System (SCBS) - UUM

A web-based academic consultation scheduling and booking system built with Java (Servlets & JSP), Apache Tomcat 10, and MySQL (XAMPP).

## Group Members (Debuggers.exe)
* Nurul Natasya (314041)
* Mastura (313681)
* Ummi Nurshamila (314038)

## Core Features (Version 1 - D3)
1. Role-Based Authentication: Secure Login and Logout for both Students and Lecturers.
2. Lecturer Module:
   * Dashboard overview displaying pending requests and upcoming consultations.
   * Create and manage consultation slots (Date, Start/End Time, Face-to-Face/Online mode, Location/Link).
   * Approve or Reject student consultation requests (automatically updates slot availability).
3. Student Module:
   * Dashboard overview displaying booking statuses and approved upcoming sessions.
   * Search and browse available consultation slots by lecturer.
   * Book consultations with discussion topics, double-booking prevention, and booking cancellation.

## Setup Instructions
1. Database Setup:
   * Start Apache and MySQL in XAMPP Control Panel.
   * Open http://localhost/phpmyadmin, go to the Import tab, and upload scbs_db.sql.
2. Server Setup:
   * Ensure JDK 17 and Apache Tomcat 10.1 are installed.
   * Copy contents of src/main/webapp/ into Tomcat/webapps/scbs/ and compile Java classes into WEB-INF/classes.
   * Start Tomcat server and access http://localhost:8080/scbs/.

## Default Test Accounts
* Lecturer: siti@lecturer.edu.my  | Password: 1234
            ahmad@lecturer.edu.my | Password: 1234
            sarah@lecturer.edu.my | Password: 1234
* Student: ali@student.edu.my     | Password: 1234
           natasya@student.edu.my | Password: 1234
           mastura@student.edu.my | Password: 1234
           ummi@student.edu.my    | Password: 1234
