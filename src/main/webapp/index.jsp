<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>SCBS - Login</title>
    <style>
        body { font-family: Arial, sans-serif; display: flex; justify-content: center; margin-top: 80px; background: #f4f6f9; }
        .box { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); width: 320px; }
        input, select, button { width: 100%; padding: 10px; margin: 8px 0; box-sizing: border-box; }
        button { background: #0056b3; color: white; border: none; cursor: pointer; font-weight: bold; }
        .error { color: red; font-size: 14px; }
    </style>
</head>
<body>
    <div class="box">
        <h2>Student Consultation Booking</h2>
        <% if (request.getParameter("error") != null) { %>
            <p class="error">Email atau kata laluan salah!</p>
        <% } %>
        <form action="login" method="post">
            <label>Peranan (Role):</label>
            <select name="role">
                <option value="student">Student</option>
                <option value="lecturer">Lecturer</option>
            </select>
            <input type="email" name="email" placeholder="Email" required>
            <input type="password" name="password" placeholder="Password" required>
            <button type="submit">Log Masuk</button>
        </form>
    </div>
</body>
</html>
