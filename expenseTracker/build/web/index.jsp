<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // If the user happens to have a session, show them a "Go to Dashboard" button instead of "Sign In"
    boolean isLoggedIn = false;
    HttpSession s = request.getSession(false);
    if (s != null && s.getAttribute("userId") != null) {
        isLoggedIn = true;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Take Control Of Your Finances</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/dashboard.css">
    <style>
        /* Landing Page Specific Overrides to preserve global CSS */
        body { display: block; overflow-y: auto; padding: 0; margin: 0; }
        .hero {
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            text-align: center; min-height: 90vh; padding: 0 24px; position: relative; z-index: 10;
        }
        .hero h1 { font-size: 64px; font-weight: 800; background: linear-gradient(135deg, #fff, #94a3b8); -webkit-background-clip: text; -webkit-text-fill-color: transparent; margin-bottom: 24px; letter-spacing: -1px; line-height: 1.1; }
        .hero p { font-size: 20px; color: var(--text-muted); max-width: 600px; margin-bottom: 40px; line-height: 1.6; }
        .hero .btn-primary {
            background: linear-gradient(135deg, var(--blue), var(--blue-dark));
            color: #fff; text-decoration: none; padding: 18px 40px; border-radius: 40px;
            font-size: 18px; font-weight: 600; box-shadow: 0 10px 30px rgba(59,130,246,0.5);
            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .hero .btn-primary:hover { transform: translateY(-4px) scale(1.05); box-shadow: 0 15px 40px rgba(59,130,246,0.7); }
        
        .navbar {
            display: flex; justify-content: space-between; align-items: center;
            padding: 24px 48px; background: rgba(15,23,42,0.8); backdrop-filter: blur(20px); -webkit-backdrop-filter: blur(20px);
            position: fixed; top: 0; left: 0; right: 0; z-index: 1000; border-bottom: 1px solid var(--border);
        }
        .nav-logo { display: flex; align-items: center; gap: 12px; text-decoration: none; }
        .nav-logo .app-icon { width: 40px; height: 40px; }
        .nav-logo .app-name { font-size: 20px; color: #fff; font-weight: 700; }
        
        .nav-links { display: flex; gap: 32px; align-items: center; }
        .nav-links a { color: var(--text-muted); text-decoration: none; font-weight: 500; font-size: 15px; transition: color 0.2s; }
        .nav-links a:hover { color: #fff; }
        .nav-links .btn-outline {
            border: 2px solid var(--blue); padding: 10px 24px; border-radius: 30px; color: var(--blue);
        }
        .nav-links .btn-outline:hover { background: var(--blue); color: #fff; }

        .section { padding: 100px 48px; position: relative; z-index: 10; }
        .section-title { text-align: center; font-size: 40px; font-weight: 700; color: #fff; margin-bottom: 60px; }
        
        .features-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 32px; max-width: 1200px; margin: 0 auto; }
        .feature-card { text-align: center; padding: 40px; background: rgba(0,0,0,0.2); border: 1px solid rgba(255,255,255,0.05); border-radius: 24px; transition: all 0.3s; }
        .feature-card:hover { transform: translateY(-10px); background: rgba(0,0,0,0.4); border-color: rgba(255,255,255,0.1); }
        .feature-card .material-icons { font-size: 48px; color: var(--blue); margin-bottom: 24px; display: inline-block; padding: 24px; background: rgba(59,130,246,0.1); border-radius: 50%; }
        .feature-card h3 { font-size: 22px; color: #fff; margin-bottom: 16px; }
        .feature-card p { color: var(--text-muted); line-height: 1.6; }

        .contact-wrap { max-width: 600px; margin: 0 auto; background: var(--card-bg); backdrop-filter: var(--glass-blur); border: 1px solid var(--border); padding: 48px; border-radius: 24px; box-shadow: var(--shadow); }
        .contact-wrap input, .contact-wrap textarea { width: 100%; padding: 16px; background: rgba(0,0,0,0.2); border: 1px solid var(--border); border-radius: 12px; color: #fff; font-family: 'Poppins', sans-serif; margin-bottom: 24px; font-size: 15px; outline: none; transition: border-color 0.3s; }
        .contact-wrap input:focus, .contact-wrap textarea:focus { border-color: var(--blue); background: rgba(0,0,0,0.4); }
        .contact-wrap textarea { min-height: 150px; resize: vertical; }

        footer { text-align: center; padding: 40px; border-top: 1px solid var(--border); color: var(--text-muted); font-size: 14px; margin-top: 50px; position: relative; z-index: 10; background: rgba(0,0,0,0.2); }
    </style>
</head>
<body>

    <!-- Animated Mesh Background inherited from global css via body:before -->
    <nav class="navbar">
        <a href="#" class="nav-logo">
            <div class="app-icon"><span class="material-icons">account_balance_wallet</span></div>
            <span class="app-name">Fast Budget</span>
        </a>
        <div class="nav-links">
            <a href="#features">Features</a>
            <a href="#contact">Contact</a>
            <% if (isLoggedIn) { %>
                <a href="<%= request.getContextPath() %>/dashboard" class="btn-outline">Go to Dashboard</a>
            <% } else { %>
                <a href="<%= request.getContextPath() %>/login.jsp" class="btn-outline">Sign In / Register</a>
            <% } %>
        </div>
    </nav>

    <header class="hero">
        <h1>Master Your Money<br>With Absolute Clarity.</h1>
        <p>Experience the ultimate professional glassmorphic dashboard designed to track budgets, slice expenses, and supercharge your savings effortlessly.</p>
        <% if (isLoggedIn) { %>
            <a href="<%= request.getContextPath() %>/dashboard" class="btn-primary">Access Dashboard</a>
        <% } else { %>
            <a href="<%= request.getContextPath() %>/login.jsp" class="btn-primary">Get Started For Free</a>
        <% } %>
    </header>

    <section id="features" class="section">
        <h2 class="section-title">Why Fast Budget?</h2>
        <div class="features-grid">
            <div class="feature-card">
                <span class="material-icons">pie_chart</span>
                <h3>Visual Budgets</h3>
                <p>Set limits and visualize your spending in real-time. Never overspend your hard-earned cash again.</p>
            </div>
            <div class="feature-card">
                <span class="material-icons">account_balance</span>
                <h3>Multiple Accounts</h3>
                <p>Manage credit cards, bank accounts, and wallets all from one highly-secure central dashboard.</p>
            </div>
            <div class="feature-card">
                <span class="material-icons">insights</span>
                <h3>Deep Analytics</h3>
                <p>Beautiful animated charts break down your income and expenses so you always know where your money goes.</p>
            </div>
        </div>
    </section>

    <section id="contact" class="section">
        <h2 class="section-title">Creators & Support</h2>
        <div class="features-grid" style="max-width: 1000px;">
            
            <!-- Creators Box -->
            <div class="feature-card" style="padding: 40px 24px;">
                <span class="material-icons" style="color: #9c27b0; font-size: 36px; padding: 20px;">engineering</span>
                <h3>The Creators</h3>
                <p style="margin-bottom: 8px;"><strong>Bhavika Dhamecha</strong></p>
                <p><strong>Riya Illasariya</strong></p>
            </div>

            <!-- Email Box -->
            <div class="feature-card" style="padding: 40px 24px;">
                <span class="material-icons" style="color: var(--green); font-size: 36px; padding: 20px;">mail</span>
                <h3>Email Us</h3>
                <p style="margin-bottom: 8px;">bhavika@example.com</p>
                <p>riya@example.com</p>
            </div>

            <!-- Phone Box -->
            <div class="feature-card" style="padding: 40px 24px;">
                <span class="material-icons" style="color: var(--orange); font-size: 36px; padding: 20px;">phone</span>
                <h3>Call Us</h3>
                <p style="margin-bottom: 8px;">+91 98765 43210</p>
                <p>Mon - Fri, 9am - 6pm</p>
            </div>

        </div>
    </section>

    <footer>
        <p>&copy; 2026 Fast Budget Inc. All rights reserved. Designed for financial professionals.</p>
    </footer>

</body>
</html>
