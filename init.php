<?php
// ============================================================
//  init.php  —  Run once to initialize the database
//  Visit: https://your-app.railway.app/init.php
//  DELETE or rename this file after running it!
// ============================================================
require_once 'db.php';

header('Content-Type: text/html; charset=utf-8');

// Read and execute database.sql
$schema = file_get_contents(__DIR__ . '/database.sql');

// Split into individual statements
$statements = array_filter(
    array_map('trim', explode(';', $schema)),
    fn($s) => strlen($s) > 5 && !str_starts_with($s, '--')
);

$errors = [];
$ok = 0;

foreach ($statements as $sql) {
    try {
        $pdo->exec($sql);
        $ok++;
    } catch (PDOException $e) {
        // Ignore "already exists" errors
        if (strpos($e->getMessage(), 'already exists') === false &&
            strpos($e->getMessage(), 'Duplicate entry') === false &&
            strpos($e->getMessage(), 'Duplicate key') === false) {
            $errors[] = htmlspecialchars($e->getMessage()) . '<br><small>' . htmlspecialchars(substr($sql, 0, 200)) . '</small>';
        } else {
            $ok++;
        }
    }
}

echo '<!DOCTYPE html><html><head><title>Luna\'s POS - Database Setup</title><style>
    body { font-family: system-ui, monospace; padding: 30px; max-width: 900px; margin: 0 auto; background: #f4f6f9; }
    .card { background: white; border-radius: 16px; padding: 30px; box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    h2 { color: #2d3748; margin-top: 0; }
    .success { color: #38a169; background: #f0fff4; padding: 15px; border-radius: 12px; border-left: 4px solid #38a169; }
    .error { color: #e53e3e; background: #fff5f5; padding: 15px; border-radius: 12px; border-left: 4px solid #e53e3e; }
    .warning { color: #ed8936; background: #fffaf0; padding: 15px; border-radius: 12px; border-left: 4px solid #ed8936; }
    .btn { display: inline-block; background: #5a67d8; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px; margin-top: 20px; }
    .btn:hover { background: #434190; }
    code { background: #edf2f7; padding: 2px 6px; border-radius: 4px; }
    </style></head><body>
    <div class="card">';
echo '<h2>🍜 Luna\'s Ilonggo Legacy POS — Database Setup</h2>';

if (empty($errors)) {
    echo '<div class="success">✅ Database initialized successfully! ' . $ok . ' statements executed.</div>';
    echo '<div class="success" style="margin-top: 15px;">🔑 <strong>Default Login:</strong><br>';
    echo '📧 Email: <code>admin@lunas.com</code><br>';
    echo '🔒 Password: <code>password</code><br>';
    echo '👔 Role: Admin</div>';
    echo '<div class="warning" style="margin-top: 15px;">⚠️ <strong>IMPORTANT:</strong> Delete or rename <code>init.php</code> now for security!</div>';
    echo '<a href="login.html" class="btn">Go to Login →</a>';
} else {
    echo '<div class="error">⚠️ Completed with some issues (' . $ok . ' OK):</div><ul>';
    foreach ($errors as $e) {
        echo '<li style="margin-bottom: 10px; color: #e53e3e;">' . $e . '</li>';
    }
    echo '</ul>';
    echo '<div class="warning">Some tables may already exist. Your database might still work correctly.</div>';
    echo '<a href="login.html" class="btn">Try Login Anyway →</a>';
}

echo '</div></body></html>';