<%@ page import="java.sql.*, com.scbs.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String lecturerId = (String) session.getAttribute("userId");
    String lecturerName = (String) session.getAttribute("userName");
    if (lecturerId == null) { response.sendRedirect("index.jsp"); return; }

    String tab = request.getParameter("tab") != null ? request.getParameter("tab") : "home";

    if ("addSlot".equals(request.getParameter("action"))) {
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO consultationSlot (lecturer_id, slot_date, start_time, end_time, mode, location_or_link) VALUES (?, ?, ?, ?, ?, ?)");
            ps.setString(1, lecturerId);
            ps.setString(2, request.getParameter("slot_date"));
            ps.setString(3, request.getParameter("start_time"));
            ps.setString(4, request.getParameter("end_time"));
            ps.setString(5, request.getParameter("mode"));
            ps.setString(6, request.getParameter("location_or_link"));
            ps.executeUpdate();
            tab = "slots";
        }
    }
    if ("updateStatus".equals(request.getParameter("action"))) {
        String newStatus = request.getParameter("status");
        int bId = Integer.parseInt(request.getParameter("booking_id"));
        try (Connection conn = DBConnection.getConnection()) {
            PreparedStatement ps = conn.prepareStatement("UPDATE bookings SET booking_status = ? WHERE booking_id = ?");
            ps.setString(1, newStatus);
            ps.setInt(2, bId);
            ps.executeUpdate();

            // Kekalkan status slot sebagai Booked jika Approved atau Completed; Available jika Rejected
            String slotState = ("Approved".equalsIgnoreCase(newStatus) || "Completed".equalsIgnoreCase(newStatus)) ? "Booked" : "Available";
            PreparedStatement psSlot = conn.prepareStatement(
                "UPDATE consultationSlot SET status = ? WHERE slot_id = (SELECT slot_id FROM bookings WHERE booking_id = ?)");
            psSlot.setString(1, slotState);
            psSlot.setInt(2, bId);
            psSlot.executeUpdate();

            tab = "requests";
        }
    }

    int pendingReq = 0, upcomingCount = 0, completedCount = 0;
    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement ps = conn.prepareStatement("SELECT b.booking_status, COUNT(*) FROM bookings b JOIN consultationSlot c ON b.slot_id = c.slot_id WHERE c.lecturer_id = ? GROUP BY b.booking_status");
        ps.setString(1, lecturerId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            if ("Pending".equalsIgnoreCase(rs.getString(1))) pendingReq = rs.getInt(2);
            if ("Approved".equalsIgnoreCase(rs.getString(1))) upcomingCount = rs.getInt(2);
            if ("Completed".equalsIgnoreCase(rs.getString(1))) completedCount = rs.getInt(2);
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Lecturer Dashboard - UUM SCBS</title>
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
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; margin-bottom: 25px; }
        .stat-card { background: #9CA3AF; color: #111; padding: 25px; border-radius: 10px; text-align: center; }
        .stat-num { font-size: 36px; font-weight: 800; }
        .section-bar { background: #D1D5DB; color: #111; padding: 12px 18px; border-radius: 6px; font-weight: bold; font-size: 16px; margin-bottom: 15px; }
        .upcoming-card {
            background: #D1D5DB; color: #111; border-radius: 8px; padding: 16px 22px;
            display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px;
        }
        .upcoming-left { display: flex; align-items: center; gap: 20px; }
        .date-badge {
            background: #A5A6F6; color: #0A0454; padding: 12px 16px; border-radius: 8px;
            text-align: center; font-weight: 800; min-width: 90px; line-height: 1.3;
        }
        .table-box { background: #E5E7EB; color: #111; border-radius: 10px; padding: 22px; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 14px; text-align: left; border-bottom: 1px solid #9CA3AF; font-size: 15px; }
        .btn-approve { background: #22C55E; color: black; border: none; padding: 7px 15px; border-radius: 6px; font-weight: bold; cursor: pointer; }
        .btn-reject { background: #EF4444; color: white; border: none; padding: 7px 15px; border-radius: 6px; font-weight: bold; cursor: pointer; }
        .btn-complete { background: #3B4998; color: white; border: none; padding: 7px 15px; border-radius: 6px; font-weight: bold; cursor: pointer; }
        .btn-create { background: #D1D5DB; color: #111; padding: 11px 24px; border-radius: 22px; text-decoration: none; font-weight: bold; display: inline-block; margin-bottom: 20px; font-size: 15px; }

        .create-wrap { max-width: 820px; margin: 0 auto; width: 100%; }
        .profile-header {
            background: #E5E7EB; color: #111; padding: 20px 25px; border-radius: 10px;
            display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;
        }
        .prof-left { display: flex; align-items: center; gap: 16px; }
        .prof-left img { width: 70px; height: 70px; border-radius: 50%; object-fit: cover; border: 2px solid #0A0454; }
        .create-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 22px; }
        .input-card {
            background: #E5E7EB; color: #111; padding: 16px 20px; border-radius: 10px;
            display: flex; align-items: center; gap: 15px;
        }
        .input-card i { font-size: 24px; color: #374151; width: 30px; text-align: center; }
        .input-card input, .input-card select {
            width: 100%; padding: 9px; border-radius: 6px; border: 1px solid #9CA3AF; margin-top: 6px; background: #D1D5DB; font-size: 15px;
        }
        .btn-full-blue { width: 100%; background: #3B4998; color: white; border: none; padding: 13px; border-radius: 25px; font-weight: bold; font-size: 16px; cursor: pointer; margin-bottom: 10px; }
        .btn-full-white { display: block; text-align: center; width: 100%; background: #E5E7EB; color: #111; padding: 13px; border-radius: 25px; font-weight: bold; font-size: 16px; text-decoration: none; }
    </style>
</head>
<body>
    <% if (!"create".equals(tab)) { %>
    <div class="sidebar">
        <div class="brand"><img src="images/uum-logo.jpg" alt="UUM Logo"></div>
        <a href="?tab=home" class="nav-item <%= "home".equals(tab) ? "active" : "" %>"><i class="fa-solid fa-house"></i> Home Dashboard</a>
        <a href="?tab=slots" class="nav-item <%= "slots".equals(tab) ? "active" : "" %>"><i class="fa-regular fa-calendar-plus"></i> Manage Slot</a>
        <a href="?tab=requests" class="nav-item <%= "requests".equals(tab) ? "active" : "" %>"><i class="fa-solid fa-list-check"></i> View Request</a>
        <a href="index.jsp" class="nav-item" style="margin-top: auto;"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>
    </div>
    <% } %>

    <div class="main">
        <% if ("create".equals(tab)) { %>
            <div class="create-wrap">
                <h2 style="margin-bottom: 20px;"><a href="?tab=slots" style="color:white; text-decoration:none; margin-right:10px;">&larr;</a> Create Slot</h2>
                <div class="profile-header">
                    <div class="prof-left">
                        <img src="images/lecturer.webp" alt="Lecturer">
                        <div><h3><%= lecturerName %></h3><small style="color:#4B5563;">Senior Lecturer</small></div>
                    </div>
                    <img src="images/uum-logo.jpg" style="height:48px;">
                </div>
                <form method="post">
                    <input type="hidden" name="action" value="addSlot">
                    <div class="create-grid">
                        <div class="input-card">
                            <i class="fa-regular fa-calendar"></i>
                            <div style="width:100%;"><b>Date</b><input type="date" name="slot_date" required></div>
                        </div>
                        <div class="input-card">
                            <i class="fa-solid fa-tag"></i>
                            <div style="width:100%;"><b>Consultation Type</b>
                                <select name="mode"><option>Face-To-Face</option><option>Online</option></select>
                            </div>
                        </div>
                        <div class="input-card">
                            <i class="fa-regular fa-clock"></i>
                            <div style="width:100%;"><b>Start & End Time</b>
                                <div style="display:flex; gap:6px;">
                                    <input type="time" name="start_time" required>
                                    <input type="time" name="end_time" required>
                                </div>
                            </div>
                        </div>
                        <div class="input-card">
                            <i class="fa-solid fa-location-dot"></i>
                            <div style="width:100%;"><b>Location / Meeting Link</b><input type="text" name="location_or_link" placeholder="Enter location/link" required></div>
                        </div>
                    </div>
                    <button type="submit" class="btn-full-blue">Create Slot</button>
                    <a href="?tab=slots" class="btn-full-white">Cancel</a>
                </form>
            </div>

        <% } else { %>
            <div class="banner">
                <h2>Welcome, <%= lecturerName %>!</h2>
                <p style="font-size: 14px; color: #333;">Manage your consultation schedule</p>
            </div>

            <% if ("home".equals(tab)) { %>
                <div class="stats-grid">
                    <div class="stat-card"><div class="stat-num"><i class="fa-regular fa-hourglass-half"></i> <%= pendingReq %></div><div>Pending Request</div></div><div class="stat-card"><div class="stat-num"><i class="fa-regular fa-circle-check"></i> <%= upcomingCount %></div><div>Approved Request</div></div>
                    <div class="stat-card"><div class="stat-num"><i class="fa-regular fa-calendar-check"></i> <%= upcomingCount %></div><div>Upcoming Consultation</div></div>
                    <div class="stat-card"><div class="stat-num"><i class="fa-solid fa-check-double"></i> <%= completedCount %></div><div>Completed Sessions</div></div>
                </div>
                <div class="section-bar">Upcoming Consultation</div>
                <%
                    try (Connection conn = DBConnection.getConnection()) {
                        String sql = "SELECT b.booking_id, s.name, c.slot_date, c.start_time, c.end_time, c.mode, c.location_or_link FROM bookings b JOIN student s ON b.student_id = s.student_id JOIN consultationSlot c ON b.slot_id = c.slot_id WHERE c.lecturer_id = ? AND b.booking_status = 'Approved'";
                        PreparedStatement ps = conn.prepareStatement(sql);
                        ps.setString(1, lecturerId);
                        ResultSet rs = ps.executeQuery();
                        while (rs.next()) {
                %>
                <div class="upcoming-card">
                    <div class="upcoming-left">
                        <div class="date-badge"><%= rs.getString("slot_date") %></div>
                        <div>
                            <b style="font-size:17px;"><%= rs.getString("name") %></b><br>
                            <span><i class="fa-regular fa-clock"></i> <%= rs.getString("start_time") %> - <%= rs.getString("end_time") %></span><br>
                            <span><i class="fa-solid fa-location-dot"></i> <%= rs.getString("mode") %> &bull; <%= rs.getString("location_or_link") %></span>
                        </div>
                    </div>
                    <form method="post">
                        <input type="hidden" name="action" value="updateStatus">
                        <input type="hidden" name="booking_id" value="<%= rs.getInt("booking_id") %>">
                        <button type="submit" name="status" value="Completed" class="btn-complete"><i class="fa-solid fa-check"></i> Mark as Completed</button>
                    </form>
                </div>
                <% } } %>

            <% } else if ("slots".equals(tab)) { %>
                <a href="?tab=create" class="btn-create">+ Create Slot</a>
                <div class="table-box">
                    <h3 style="margin-bottom:15px;"><i class="fa-solid fa-calendar-days"></i> My Consultation Slots</h3>
                    <table>
                        <tr><th>Date</th><th>Time</th><th>Consultation Type</th><th>Location / Meeting Link</th><th>Status</th></tr>
                        <%
                            try (Connection conn = DBConnection.getConnection()) {
                                PreparedStatement ps = conn.prepareStatement("SELECT * FROM consultationSlot WHERE lecturer_id = ?");
                                ps.setString(1, lecturerId);
                                ResultSet rs = ps.executeQuery();
                                while (rs.next()) {
                                    String st = rs.getString("status");
                        %>
                        <tr>
                            <td><%= rs.getString("slot_date") %></td>
                            <td><%= rs.getString("start_time") %> - <%= rs.getString("end_time") %></td>
                            <td><%= rs.getString("mode") %></td>
                            <td><%= rs.getString("location_or_link") %></td>
                            <td>
                                <% if ("Available".equalsIgnoreCase(st)) { %>
                                    <span style="background:#86EFAC; color:#14532D; padding:5px 12px; border-radius:12px; font-weight:bold; font-size:13px;">&#10003; Available</span>
                                <% } else { %>
                                    <span style="background:#93C5FD; color:#1E3A8A; padding:5px 12px; border-radius:12px; font-weight:bold; font-size:13px;">&#10003; Booked</span>
                                <% } %>
                            </td>
                        </tr>
                        <% } } %>
                    </table>
                </div>

            <% } else if ("requests".equals(tab)) { %>
                <h2 style="margin-bottom:20px;"><i class="fa-solid fa-bars"></i> Consultation Request</h2>
                <div class="table-box">
                    <table>
                        <tr><th>Student Name</th><th>Date / Time</th><th>Type</th><th>Topic</th><th>Status</th><th>Action</th></tr>
                        <%
                            try (Connection conn = DBConnection.getConnection()) {
                                String sql = "SELECT b.booking_id, s.name, c.slot_date, c.start_time, c.mode, b.topic, b.booking_status FROM bookings b JOIN student s ON b.student_id = s.student_id JOIN consultationSlot c ON b.slot_id = c.slot_id WHERE c.lecturer_id = ?";
                                PreparedStatement ps = conn.prepareStatement(sql);
                                ps.setString(1, lecturerId);
                                ResultSet rs = ps.executeQuery();
                                while (rs.next()) {
                                    String st = rs.getString("booking_status");
                        %>
                        <tr>
                            <td><%= rs.getString("name") %></td>
                            <td><%= rs.getString("slot_date") %> (<%= rs.getString("start_time") %>)</td>
                            <td><%= rs.getString("mode") %></td>
                            <td><%= rs.getString("topic") %></td>
                            <td><b><%= st %></b></td>
                            <td>
                                <% if ("Pending".equalsIgnoreCase(st)) { %>
                                    <form method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="updateStatus">
                                        <input type="hidden" name="booking_id" value="<%= rs.getInt("booking_id") %>">
                                        <button type="submit" name="status" value="Approved" class="btn-approve">Approve</button>
                                        <button type="submit" name="status" value="Rejected" class="btn-reject">Reject</button>
                                    </form>
                                <% } else if ("Approved".equalsIgnoreCase(st)) { %>
                                    <form method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="updateStatus">
                                        <input type="hidden" name="booking_id" value="<%= rs.getInt("booking_id") %>">
                                        <button type="submit" name="status" value="Completed" class="btn-complete">Mark as Completed</button>
                                    </form>
                                <% } else { %>
                                    <span style="color:#4B5563; font-size:13px;">No further action</span>
                                <% } %>
                            </td>
                        </tr>
                        <% } } %>
                    </table>
                </div>
            <% } %>
        <% } %>
    </div>
</body>
</html>

