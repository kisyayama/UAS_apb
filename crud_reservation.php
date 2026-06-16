<?php
header("Content-Type: application/json");
include 'koneksi.php';

$action = $_GET['action'] ?? '';

// 1. CREATE RESERVASI
if ($action == 'create') {
    $user_id         = $_POST['user_id'];
    $restaurant_name = $_POST['restaurant_name'];
    $date_booked     = $_POST['date_booked'];
    $time_booked     = $_POST['time_booked'];
    $guests          = $_POST['guests'];

    $query = "INSERT INTO reservations (user_id, restaurant_name, date_booked, time_booked, guests) 
              VALUES ('$user_id', '$restaurant_name', '$date_booked', '$time_booked', '$guests')";
    
    if ($conn->query($query)) {
        echo json_encode(["status" => "success", "message" => "Reservasi berhasil dibuat"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal membuat reservasi"]);
    }
}

// 2. READ RESERVASI (Berdasarkan User ID)
else if ($action == 'read') {
    $user_id = $_GET['user_id'];
    $query   = "SELECT * FROM reservations WHERE user_id = '$user_id' ORDER BY id DESC";
    $result  = $conn->query($query);
    
    $data = [];
    while ($row = $result->fetch_assoc()) {
        $data[] = $row;
    }
    echo json_encode(["status" => "success", "data" => $data]);
}

// 3. DELETE/CANCEL RESERVASI
else if ($action == 'delete') {
    $id = $_POST['id'];
    $query = "DELETE FROM reservations WHERE id = '$id'";
    
    if ($conn->query($query)) {
        echo json_encode(["status" => "success", "message" => "Reservasi berhasil dibatalkan"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal membatalkan reservasi"]);
    }
}
?>