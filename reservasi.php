<?php
include 'koneksi.php';

$user_id = $_POST['user_id'];
$restaurant_id = $_POST['restaurant_id']; // Pastikan ini ada di tabel
$date = $_POST['date'];
$time = $_POST['time'];
$guest_count = $_POST['guest_count'];
$customer_name = $_POST['customer_name'];
$customer_phone = $_POST['customer_phone'];

// Sesuaikan nama kolom dengan tabel di phpMyAdmin:
$sql = "INSERT INTO reservations (user_id, restaurant_name, date_booked, time_booked, guests, status) 
        VALUES ('$user_id', '$restaurant_id', '$date', '$time', '$guest_count', 'Menunggu Konfirmasi')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(["status" => "success", "message" => "Reservasi berhasil"]);
} else {
    echo json_encode(["status" => "error", "message" => $conn->error]);
}
?>