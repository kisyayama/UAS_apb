<?php
header("Content-Type: application/json");
include 'koneksi.php';

$email    = $_POST['email'] ?? '';
$password = $_POST['password'] ?? '';

if (empty($email) || empty($password)) {
    echo json_encode(["status" => "error", "message" => "Email dan password wajib diisi"]);
    exit;
}

$query = "SELECT * FROM users WHERE email = '$email' AND password = '$password'";
$result = $conn->query($query);

if ($result->num_rows > 0) {
    $user = $result->fetch_assoc();
    unset($user['password']); // Jangan kirim password kembali ke client
    echo json_encode([
        "status" => "success",
        "message" => "Login berhasil",
        "user" => $user
    ]);
} else {
    echo json_encode(["status" => "error", "message" => "Email atau password salah"]);
}
?>