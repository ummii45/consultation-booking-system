<%@ page import="java.sql.*, com.scbs.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String studentId = (String) session.getAttribute("userId");
    String studentName = (String) session.getAttribute("userName");
    if (studentId == null) { response.sendRedirect("index.jsp"); return; }

    String tab = request.getParameter("tab") != null ? request.getParameter("tab") : "home";
    String bookSlotId = request.getParameter("bookSlotId");
    String submittedSlotId = request.getParameter("submittedSlotId");
    String searchQuery = request.getParameter("q") != null ? request.getParameter("q").trim() : "";
    boolean doubleBookingError = false;

    if ("book".equals(request.getParameter("action"))) {
        int sId = Integer.parseInt(request.getParameter("slot_id"));
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement chk = conn.prepareStatement("SELECT COUNT(*) FROM bookings WHERE slot_id = ? AND booking_status IN ('Pending', 'Approved', 'Completed')");
            chk.setInt(1, sId);
            ResultSet rsChk = chk.executeQuery();
            if (rsChk.next() && rsChk.getInt(1) > 0) {
                doubleBookingError = true;
                tab = "slots";
            } else {
                PreparedStatement ps = conn.prepareStatement("INSERT INTO bookings (slot_id, student_id, topic) VALUES (?, ?, ?)");
                ps.setInt(1, sId);
                ps.setString(2, studentId);
                ps.setString(3, request.getParameter("topic"));
                ps.executeUpdate();
                response.sendRedirect("student_dashboard.jsp?submittedSlotId=" + sId);
                return;
            }
        }
    }
    if ("cancel".equals(request.getParameter("action"))) {
        int bId = Integer.parseInt(request.getParameter("booking_id"));
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement psSlot = conn.prepareStatement(
                "UPDATE consultationSlot SET status = 'Available' WHERE slot_id = (SELECT slot_id FROM bookings WHERE booking_id = ?)");
            psSlot.setInt(1, bId);
            psSlot.executeUpdate();

            PreparedStatement ps = conn.prepareStatement("DELETE FROM bookings WHERE booking_id = ?");
            ps.setInt(1, bId);
            ps.executeUpdate();
            tab = "bookings";
        }
    }

    int pendingCount = 0, approvedCount = 0, completedCount = 0;
    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement ps = conn.prepareStatement("SELECT booking_status, COUNT(*) FROM bookings WHERE student_id = ? GROUP BY booking_status");
        ps.setString(1, studentId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            if ("Pending".equalsIgnoreCase(rs.getString(1))) pendingCount = rs.getInt(2);
            if ("Approved".equalsIgnoreCase(rs.getString(1))) approvedCount = rs.getInt(2);
            if ("Completed".equalsIgnoreCase(rs.getString(1))) completedCount = rs.getInt(2);
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Dashboard - UUM SCBS</title>
    <link rel="stylesheet" href="https://cloudflare.com">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', sans-serif; }
        body { display: flex; min-height: 100vh; background: #0A0454; font-size: 15px; }
        .sidebar { width: 250px; background: #E5E7EB; padding: 25px 15px; display: flex; flex-direction: column; }
        .brand { margin-bottom: 35px; padding-left: 10px; }
        .brand img { height: 52px; width: auto; }
        .nav-item {
            display: flex; align-items: center; gap: 12px; padding: 13px 16px; color: #111;
            text-decoration: none; border-radius: 22px; font-weight: 600; font-size: 15px; margin-bottom: 8px;
        }
        .nav-item.active { background: #A5A6F6; color: #0A0454; }
        .nav-item:hover { background: #D1D5DB; }
        .main { flex: 1; padding: 32px; color: white; }
        .banner {
            background: linear-gradient(to right, rgba(255,255,255,0.92), rgba(255,255,255,0.35)), url('images/banner-uum.webp') center/cover no-repeat;
            color: #000; padding: 28px 30px; border-radius: 8px; margin-bottom: 25px;
        }
        .banner h2 { font-size: 26px; }
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 25px; }
        .stat-card { background: #D1D5DB; color: #111; padding: 20px; border-radius: 10px; text-align: center; }
        .stat-num { font-size: 32px; font-weight: 800; display: flex; justify-content: center; align-items: center; gap: 10px; }
        .stat-label { font-size: 13px; font-weight: 600; color: #333; margin-top: 6px; }
        .section-bar { background: #D1D5DB; color: #111; padding: 12px 18px; border-radius: 6px; font-weight: bold; font-size: 16px; margin-bottom: 15px; }
        .upcoming-card {
            background: #D1D5DB; color: #111; border-radius: 8px; padding: 16px 22px;
            display: flex; align-items: center; gap: 20px; margin-bottom: 12px;
        }
        .date-badge {
            background: #A5A6F6; color: #0A0454; padding: 12px 16px; border-radius: 8px;
            text-align: center; font-weight: 800; min-width: 90px; line-height: 1.3;
        }
        .search-bar { display: flex; gap: 12px; margin-bottom: 20px; }
        .search-input-wrap {
            flex: 1; background: #E5E7EB; border-radius: 10px; padding: 12px 18px;
            display: flex; align-items: center; gap: 12px;
        }
        .search-input-wrap input { border: none; background: transparent; outline: none; width: 100%; font-size: 16px; color: #111; }
        .filter-btn { background: #E5E7EB; color: #111; border: none; border-radius: 10px; padding: 0 18px; font-size: 18px; cursor: pointer; }
        .slot-card {
            background: #D1D5DB; color: #111; border-radius: 12px; padding: 18px 24px;
            display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;
        }
        .slot-info { display: flex; align-items: center; gap: 18px; }
        .avatar { width: 64px; height: 64px; border-radius: 50%; overflow: hidden; border: 2px solid #0A0454; flex-shrink: 0; }
        .avatar img { width: 100%; height: 100%; object-fit: cover; }
        .badge-avail { background: #86EFAC; color: #14532D; padding: 6px 16px; border-radius: 15px; font-size: 13px; font-weight: bold; display: inline-block; margin-bottom: 8px; }
        .btn-dark { background: #0A0454; color: white; border: none; padding: 9px 20px; border-radius: 8px; cursor: pointer; font-weight: bold; text-decoration: none; font-size: 14px; display: inline-block; }
        .booking-row { display: flex; align-items: center; justify-content: space-between; padding: 18px 0; border-bottom: 1px solid rgba(255,255,255,0.18); }
        .badge-pending { background: #F59E0B; color: #000; padding: 6px 18px; border-radius: 6px; font-weight: bold; font-size: 13px; }
        .badge-approved { background: #22C55E; color: #000; padding: 6px 18px; border-radius: 6px; font-weight: bold; font-size: 13px; }
        .badge-completed { background: #A5A6F6; color: #0A0454; padding: 6px 18px; border-radius: 6px; font-weight: bold; font-size: 13px; }
        .badge-rejected { background: #9CA3AF; color: #111; padding: 6px 18px; border-radius: 6px; font-weight: bold; font-size: 13px; }
        .btn-cancel { background: #EF4444; color: white; border: none; padding: 6px 18px; border-radius: 6px; font-weight: bold; cursor: pointer; font-size: 13px; }
1`
        .book-wrap { max-width: 850px; margin: 0 auto; width: 100%; }
        .profile-header {
            background: #E5E7EB; color: #111; padding: 20px 25px; border-radius: 10px;
            display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;
        }
        .prof-left { display: flex; align-items: center; gap: 16px; }
        .prof-left img { width: 70px; height: 70px; border-radius: 50%; object-fit: cover; border: 2px solid #0A0454; }
        .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 15px; }
        .info-card { background: #E5E7EB; color: #111; padding: 16px 20px; border-radius: 10px; display: flex; align-items: center; gap: 15px; }
        .topic-card { background: #E5E7EB; color: #111; padding: 16px 20px; border-radius: 10px; display: flex; align-items: center; gap: 15px; margin-bottom: 20px; }
        .topic-card input { width: 100%; padding: 10px; border-radius: 6px; border: 1px solid #9CA3AF; margin-top: 6px; background: #D1D5DB; font-size: 15px; }
        .btn-full-blue { display: block; text-align: center; width: 100%; background: #3B4998; color: white; border: none; padding: 13px; border-radius: 25px; font-weight: bold; font-size: 16px; cursor: pointer; margin-bottom: 10px; text-decoration: none; }
        .btn-full-white { display: block; text-align: center; width: 100%; background: #E5E7EB; color: #111; padding: 13px; border-radius: 25px; font-weight: bold; font-size: 16px; text-decoration: none; }

        .unsuccessful-card {
            background: #FDE8E8; color: #111; border-radius: 14px; padding: 24px 28px; margin-top: 25px;
            display: flex; align-items: flex-start; gap: 20px; position: relative; box-shadow: 0 6px 20px rgba(0,0,0,0.4);
        }
        .unsuccessful-icon {
            width: 52px; height: 52px; border-radius: 50%; background: #EF4444; color: white;
            display: flex; align-items: center; justify-content: center; font-size: 26px; flex-shrink: 0;
        }
        .btn-find-another {
            display: block; width: 100%; background: #0A0454; color: white; text-align: center;
            padding: 12px; border-radius: 25px; font-weight: bold; text-decoration: none; margin-top: 16px; font-size: 15px;
        }

        .submitted-box { background: #E5E7EB; color: #111; border-radius: 12px; padding: 30px; }
        .submitted-status { text-align: center; margin: 25px 0; }
        .pill-pending { background: #FEF08A; color: #854D0E; padding: 6px 24px; border-radius: 20px; font-weight: bold; font-size: 15px; display: inline-block; margin-top: 10px; border: 1px solid #EAB308; }
        .submitted-bottom { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; align-items: center; margin-top: 25px; }
        .detail-box { background: #F3F4F6; padding: 18px; border-radius: 10px; border: 1px solid #D1D5DB; line-height: 1.9; font-size: 15px; }
        .note-bar { background: #818CF8; color: white; padding: 12px 15px; border-radius: 8px; font-size: 13px; display: flex; align-items: center; gap: 10px; margin-top: 12px; }
    </style>
</head>
<body>
    <% if (!"slots".equals(tab) && bookSlotId == null && submittedSlotId == null) { %>
    <div class="sidebar">
        <div class="brand"><img src="images/uum-logo.jpg" alt="UUM Logo"></div>
        <a href="?tab=home" class="nav-item <%= "home".equals(tab) ? "active" : "" %>"><i class="fa-solid fa-house"></i> Home Dashboard</a>
        <a href="?tab=slots" class="nav-item <%= "slots".equals(tab) ? "active" : "" %>"><i class="fa-regular fa-calendar-check"></i> View Available Slots</a>
        <a href="?tab=bookings" class="nav-item <%= "bookings".equals(tab) ? "active" : "" %>"><i class="fa-solid fa-book"></i> Bookings</a>
        <a href="index.jsp" class="nav-item" style="margin-top: auto;"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
    </div>
    <% } %>

    <div class="main">
        <% if (submittedSlotId != null) {
            try (Connection conn = DBConnection.getConnection()) {
                PreparedStatement ps = conn.prepareStatement("SELECT c.*, l.name FROM consultationSlot c JOIN lecturer l ON c.lecturer_id = l.lecturer_id WHERE c.slot_id = ?");
                ps.setInt(1, Integer.parseInt(submittedSlotId));
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
        %>
            <div class="book-wrap">
                <h2 style="margin-bottom: 20px;"><a href="?tab=slots" style="color:white; text-decoration:none; margin-right:10px;">&larr;</a> Book Consultations</h2>
                <div class="submitted-box">
                    <div class="profile-header" style="background:white; box-shadow:0 2px 8px rgba(0,0,0,0.1);">
                        <div class="prof-left">
                            <img src="images/lecturer.webp" alt="Lecturer">
                            <div><h3><%= rs.getString("name") %></h3><small style="color:#4B5563;">Senior Lecturer</small></div>
                        </div>
                        <img src="images/uum-logo.jpg" style="height:48px;">
                    </div>
                    <div class="submitted-status">
                        <h2 style="color:#0A0454;"><i class="fa-solid fa-circle-check" style="color:#22C55E;"></i> Booking Submitted</h2>
                        <div class="pill-pending">Pending Approval</div>
                    </div>
                    <div class="submitted-bottom">
                        <div>
                            <div class="detail-box">
                                <div><i class="fa-regular fa-calendar"></i> <b>Date:</b> <%= rs.getString("slot_date") %></div>
                                <div><i class="fa-regular fa-clock"></i> <b>Time:</b> <%= rs.getString("start_time") %> - <%= rs.getString("end_time") %></div>
                                <div><i class="fa-solid fa-tag"></i> <b>Type:</b> <%= rs.getString("mode") %></div>
                                <div><i class="fa-solid fa-location-dot"></i> <b>Location:</b> <%= rs.getString("location_or_link") %></div>
                            </div>
                            <div class="note-bar">
                                <i class="fa-solid fa-circle-info" style="font-size:18px;"></i>
                                <span>You will receive a confirmation once your booking is approved</span>
                            </div>
                        </div>
                        <div>
                            <a href="?tab=bookings" class="btn-full-blue">View My Bookings</a>
                            <a href="?tab=home" class="btn-full-white" style="background:white; border:1px solid #9CA3AF;">Back to Home</a>
                        </div>
                    </div>
                </div>
            </div>

        <% } } } else if (bookSlotId != null) {
            boolean isTaken = false;
            try (Connection connChk = DBConnection.getConnection()) {
                PreparedStatement psChk = connChk.prepareStatement("SELECT COUNT(*) FROM bookings WHERE slot_id = ? AND booking_status IN ('Pending', 'Approved', 'Completed')");
                psChk.setInt(1, Integer.parseInt(bookSlotId));
                ResultSet rsChk = psChk.executeQuery();
                if (rsChk.next() && rsChk.getInt(1) > 0) { isTaken = true; }
            }
            if (isTaken) {
                response.sendRedirect("student_dashboard.jsp?tab=slots&slotUnavailable=1");
                return;
            }
            try (Connection conn = DBConnection.getConnection()) {
                PreparedStatement ps = conn.prepareStatement("SELECT c.*, l.name FROM consultationSlot c JOIN lecturer l ON c.lecturer_id = l.lecturer_id WHERE c.slot_id = ?");
                ps.setInt(1, Integer.parseInt(bookSlotId));
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
        %>
            <div class="book-wrap">
                <h2 style="margin-bottom: 20px;"><a href="?tab=slots" style="color:white; text-decoration:none; margin-right:10px;">&larr;</a> Book Consultations</h2>
                <div class="profile-header">
                    <div class="prof-left">
                        <img src="images/lecturer.webp" alt="Lecturer">
                        <div><h3><%= rs.getString("name") %></h3><small style="color:#4B5563;">Senior Lecturer</small></div>
                    </div>
                    <img src="images/uum-logo.jpg" style="height:48px;">
                </div>
                <div class="info-grid">
                    <div class="info-card"><i class="fa-regular fa-calendar" style="font-size:24px;"></i><div><b>Date</b><br><span><%= rs.getString("slot_date") %></span></div></div>
                    <div class="info-card"><i class="fa-solid fa-tag" style="font-size:24px;"></i><div><b>Consultation Type</b><br><span><%= rs.getString("mode") %></span></div></div>
                    <div class="info-card"><i class="fa-regular fa-clock" style="font-size:24px;"></i><div><b>Time</b><br><span><%= rs.getString("start_time") %> - <%= rs.getString("end_time") %></span></div></div>
                    <div class="info-card"><i class="fa-solid fa-location-dot" style="font-size:24px;"></i><div><b>Location</b><br><span><%= rs.getString("location_or_link") %></span></div></div>
                </div>
                <form method="post">
                    <input type="hidden" name="action" value="book">
                    <input type="hidden" name="slot_id" value="<%= bookSlotId %>">
                    <div class="topic-card">
                        <i class="fa-regular fa-comment-dots" style="font-size:24px;"></i>
                        <div style="width:100%;"><b>Discussion Topic</b><input type="text" name="topic" placeholder="Add discussion topic" required></div>
                    </div>
                    <button type="submit" class="btn-full-blue">Submit Booking</button>
                    <a href="?tab=slots" class="btn-full-white">Cancel</a>
                </form>
            </div>

        <% } } } else if ("home".equals(tab)) { %>
            <div class="banner">
                <h2>Welcome, <%= studentName %>!</h2>
                <p style="font-size: 14px; color: #333;">Manage your academic consultation bookings</p>
            </div>
            <div class="stats-grid">
                <div class="stat-card"><div class="stat-num"><i class="fa-regular fa-hourglass-half"></i> <%= pendingCount %></div><div class="stat-label">Pending Request</div></div>
                <div class="stat-card"><div class="stat-num"><i class="fa-regular fa-circle-check"></i> <%= approvedCount %></div><div class="stat-label">Approved Booking</div></div>
                <div class="stat-card"><div class="stat-num"><i class="fa-solid fa-check-double"></i> <%= completedCount %></div><div class="stat-label">Completed</div></div>
                <div class="stat-card"><div class="stat-num"><i class="fa-regular fa-calendar"></i> <%= approvedCount %></div><div class="stat-label">Upcoming</div></div>
            </div>
            <div class="section-bar">Upcoming Consultation</div>
            <%
                try (Connection conn = DBConnection.getConnection()) {
                    String sql = "SELECT l.name, c.slot_date, c.start_time, c.end_time, c.mode, c.location_or_link FROM bookings b JOIN consultationSlot c ON b.slot_id = c.slot_id JOIN lecturer l ON c.lecturer_id = l.lecturer_id WHERE b.student_id = ? AND b.booking_status = 'Approved'";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setString(1, studentId);
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
            %>
            <div class="upcoming-card">
                <div class="date-badge"><%= rs.getString("slot_date") %></div>
                <div>
                    <b style="font-size:17px;"><%= rs.getString("name") %></b><br>
                    <span><i class="fa-regular fa-clock"></i> <%= rs.getString("start_time") %> - <%= rs.getString("end_time") %></span><br>
                    <span><i class="fa-solid fa-location-dot"></i> <%= rs.getString("mode") %> &bull; <%= rs.getString("location_or_link") %></span>
                </div>
            </div>
            <% } } %>

        <% } else if ("slots".equals(tab)) { %>
            <div class="book-wrap">
                <h2 style="margin-bottom: 18px; font-size: 26px;"><a href="?tab=home" style="color:white; text-decoration:none; margin-right:12px;">&larr;</a> Book Consultations</h2>
                <form method="get" class="search-bar">
                    <input type="hidden" name="tab" value="slots">
                    <div class="search-input-wrap">
                        <i class="fa-solid fa-magnifying-glass" style="color:#4B5563; font-size:18px;"></i>
                        <input type="text" name="q" value="<%= searchQuery %>" placeholder="Search by lecturer...">
                    </div>
                    <button type="submit" class="filter-btn"><i class="fa-solid fa-filter"></i></button>
                </form>

                <%
                    try (Connection conn = DBConnection.getConnection()) {
                        String sql = "SELECT c.*, l.name FROM consultationSlot c JOIN lecturer l ON c.lecturer_id = l.lecturer_id WHERE l.name LIKE ?";
                        PreparedStatement ps = conn.prepareStatement(sql);
                        ps.setString(1, "%" + searchQuery + "%");
                        ResultSet rs = ps.executeQuery();
                        while (rs.next()) {
                %>
                <div class="slot-card">
                    <div class="slot-info">
                        <div class="avatar"><img src="images/lecturer.webp" alt="Lecturer"></div>
                        <div>
                            <b style="font-size:18px;"><%= rs.getString("name") %></b><br>
                            <span style="font-size:14px;"><%= rs.getString("slot_date") %></span><br>
                            <span style="font-size:14px;"><%= rs.getString("start_time") %> - <%= rs.getString("end_time") %></span><br>
                            <span style="font-size:14px;"><i class="fa-solid fa-location-dot"></i> <%= rs.getString("mode") %> &bull; <%= rs.getString("location_or_link") %></span>
                        </div>
                    </div>
                    <div style="text-align:right;">
                        <% if ("Available".equalsIgnoreCase(rs.getString("status"))) { %>
                            <div class="badge-avail"><i class="fa-solid fa-circle-check"></i> Available</div><br>
                            <a href="?tab=slots&bookSlotId=<%= rs.getInt("slot_id") %>" class="btn-dark">Book Now</a>
                        <% } else { %>
                            <div style="background:#FCA5A5; color:#7F1D1D; padding:6px 16px; border-radius:15px; font-size:13px; font-weight:bold; display:inline-block; margin-bottom:8px;"><i class="fa-solid fa-circle-xmark"></i> Booked</div><br>
                            <a href="?tab=slots&slotUnavailable=1" class="btn-dark" style="background:#6B7280;">Book Now</a>
                        <% } %>
                    </div>
                </div>
                <% } } %>

                <% if (doubleBookingError || request.getParameter("slotUnavailable") != null) { %>
                <div class="unsuccessful-card">
                    <div class="unsuccessful-icon"><i class="fa-solid fa-exclamation"></i></div>
                    <div style="flex:1;">
                        <h3 style="font-size:19px; margin-bottom:6px;">Booking Unsuccessful</h3>
                        <p style="font-size:14px; color:#374151; line-height:1.4;">This consultation slot is no longer available.<br>Another student has already booked this lecturer and time slot.</p>
                        <a href="?tab=slots" class="btn-find-another">OK, Find Another Slot</a>
                    </div>
                    <a href="?tab=slots" style="color:#111; text-decoration:none; font-size:20px; font-weight:bold;">&times;</a>
                </div>
                <% } %>
            </div>

        <% } else if ("bookings".equals(tab)) { %>
            <h2 style="margin-bottom: 20px; font-size: 26px;"><i class="fa-solid fa-bars"></i> My Bookings</h2>
            <%
                try (Connection conn = DBConnection.getConnection()) {
                    String sql = "SELECT b.booking_id, l.name, c.slot_date, c.start_time, c.mode, c.location_or_link, b.booking_status FROM bookings b JOIN consultationSlot c ON b.slot_id = c.slot_id JOIN lecturer l ON c.lecturer_id = l.lecturer_id WHERE b.student_id = ?";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setString(1, studentId);
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
                        String st = rs.getString("booking_status");
                        String badgeClass = "badge-pending";
                        if ("Approved".equalsIgnoreCase(st)) badgeClass = "badge-approved";
                        else if ("Completed".equalsIgnoreCase(st)) badgeClass = "badge-completed";
                        else if ("Rejected".equalsIgnoreCase(st)) badgeClass = "badge-rejected";
            %>
            <div class="booking-row">
                <div class="slot-info">
                    <div class="avatar"><img src="images/lecturer.webp" alt="Lecturer"></div>
                    <div>
                        <b style="font-size:18px;"><%= rs.getString("name") %></b><br>
                        <span style="font-size:14px;"><%= rs.getString("slot_date") %> &bull; <%= rs.getString("start_time") %></span><br>
                        <span style="font-size:14px;"><%= rs.getString("mode") %> &bull; <%= rs.getString("location_or_link") %></span>
                    </div>
                </div>
                <div style="display:flex; gap:12px; align-items:center;">
                    <span class="<%= badgeClass %>"><%= st %></span>
                    <% if (!"Completed".equalsIgnoreCase(st) && !"Rejected".equalsIgnoreCase(st)) { %>
                    <form method="post" style="display:inline;">
                        <input type="hidden" name="action" value="cancel">
                        <input type="hidden" name="booking_id" value="<%= rs.getInt("booking_id") %>">
                        <button type="submit" class="btn-cancel">Cancel</button>
                    </form>
                    <% } %>
                </div>
            </div>
            <% } } %>
        <% } %>
    </div>
</body>
</html>




