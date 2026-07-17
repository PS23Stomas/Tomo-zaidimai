<?php
// Duomenų bazės prisijungimas (Neon PostgreSQL).
// Slaptažodžiai imami iš aplinkos kintamųjų (Render: Environment skiltis;
// lokaliai: PALEISTI_SERVERI.bat juos nustato prieš paleidžiant PHP).
// Šiame faile jokių paslapčių NĖRA — jį saugu laikyti repozitorijoje.

// Grąžina PDO jungtį su Neon duomenų baze.
function db(): PDO {
    $dsn = getenv('DB_DSN');
    $vartotojas = getenv('DB_USER');
    $slaptazodis = getenv('DB_PASS');
    if ($dsn === false || $vartotojas === false || $slaptazodis === false) {
        throw new RuntimeException('Nenustatyti DB aplinkos kintamieji (DB_DSN, DB_USER, DB_PASS).');
    }
    return new PDO($dsn, $vartotojas, $slaptazodis, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
}
