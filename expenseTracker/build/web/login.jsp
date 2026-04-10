<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Sign In / Register</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <!-- Include Chart.js for the visual graph -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/dashboard.css">
    <style>
        body { margin: 0; overflow: hidden; min-height: 100vh; }

        .login-wrapper {
            display: flex; width: 100vw; height: 100vh;
        }

        /* ── Left Showcase Panel ────────────────────────────────── */
        .showcase-panel {
            flex: 1;
            background: linear-gradient(135deg, var(--bg-grad-1) 0%, var(--bg-grad-2) 100%);
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            position: relative; padding: 40px; overflow: hidden;
        }
        
        /* Animated Mesh Background inherited specifically for showcase */
        .showcase-panel::before, .showcase-panel::after {
            content: ''; position: absolute; width: 500px; height: 500px;
            border-radius: 50%; filter: blur(100px); opacity: 0.4; z-index: 0;
            animation: float 10s infinite ease-in-out alternate;
        }
        .showcase-panel::before { background: rgba(59, 130, 246, 0.4); top: -100px; left: -100px; }
        .showcase-panel::after { background: rgba(16, 185, 129, 0.3); bottom: -100px; right: -100px; animation-delay: 2s; }
        
        .showcase-content {
            position: relative; z-index: 10;
            display: flex; flex-direction: column; align-items: center; text-align: center;
        }

        .showcase-content h1 { font-size: 44px; font-weight: 700; color: #fff; margin-bottom: 16px; letter-spacing: -0.5px; }
        .showcase-content p { font-size: 16px; color: var(--text-muted); max-width: 400px; line-height: 1.6; }

        .hero-chart-card {
            background: rgba(30, 41, 59, 0.4); border: 1px solid var(--border);
            border-radius: 24px; padding: 32px; margin-top: 48px;
            backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px);
            box-shadow: 0 20px 50px rgba(0,0,0,0.4);
            width: 320px; animation: slideUp 0.8s cubic-bezier(0.16, 1, 0.3, 1);
        }
        
        .hero-chart-header { display: flex; justify-content: space-between; color: #fff; font-weight: 600; font-size: 14px; margin-bottom: 24px; }
        .chart-container { position: relative; width: 180px; height: 180px; margin: 0 auto; filter: drop-shadow(0 8px 16px rgba(0,0,0,0.3)); }
        
        .chart-legend { display: flex; justify-content: center; gap: 16px; margin-top: 24px; font-size: 12px; font-weight: 500; color: var(--text-muted); }
        .legend-item { display: flex; align-items: center; gap: 6px; }
        .legend-dot { width: 10px; height: 10px; border-radius: 50%; }

        /* ── Right Auth Panel ───────────────────────────────────── */
        .auth-panel {
            width: 550px;
            background: rgba(15, 23, 42, 0.85); /* Dark solid pane */
            backdrop-filter: blur(24px);
            border-left: 1px solid var(--border);
            display: flex; align-items: center; justify-content: center;
            z-index: 20; box-shadow: -10px 0 40px rgba(0,0,0,0.3);
        }

        .auth-container { width: 420px; perspective: 1000px; position: relative; }

        .auth-card {
            width: 100%;
            background: transparent; border: none; box-shadow: none; /* Strip standard card styles */
            padding: 0;
            transition: transform 0.6s cubic-bezier(0.4, 0, 0.2, 1);
            transform-style: preserve-3d; position: relative;
        }

        .auth-container.flipped .auth-card { transform: rotateY(180deg); }

        .front, .back { backface-visibility: hidden; width: 100%; display: flex; flex-direction: column; }
        .back { position: absolute; top: 0; left: 0; right: 0; transform: rotateY(180deg); }

        .logo { display: flex; align-items: center; gap: 16px; margin-bottom: 32px; justify-content: center; }
        .logo-icon { width: 44px; height: 44px; background: linear-gradient(135deg, var(--blue), var(--blue-dark)); border-radius: 12px; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 12px rgba(59,130,246,0.4); }
        .logo-icon .material-icons { color: #fff; font-size: 24px; }
        .logo-text { font-size: 24px; font-weight: 700; color: #f8fafc; letter-spacing: 0.5px; }

        h2 { font-size: 15px; color: var(--text-muted); text-align: center; margin-bottom: 28px; font-weight: 500; }

        .input-group { position: relative; margin-bottom: 20px; }
        .input-group label { display: block; font-size: 12px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 8px; }
        .input-group input, .input-group select { width: 100%; padding: 14px 16px 14px 48px; background: rgba(255,255,255,0.05); border: 1px solid var(--border); border-radius: 12px; font-size: 14px; color: #f8fafc; font-family: 'Poppins', sans-serif; transition: all 0.2s; outline: none; }
        .input-group select { padding-left: 16px; } 
        .input-group input:focus, .input-group select:focus { border-color: var(--blue); background: rgba(0,0,0,0.3); box-shadow: 0 0 0 3px rgba(59,130,246,0.2); }
        .input-group input::placeholder { color: rgba(255,255,255,0.3); }
        .input-group .material-icons { position: absolute; left: 16px; bottom: 14px; color: var(--text-muted); font-size: 20px; }
        .input-group select option { background: var(--bg-grad-2); color: var(--text); }

        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }

        .btn-auth {
            width: 100%; padding: 16px; background: linear-gradient(135deg, var(--blue), var(--blue-dark)); color: #fff; border: none; border-radius: 12px; font-size: 15px; font-weight: 600; font-family: 'Poppins', sans-serif; cursor: pointer; transition: all 0.2s; margin-top: 8px; box-shadow: 0 4px 12px rgba(59,130,246,0.3);
        }
        .btn-auth:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(59,130,246,0.5); }

        .error-msg, .success-msg { padding: 12px 16px; border-radius: 12px; font-size: 13px; margin-bottom: 24px; display: flex; align-items: center; gap: 12px; }
        .error-msg { background: rgba(239, 68, 68, 0.15); border: 1px solid rgba(239, 68, 68, 0.4); color: #fca5a5; }
        .success-msg { background: rgba(16, 185, 129, 0.15); border: 1px solid rgba(16, 185, 129, 0.4); color: #a7f3d0; }

        .toggle-link { margin-top: 28px; text-align: center; font-size: 14px; color: var(--text-muted); cursor: pointer; }
        .toggle-link strong { color: #60a5fa; font-weight: 600; transition: color 0.2s; }
        .toggle-link:hover strong { color: #3b82f6; text-decoration: underline; }

        .auth-container:not(.flipped) .back { pointer-events: none; opacity: 0; }
        .auth-container.flipped .front { pointer-events: none; opacity: 0; }
        .auth-container.flipped .back { pointer-events: auto; opacity: 1; transition: opacity 0.3s 0.2s; }

        @keyframes slideUp { from { opacity: 0; transform: translateY(40px); } to { opacity: 1; transform: translateY(0); } }
        
        @media (max-width: 1000px) {
            .showcase-panel { display: none; }
            .auth-panel { width: 100%; border-left: none; }
        }
    </style>
</head>
<body>

<div class="login-wrapper">

    <!-- LEFT SHOWCASE PANEL (Visible on wider screens) -->
    <div class="showcase-panel">
        <div class="showcase-content">
            <h1>Track Every Penny.</h1>
            <p>Join thousands of users who have optimized their finances with our stunning visual tracking tools.</p>
            
            <div class="hero-chart-card">
                <div class="hero-chart-header">
                    <span>Monthly Overview</span>
                    <span class="material-icons" style="color:var(--text-muted); cursor:pointer;">more_horiz</span>
                </div>
                <!-- Interactive Mock Pie Chart -->
                <div class="chart-container">
                    <canvas id="loginMockChart"></canvas>
                    <div style="position:absolute; top:50%; left:50%; transform:translate(-50%, -50%); font-weight:700; font-size:18px; color:#fff;">
                        $4,520
                    </div>
                </div>
                <div class="chart-legend">
                    <div class="legend-item"><span class="legend-dot" style="background:#10b981;"></span>Income</div>
                    <div class="legend-item"><span class="legend-dot" style="background:#ef4444;"></span>Expense</div>
                    <div class="legend-item"><span class="legend-dot" style="background:#3b82f6;"></span>Savings</div>
                </div>
            </div>
        </div>
    </div>

    <!-- RIGHT AUTHENTICATION PANEL -->
    <div class="auth-panel">
        <div class="auth-container <%= request.getAttribute("showRegister") != null ? "flipped" : "" %>" id="authContainer">
            <div class="auth-card">
                <!-- ================= FRONT: LOGIN ================= -->
                <div class="front">
                    <div class="logo">
                        <div class="logo-icon"><span class="material-icons">account_balance_wallet</span></div>
                        <span class="logo-text">Fast Budget</span>
                    </div>
                    <h2>Sign in to your account</h2>

                    <% if (request.getAttribute("error") != null && request.getAttribute("showRegister") == null) { %>
                    <div class="error-msg"><span class="material-icons" style="font-size:20px">error_outline</span><%= request.getAttribute("error") %></div>
                    <% } %>
                    
                    <% if (request.getAttribute("success") != null) { %>
                    <div class="success-msg"><span class="material-icons" style="font-size:20px">check_circle</span><%= request.getAttribute("success") %></div>
                    <% } %>

                    <form action="<%= request.getContextPath() %>/login" method="post">
                        <div class="input-group">
                            <label>Username</label>
                            <span class="material-icons">person</span>
                            <input type="text" name="username" placeholder="Enter your username" required autofocus>
                        </div>
                        <div class="input-group">
                            <label>Password</label>
                            <span class="material-icons">lock</span>
                            <input type="password" name="password" placeholder="Enter your password" required>
                        </div>
                        <button type="submit" class="btn-auth">Sign In</button>
                    </form>

                    <div class="toggle-link" onclick="flipCard()">
                        New to Fast Budget? <strong>Create an account</strong>
                    </div>
                </div>

                <!-- ================= BACK: REGISTER ================= -->
                <div class="back">
                    <div class="logo" style="margin-bottom: 20px;">
                        <div class="logo-icon"><span class="material-icons">account_balance_wallet</span></div>
                        <span class="logo-text">Register</span>
                    </div>
                    <h2 style="margin-bottom: 20px;">Join the financial revolution</h2>

                    <% if (request.getAttribute("error") != null && request.getAttribute("showRegister") != null) { %>
                    <div class="error-msg"><span class="material-icons" style="font-size:20px">error_outline</span><%= request.getAttribute("error") %></div>
                    <% } %>

                    <form action="<%= request.getContextPath() %>/register" method="post">
                        <div class="input-group">
                            <label>Full Name</label>
                            <span class="material-icons">badge</span>
                            <input type="text" name="fullName" placeholder="John Doe" required>
                        </div>
                        
                        <div class="form-row">
                            <div class="input-group">
                                <label>Username</label>
                                <span class="material-icons">person</span>
                                <input type="text" name="username" placeholder="johndoe" required>
                            </div>
                            <div class="input-group">
                                <label>Password</label>
                                <span class="material-icons">lock</span>
                                <input type="password" name="password" placeholder="••••••••" required>
                            </div>
                        </div>

                        <div class="input-group">
                            <label>Email Address</label>
                            <span class="material-icons">mail</span>
                            <input type="email" name="email" placeholder="john@example.com" required>
                        </div>

                        <div class="form-row">
                            <div class="input-group">
                                <label>Gender</label>
                                <select name="gender" required>
                                    <option value="">Select Gender</option>
                                    <option value="Male">Male</option>
                                    <option value="Female">Female</option>
                                    <option value="Other">Other</option>
                                </select>
                            </div>
                            <div class="input-group">
                                <label>Date of Birth</label>
                                <input type="date" name="dob" style="padding-left:16px;" required>
                            </div>
                        </div>

                        <button type="submit" class="btn-auth">Sign Up Free</button>
                    </form>

                    <div class="toggle-link" onclick="flipCard()">
                        Already have an account? <strong>Sign In</strong>
                    </div>
                </div>

            </div>
        </div>
    </div> <!-- /auth-panel -->

</div> <!-- /login-wrapper -->

<script>
    // 3D Flip Card Toggle
    function flipCard() {
        document.getElementById('authContainer').classList.toggle('flipped');
    }

    // Render the stunning Showcase Doughnut Chart
    document.addEventListener('DOMContentLoaded', function() {
        const ctx = document.getElementById('loginMockChart').getContext('2d');
        
        // Custom gradient for Income
        const gradIncome = ctx.createLinearGradient(0, 0, 0, 400);
        gradIncome.addColorStop(0, '#10b981');
        gradIncome.addColorStop(1, '#059669');
        
        // Custom gradient for Expense
        const gradExpense = ctx.createLinearGradient(0, 0, 0, 400);
        gradExpense.addColorStop(0, '#ef4444');
        gradExpense.addColorStop(1, '#dc2626');

        // Custom gradient for Savings
        const gradSavings = ctx.createLinearGradient(0, 0, 0, 400);
        gradSavings.addColorStop(0, '#3b82f6');
        gradSavings.addColorStop(1, '#2563eb');

        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: ['Income', 'Expense', 'Savings'],
                datasets: [{
                    data: [45, 35, 20],
                    backgroundColor: [gradIncome, gradExpense, gradSavings],
                    borderWidth: 0,
                    hoverOffset: 6
                }]
            },
            options: {
                responsive: true,
                cutout: '75%', // sleek thin doughnut
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        backgroundColor: 'rgba(15,23,42,0.9)',
                        titleFont: { family: 'Poppins', size: 13 },
                        bodyFont: { family: 'Poppins', size: 14, weight: 'bold' },
                        padding: 12,
                        cornerRadius: 8,
                        displayColors: false
                    }
                },
                animation: {
                    animateScale: true,
                    animateRotate: true,
                    duration: 2000,
                    easing: 'easeOutQuart'
                }
            }
        });
    });
</script>

</body>
</html>
