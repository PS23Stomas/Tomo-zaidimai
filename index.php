<?php
// Dėlionės žaidimo API: registracija, prisijungimas ir progreso saugojimas.
// Žaidimas siunčia POST užklausas su JSON: {"veiksmas": "...", ...}.
// Atsakymas visada JSON: {"gerai": true, ...} arba {"gerai": false, "klaida": "..."}.
require __DIR__ . '/config.php';

header('Content-Type: application/json; charset=utf-8');

// Nuskaito užklausos JSON ir paleidžia reikiamą veiksmą.
function main(): array {
    $ivestis = json_decode(file_get_contents('php://input'), true);
    if (!is_array($ivestis) || empty($ivestis['veiksmas'])) {
        return klaida('Nėra veiksmo.');
    }
    return match ($ivestis['veiksmas']) {
        'registruotis' => registruotis($ivestis),
        'prisijungti'  => prisijungti($ivestis),
        'zetonu'       => prisijungti_zetonu($ivestis),
        'issaugoti'    => issaugoti_progresa($ivestis),
        default        => klaida('Nežinomas veiksmas.'),
    };
}

// Trumpinys klaidos atsakymui.
function klaida(string $zinute): array {
    return ['gerai' => false, 'klaida' => $zinute];
}

// Sugeneruoja naują atsitiktinį prisijungimo žetoną ir įrašo jį žaidėjui.
function naujas_zetonas(PDO $db, int $id): string {
    $zetonas = bin2hex(random_bytes(32));
    $db->prepare('UPDATE zaidejai SET zetonas = ? WHERE id = ?')->execute([$zetonas, $id]);
    return $zetonas;
}

// Žaidėjo progreso laukai, siunčiami atgal į žaidimą.
function progresas(array $z): array {
    return [
        'monetos'   => (int)$z['monetos'],
        'xp'        => (int)$z['xp'],
        'deimantai' => (int)$z['deimantai'],
        'atrakinta' => (int)$z['atrakinta'],
        'baigta'    => (int)$z['baigta'],
    ];
}

// Nauja paskyra: patikrina vardą/slaptažodį, užšifruoja slaptažodį, grąžina žetoną.
function registruotis(array $iv): array {
    $vardas = trim($iv['vardas'] ?? '');
    $slaptazodis = $iv['slaptazodis'] ?? '';
    if (mb_strlen($vardas) < 3 || mb_strlen($vardas) > 20) {
        return klaida('Vardas turi būti 3–20 simbolių.');
    }
    if (strlen($slaptazodis) < 8) {
        return klaida('Slaptažodis turi būti bent 8 simbolių.');
    }
    $db = db();
    $yra = $db->prepare('SELECT id FROM zaidejai WHERE vardas = ?');
    $yra->execute([$vardas]);
    if ($yra->fetch()) {
        return klaida('Toks vardas jau užimtas.');
    }
    $stmt = $db->prepare('INSERT INTO zaidejai (vardas, slaptazodis_hash) VALUES (?, ?) RETURNING id');
    $stmt->execute([$vardas, password_hash($slaptazodis, PASSWORD_DEFAULT)]);
    $id = (int)$stmt->fetchColumn();
    return ['gerai' => true, 'zetonas' => naujas_zetonas($db, $id), 'vardas' => $vardas];
}

// Prisijungimas vardu ir slaptažodžiu: grąžina žetoną ir serveryje saugomą progresą.
function prisijungti(array $iv): array {
    $db = db();
    $stmt = $db->prepare('SELECT * FROM zaidejai WHERE vardas = ?');
    $stmt->execute([trim($iv['vardas'] ?? '')]);
    $z = $stmt->fetch();
    if (!$z || !password_verify($iv['slaptazodis'] ?? '', $z['slaptazodis_hash'])) {
        return klaida('Neteisingas vardas arba slaptažodis.');
    }
    return [
        'gerai' => true,
        'zetonas' => naujas_zetonas($db, (int)$z['id']),
        'vardas' => $z['vardas'],
        'progresas' => progresas($z),
    ];
}

// Automatinis prisijungimas išsaugotu žetonu (be slaptažodžio).
function prisijungti_zetonu(array $iv): array {
    $z = rasti_pagal_zetona($iv['zetonas'] ?? '');
    if (!$z) {
        return klaida('Sesija pasibaigusi — prisijunk iš naujo.');
    }
    return ['gerai' => true, 'vardas' => $z['vardas'], 'progresas' => progresas($z)];
}

// Įrašo žaidėjo progresą (kviečiama po kiekvieno laimėjimo).
function issaugoti_progresa(array $iv): array {
    $z = rasti_pagal_zetona($iv['zetonas'] ?? '');
    if (!$z) {
        return klaida('Sesija pasibaigusi — prisijunk iš naujo.');
    }
    $stmt = db()->prepare('
        UPDATE zaidejai
        SET monetos = ?, xp = ?, deimantai = ?, atrakinta = ?, baigta = ?, atnaujinta = now()
        WHERE id = ?
    ');
    $stmt->execute([
        max(0, (int)($iv['monetos'] ?? 0)),
        max(0, (int)($iv['xp'] ?? 0)),
        max(0, (int)($iv['deimantai'] ?? 0)),
        min(11, max(1, (int)($iv['atrakinta'] ?? 1))),
        max(0, (int)($iv['baigta'] ?? 0)),
        (int)$z['id'],
    ]);
    return ['gerai' => true];
}

// Suranda žaidėją pagal žetoną (arba null, jei žetonas negalioja).
function rasti_pagal_zetona(string $zetonas): ?array {
    if (strlen($zetonas) < 32) {
        return null;
    }
    $stmt = db()->prepare('SELECT * FROM zaidejai WHERE zetonas = ?');
    $stmt->execute([$zetonas]);
    $z = $stmt->fetch();
    return $z ?: null;
}

try {
    echo json_encode(main(), JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    // Tikros klaidos priežasties klientui nerodome — tik įrašome į serverio log'ą.
    error_log('Deliones API klaida: ' . $e->getMessage());
    echo json_encode(klaida('Serverio klaida — bandyk vėliau.'), JSON_UNESCAPED_UNICODE);
}
