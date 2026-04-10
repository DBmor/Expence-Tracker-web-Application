<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Error</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family: 'Poppins', sans-serif;
            min-height: 100vh;
            background: #f0f2f5;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .error-card {
            background: #fff;
            border-radius: 16px;
            padding: 48px 40px;
            text-align: center;
            box-shadow: 0 4px 24px rgba(0,0,0,0.1);
            max-width: 460px;
        }
        .error-icon { color: #f44336; font-size: 64px !important; margin-bottom: 16px; }
        h1 { font-size: 22px; color: #1a1a2e; margin-bottom: 10px; }
        p  { font-size: 14px; color: #888; margin-bottom: 24px; }
        .error-detail {
            background: #fff8f8;
            border: 1px solid #ffcdd2;
            border-radius: 8px;
            padding: 12px 16px;
            font-size: 13px;
            color: #c62828;
            margin-bottom: 24px;
            text-align: left;
            word-break: break-word;
        }
        .btn-home {
            display: inline-block;
            padding: 12px 28px;
            background: #2f8bd6;
            color: #fff;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 15px;
        }
        .btn-home:hover { background: #1a73c8; }
    </style>
</head>
<body>
<div class="error-card">
    <span class="material-icons error-icon">error_outline</span>
    <h1>Something went wrong</h1>
    <p>An unexpected error occurred. Please try again.</p>

    <% if (request.getAttribute("error") != null) { %>
    <div class="error-detail"><%= request.getAttribute("error") %></div>
    <% } else if (exception != null) { %>
    <div class="error-detail"><%= exception.getMessage() %></div>
    <% } %>

    <a href="<%= request.getContextPath() %>/dashboard" class="btn-home">
        Go to Dashboard
    </a>
</div>
</body>
</html>
