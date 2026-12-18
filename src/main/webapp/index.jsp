<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SCBS - Login | UUM</title>
    <link rel="stylesheet" href="https://cloudflare.com">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
        body { display: flex; height: 100vh; background: #fff; overflow: hidden; }
        .left-panel {
            flex: 1;
            background: linear-gradient(rgba(10, 4, 84, 0.1), rgba(10, 4, 84, 0.25)), url('images/banner-uum.webp') center/cover no-repeat, #1e3a8a;
        }
        .right-panel {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            padding: 50px;
            background: #ffffff;
        }
        .logo-box { margin-bottom: 20px; text-align: center; }
        .logo-box img { height: 78px; width: auto; }
        .title { font-size: 56px; font-weight: 900; color: #000; letter-spacing: 2px; line-height: 1.1; margin-bottom: 8px; }
        .subtitle { font-size: 24px; font-weight: 700; color: #111; text-align: center; line-height: 1.3; margin-bottom: 14px; }
        .tagline { font-size: 15px; color: #333; font-weight: 600; margin-bottom: 28px; }
        .error-banner {
            background: #F4A8A8; color: #7F1D1D; padding: 12px 18px; border-radius: 8px;
            width: 100%; max-width: 400px; font-size: 14px; margin-bottom: 18px; font-weight: 600;
        }
        form { width: 100%; max-width: 400px; }
        .input-group {
            display: flex; align-items: center; background: #E5E7EB; border-radius: 8px;
            padding: 13px 16px; margin-bottom: 16px;
        }
        .input-group i { color: #4B5563; margin-right: 12px; width: 18px; font-size: 16px; }
        .input-group input, .input-group select {
            border: none; background: transparent; outline: none; width: 100%; font-size: 16px; color: #111;
        }
        .btn-login {
            width: 100%; background: #3B4998; color: white; border: none; padding: 14px;
            border-radius: 28px; font-size: 17px; font-weight: bold; cursor: pointer; margin-top: 10px;
            transition: 0.2s;
        }
        .btn-login:hover { background: #0A0454; }
    </style>
</head>
<body>
    <div class="left-panel"></div>
    <div class="right-panel">
        <div class="logo-box">
            <img src="images/uum-logo.jpg" alt="UUM Logo">
        </div>
        <div class="title">SCBS</div>
        <div class="subtitle">Student Consultation<br>Booking System</div>
        <div class="tagline">Book &bull; Manage &bull; Consult</div>

        <% if (request.getParameter("error") != null) { %>
            <div class="error-banner">Invalid email address or password.<br>Please try again</div>
        <% } %>

        <form action="login" method="post">
            <div class="input-group">
                <i class="fa-solid fa-user-tag"></i>
                <select name="role">
                    <option value="student">Student</option>
                    <option value="lecturer">Lecturer</option>
                </select>
            </div>
            <div class="input-group">
                <i class="fa-regular fa-envelope"></i>
                <input type="email" name="email" placeholder="Email Address" required>
            </div>
            <div class="input-group">
                <i class="fa-solid fa-lock"></i>
                <input type="password" name="password" placeholder="Password" required>
            </div>
            <button type="submit" class="btn-login">Login</button>
        </form>
    </div>
</body>
</html>
