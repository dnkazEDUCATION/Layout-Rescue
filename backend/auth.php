<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Accept");
header("Access-Control-Allow-Methods: POST, OPTIONS");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}
header("Content-Type: application/json; charset=UTF-8");
include_once 'db_connect.php';

$data = json_decode(file_get_contents("php://input"));

if (!isset($data->action)) {
    echo json_encode(array("status" => "error", "message" => "No action specified"));
    exit();
}

$action = $data->action;

function normalizeRoomCode($rawCode) {
    $code = strtoupper(trim($rawCode));
    if (preg_match('/^\d{4}$/', $code)) {
        $code = 'LR-' . $code;
    }
    return $code;
}

function ensureStartAtColumn($conn) {
    static $checked = false;
    if ($checked) return;
    $checked = true;
    try {
        $chk = $conn->query("SHOW COLUMNS FROM rooms LIKE 'start_at'");
        if ($chk && $chk->rowCount() === 0) {
            $conn->exec("ALTER TABLE rooms ADD COLUMN start_at BIGINT NULL DEFAULT NULL");
        }
    } catch (PDOException $e) {
        // Ignore if column already exists or cannot be altered
    }
}

function buildRoomState($conn, $roomCode, $message = "OK") {
    ensureStartAtColumn($conn);
    $stmtRoom = $conn->prepare("SELECT * FROM rooms WHERE room_code = ?");
    $stmtRoom->execute([$roomCode]);
    if ($stmtRoom->rowCount() === 0) {
        return array("status" => "error", "message" => "Room $roomCode tidak ditemukan!");
    }
    $room = $stmtRoom->fetch(PDO::FETCH_ASSOC);
    $hostUserId = (int)$room['host_user_id'];
    $nowMs = (int)round(microtime(true) * 1000);
    $startAtMs = isset($room['start_at']) && $room['start_at'] !== null ? (int)$room['start_at'] : null;
    $countdownMs = 0;
    if ($room['status'] === 'playing' && $startAtMs !== null && $startAtMs > $nowMs) {
        $countdownMs = $startAtMs - $nowMs;
    }

    $stmtPlayers = $conn->prepare("SELECT * FROM room_players WHERE room_code = ? ORDER BY joined_at ASC, id ASC");
    $stmtPlayers->execute([$roomCode]);
    $rows = $stmtPlayers->fetchAll(PDO::FETCH_ASSOC);

    $players = array();
    $redScore = 0;
    $blackScore = 0;
    $redCount = 0;
    $blackCount = 0;

    foreach ($rows as $row) {
        $uid = (int)$row['user_id'];
        $team = strtolower($row['team']) === 'black' ? 'black' : 'red';
        $score = (int)$row['score'];
        $isHost = ($uid === $hostUserId);

        if ($team === 'red') {
            $redCount++;
            $redScore += $score;
            $role = ($redCount === 1) ? 'Kapten Tim' : 'Anggota Tim';
        } else {
            $blackCount++;
            $blackScore += $score;
            $role = ($blackCount === 1) ? 'Kapten Tim' : 'Anggota Tim';
        }
        if ($isHost) {
            $role = 'Host / Kapten';
        }

        $players[] = array(
            "id" => (string)$row['id'],
            "user_id" => $uid,
            "nama_lengkap" => $row['nama_lengkap'],
            "team" => $team,
            "role" => $role,
            "score" => $score,
            "is_ready" => ((int)$row['is_ready'] === 1),
            "is_host" => $isHost
        );
    }

    $redAvg = $redCount > 0 ? (int)round($redScore / $redCount) : 0;
    $blackAvg = $blackCount > 0 ? (int)round($blackScore / $blackCount) : 0;
    $totalPlayers = count($players);
    $readyCount = 0;
    foreach ($players as $p) {
        if ($p['is_ready']) {
            $readyCount++;
        }
    }
    $allReady = ($totalPlayers < 2) || ($readyCount >= $totalPlayers);

    return array(
        "status" => "success",
        "message" => $message,
        "room_code" => $room['room_code'],
        "room_status" => $room['status'],
        "host_user_id" => $hostUserId,
        "server_time" => $nowMs,
        "start_at" => $startAtMs,
        "countdown_ms" => $countdownMs,
        "total_players" => $totalPlayers,
        "ready_count" => $readyCount,
        "all_ready" => $allReady,
        "red_score" => $redAvg,
        "black_score" => $blackAvg,
        "players" => $players
    );
}

// REGISTER ACTION
if ($action == "register") {
    if (!empty($data->nama_lengkap) && !empty($data->kelas) && !empty($data->email) && !empty($data->sekolah) && !empty($data->password)) {
        try {
            // Check if email already exists
            $checkEmail = $conn->prepare("SELECT id FROM layoutrescue WHERE email = ?");
            $checkEmail->execute([$data->email]);
            if ($checkEmail->rowCount() > 0) {
                echo json_encode(array("status" => "error", "message" => "Email sudah terdaftar!"));
                exit();
            }

            $password_hash = password_hash($data->password, PASSWORD_BCRYPT);
            
            $query = "INSERT INTO layoutrescue (nama_lengkap, kelas, email, sekolah, password) VALUES (?, ?, ?, ?, ?)";
            $stmt = $conn->prepare($query);
            
            if ($stmt->execute([$data->nama_lengkap, $data->kelas, $data->email, $data->sekolah, $password_hash])) {
                $newId = (int)$conn->lastInsertId();
                echo json_encode(array(
                    "status" => "success",
                    "message" => "Registrasi berhasil!",
                    "user" => array(
                        "id" => $newId,
                        "nama_lengkap" => $data->nama_lengkap,
                        "kelas" => $data->kelas,
                        "email" => $data->email,
                        "sekolah" => $data->sekolah
                    )
                ));
            } else {
                echo json_encode(array("status" => "error", "message" => "Gagal mendaftarkan akun."));
            }
        } catch (PDOException $e) {
            echo json_encode(array("status" => "error", "message" => "Database error: " . $e->getMessage()));
        }
    } else {
        echo json_encode(array("status" => "error", "message" => "Semua kolom wajib diisi!"));
    }
}

// LOGIN ACTION
else if ($action == "login") {
    if (!empty($data->email) && !empty($data->password)) {
        try {
            $identifier = trim($data->email);
            $query = "SELECT * FROM layoutrescue WHERE email = ? OR nama_lengkap = ? LIMIT 1";
            $stmt = $conn->prepare($query);
            $stmt->execute([$identifier, $identifier]);
            
            if ($stmt->rowCount() > 0) {
                $user = $stmt->fetch(PDO::FETCH_ASSOC);
                
                if (password_verify($data->password, $user['password'])) {
                    echo json_encode(array(
                        "status" => "success", 
                        "message" => "Login berhasil!",
                        "user" => array(
                            "id" => (int)$user['id'],
                            "nama_lengkap" => $user['nama_lengkap'],
                            "kelas" => $user['kelas'],
                            "email" => $user['email'],
                            "sekolah" => $user['sekolah']
                        )
                    ));
                } else {
                    echo json_encode(array("status" => "error", "message" => "Password salah!"));
                }
            } else {
                echo json_encode(array("status" => "error", "message" => "Email atau Username tidak ditemukan!"));
            }
        } catch (PDOException $e) {
            echo json_encode(array("status" => "error", "message" => "Database error: " . $e->getMessage()));
        }
    } else {
        echo json_encode(array("status" => "error", "message" => "Email dan password wajib diisi!"));
    }
}

// UPDATE PROFILE ACTION
else if ($action == "update_profile") {
    if (!empty($data->user_id) && !empty($data->nama_lengkap) && !empty($data->kelas) && !empty($data->email) && !empty($data->sekolah)) {
        try {
            $uid = (int)$data->user_id;
            $upd = $conn->prepare("UPDATE layoutrescue SET nama_lengkap = ?, kelas = ?, email = ?, sekolah = ? WHERE id = ?");
            $upd->execute([$data->nama_lengkap, $data->kelas, $data->email, $data->sekolah, $uid]);
            echo json_encode(array(
                "status" => "success",
                "message" => "Profil berhasil diperbarui di database!",
                "user" => array(
                    "id" => $uid,
                    "nama_lengkap" => $data->nama_lengkap,
                    "kelas" => $data->kelas,
                    "email" => $data->email,
                    "sekolah" => $data->sekolah
                )
            ));
        } catch (PDOException $e) {
            echo json_encode(array("status" => "error", "message" => "Gagal memperbarui profil: " . $e->getMessage()));
        }
    } else {
        echo json_encode(array("status" => "error", "message" => "Semua data profil wajib diisi!"));
    }
}

// CREATE ROOM ACTION
else if ($action == "create_room") {
    try {
        $userId = isset($data->user_id) ? (int)$data->user_id : 0;
        $namaLengkap = isset($data->nama_lengkap) && trim($data->nama_lengkap) !== '' ? trim($data->nama_lengkap) : 'Pemain';
        $team = (isset($data->team) && strtolower($data->team) === 'black') ? 'black' : 'red';

        if ($userId <= 0) {
            $userId = rand(100000, 999999);
        }

        // Optional: clean up previous room if host regenerated code
        if (!empty($data->old_room_code)) {
            $oldCode = normalizeRoomCode($data->old_room_code);
            $delOld = $conn->prepare("DELETE FROM room_players WHERE room_code = ? AND user_id = ?");
            $delOld->execute([$oldCode, $userId]);
        }

        // Generate unique random room code LR-XXXX
        $roomCode = '';
        for ($i = 0; $i < 20; $i++) {
            $candidate = 'LR-' . rand(1000, 9999);
            $chk = $conn->prepare("SELECT id FROM rooms WHERE room_code = ?");
            $chk->execute([$candidate]);
            if ($chk->rowCount() === 0) {
                $roomCode = $candidate;
                break;
            }
        }
        if ($roomCode === '') {
            $roomCode = 'LR-' . rand(1000, 9999);
        }

        $insRoom = $conn->prepare("INSERT INTO rooms (room_code, host_user_id, status) VALUES (?, ?, 'waiting')");
        $insRoom->execute([$roomCode, $userId]);

        $insPlayer = $conn->prepare("INSERT INTO room_players (room_code, user_id, nama_lengkap, team, score, is_ready) VALUES (?, ?, ?, ?, 0, 1)");
        $insPlayer->execute([$roomCode, $userId, $namaLengkap, $team]);

        echo json_encode(buildRoomState($conn, $roomCode, "Room $roomCode berhasil dibuat!"));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal membuat room: " . $e->getMessage()));
    }
}

// JOIN ROOM ACTION
else if ($action == "join_room") {
    if (empty($data->room_code)) {
        echo json_encode(array("status" => "error", "message" => "Masukkan kode room terlebih dahulu!"));
        exit();
    }
    try {
        $roomCode = normalizeRoomCode($data->room_code);
        $userId = isset($data->user_id) ? (int)$data->user_id : 0;
        $namaLengkap = isset($data->nama_lengkap) && trim($data->nama_lengkap) !== '' ? trim($data->nama_lengkap) : 'Pemain';
        $team = (isset($data->team) && strtolower($data->team) === 'black') ? 'black' : 'red';

        if ($userId <= 0) {
            $userId = rand(100000, 999999);
        }

        // Check if room exists
        $chkRoom = $conn->prepare("SELECT * FROM rooms WHERE room_code = ?");
        $chkRoom->execute([$roomCode]);
        if ($chkRoom->rowCount() === 0) {
            echo json_encode(array("status" => "error", "message" => "Kode Room '$roomCode' tidak ditemukan!"));
            exit();
        }
        $roomRow = $chkRoom->fetch(PDO::FETCH_ASSOC);
        $initialReady = ((int)$roomRow['host_user_id'] === $userId) ? 1 : 0;

        // Remove player from other waiting rooms if they were hosting an empty one
        if (!empty($data->old_room_code) && normalizeRoomCode($data->old_room_code) !== $roomCode) {
            $oldCode = normalizeRoomCode($data->old_room_code);
            $delOld = $conn->prepare("DELETE FROM room_players WHERE room_code = ? AND user_id = ?");
            $delOld->execute([$oldCode, $userId]);
        }

        // Check if player is already in this room
        $chkPlayer = $conn->prepare("SELECT id FROM room_players WHERE room_code = ? AND user_id = ?");
        $chkPlayer->execute([$roomCode, $userId]);
        if ($chkPlayer->rowCount() > 0) {
            $upd = $conn->prepare("UPDATE room_players SET nama_lengkap = ?, is_ready = ? WHERE room_code = ? AND user_id = ?");
            $upd->execute([$namaLengkap, $initialReady, $roomCode, $userId]);
        } else {
            $ins = $conn->prepare("INSERT INTO room_players (room_code, user_id, nama_lengkap, team, score, is_ready) VALUES (?, ?, ?, ?, 0, ?)");
            $ins->execute([$roomCode, $userId, $namaLengkap, $team, $initialReady]);
        }

        echo json_encode(buildRoomState($conn, $roomCode, "Berhasil bergabung ke Room $roomCode!"));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal bergabung ke room: " . $e->getMessage()));
    }
}

// SWITCH TEAM ACTION
else if ($action == "switch_team") {
    if (empty($data->room_code)) {
        echo json_encode(array("status" => "error", "message" => "Kode room tidak valid!"));
        exit();
    }
    try {
        $roomCode = normalizeRoomCode($data->room_code);
        $userId = isset($data->user_id) ? (int)$data->user_id : 0;
        $team = (isset($data->team) && strtolower($data->team) === 'black') ? 'black' : 'red';

        $upd = $conn->prepare("UPDATE room_players SET team = ? WHERE room_code = ? AND user_id = ?");
        $upd->execute([$team, $roomCode, $userId]);

        $teamLabel = ($team === 'black') ? 'Tim Black' : 'Tim Red';
        echo json_encode(buildRoomState($conn, $roomCode, "Pindah ke $teamLabel"));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal mengganti tim: " . $e->getMessage()));
    }
}

// SET READY STATUS ACTION (Ready check for multiplayer rooms)
else if ($action == "set_ready") {
    if (empty($data->room_code)) {
        echo json_encode(array("status" => "error", "message" => "Kode room tidak valid!"));
        exit();
    }
    try {
        $roomCode = normalizeRoomCode($data->room_code);
        $userId = isset($data->user_id) ? (int)$data->user_id : 0;
        $isReady = (!empty($data->is_ready) && $data->is_ready !== false && $data->is_ready !== 'false' && $data->is_ready !== 0 && $data->is_ready !== '0') ? 1 : 0;

        $upd = $conn->prepare("UPDATE room_players SET is_ready = ? WHERE room_code = ? AND user_id = ?");
        $upd->execute([$isReady, $roomCode, $userId]);

        $msg = ($isReady === 1) ? "Status: Siap Bermain!" : "Status: Belum Siap";
        echo json_encode(buildRoomState($conn, $roomCode, $msg));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal memperbarui status siap: " . $e->getMessage()));
    }
}

// GET ROOM STATE ACTION (Polling)
else if ($action == "get_room_state") {
    if (empty($data->room_code)) {
        echo json_encode(array("status" => "error", "message" => "Kode room kosong"));
        exit();
    }
    try {
        $roomCode = normalizeRoomCode($data->room_code);
        echo json_encode(buildRoomState($conn, $roomCode));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal memuat status room: " . $e->getMessage()));
    }
}

// START GAME ACTION (Synchronized 4-second server countdown for all players)
else if ($action == "start_game") {
    if (empty($data->room_code)) {
        echo json_encode(array("status" => "error", "message" => "Kode room kosong"));
        exit();
    }
    try {
        ensureStartAtColumn($conn);
        $roomCode = normalizeRoomCode($data->room_code);

        // Enforce ready check when there are 2 or more players in the room
        $stmtCheck = $conn->prepare("SELECT COUNT(*) AS total_players, SUM(CASE WHEN is_ready = 1 THEN 1 ELSE 0 END) AS ready_count FROM room_players WHERE room_code = ?");
        $stmtCheck->execute([$roomCode]);
        $counts = $stmtCheck->fetch(PDO::FETCH_ASSOC);
        $totalPlayers = (int)($counts['total_players'] ?? 0);
        $readyCount = (int)($counts['ready_count'] ?? 0);

        if ($totalPlayers >= 2 && $readyCount < $totalPlayers) {
            echo json_encode(array(
                "status" => "error",
                "message" => "Belum semua pemain siap! ($readyCount/$totalPlayers siap)"
            ));
            exit();
        }

        // Schedule start 4 seconds in the future so every device receives the signal and launches together
        $startAtMs = (int)round(microtime(true) * 1000) + 4000;
        $upd = $conn->prepare("UPDATE rooms SET status = 'playing', start_at = ? WHERE room_code = ?");
        $upd->execute([$startAtMs, $roomCode]);

        echo json_encode(buildRoomState($conn, $roomCode, "Hitung mundur dimulai! Semua pemain mulai bersamaan."));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal memulai game: " . $e->getMessage()));
    }
}

// SUBMIT SCORE ACTION
else if ($action == "submit_score") {
    if (empty($data->room_code)) {
        echo json_encode(array("status" => "error", "message" => "Kode room kosong"));
        exit();
    }
    try {
        $roomCode = normalizeRoomCode($data->room_code);
        $userId = isset($data->user_id) ? (int)$data->user_id : 0;
        $score = isset($data->score) ? (int)$data->score : 0;

        $upd = $conn->prepare("UPDATE room_players SET score = ? WHERE room_code = ? AND user_id = ?");
        $upd->execute([$score, $roomCode, $userId]);

        echo json_encode(buildRoomState($conn, $roomCode, "Skor berhasil disimpan!"));
    } catch (PDOException $e) {
        echo json_encode(array("status" => "error", "message" => "Gagal menyimpan skor: " . $e->getMessage()));
    }
}

// LEAVE ROOM ACTION
else if ($action == "leave_room") {
    if (!empty($data->room_code) && !empty($data->user_id)) {
        try {
            $roomCode = normalizeRoomCode($data->room_code);
            $userId = (int)$data->user_id;
            $del = $conn->prepare("DELETE FROM room_players WHERE room_code = ? AND user_id = ?");
            $del->execute([$roomCode, $userId]);
            echo json_encode(array("status" => "success", "message" => "Keluar dari room"));
        } catch (PDOException $e) {
            echo json_encode(array("status" => "error", "message" => $e->getMessage()));
        }
    } else {
        echo json_encode(array("status" => "success", "message" => "OK"));
    }
}
else {
    echo json_encode(array("status" => "error", "message" => "Action tidak dikenal: " . $action));
}
?>
