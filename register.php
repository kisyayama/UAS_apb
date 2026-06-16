<?php
header("Content-Type: application/json");
include 'koneksi.php';

$name     = $_POST['name'] ?? '';
$email    = $_POST['email'] ?? '';
$password = $_POST['password'] ?? ''; // Catatan: Sebaiknya gunakan password_hash di produksi

if (empty($name) || empty($email) || empty($password)) {
    echo json_encode(["status" => "error", "message" => "Semua field harus diisi"]);
    exit;
}

// Cek apakah email sudah terdaftar
$check = $conn->query("SELECT id FROM users WHERE email = '$email'");
if ($check->num_rows > 0) {
    echo json_encode(["status" => "error", "message" => "Email sudah terdaftar"]);
} else {
    $query = "INSERT INTO users (name, email, password) VALUES ('$name', '$email', '$password')";
    if ($conn->query($query)) {
        echo json_encode(["status" => "success", "message" => "Registrasi berhasil"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menyimpan data"]);
    }
}
?>