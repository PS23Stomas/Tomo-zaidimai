<?php
// Vienkartinis diegimo skriptas: sukuria žaidėjų lentelę Neon duomenų bazėje.
// Paleidimas: C:\xampp\php\php.exe diegimas.php
require __DIR__ . '/config.php';

$db = db();
$db->exec("
    CREATE TABLE IF NOT EXISTS zaidejai (
        id SERIAL PRIMARY KEY,
        vardas TEXT UNIQUE NOT NULL,
        slaptazodis_hash TEXT NOT NULL,
        zetonas TEXT,
        monetos INT NOT NULL DEFAULT 0,
        xp INT NOT NULL DEFAULT 0,
        deimantai INT NOT NULL DEFAULT 0,
        atrakinta INT NOT NULL DEFAULT 1,
        baigta INT NOT NULL DEFAULT 0,
        sukurta TIMESTAMPTZ NOT NULL DEFAULT now(),
        atnaujinta TIMESTAMPTZ NOT NULL DEFAULT now()
    )
");
$db->exec("CREATE INDEX IF NOT EXISTS zaidejai_zetonas_idx ON zaidejai (zetonas)");
echo "Lentele 'zaidejai' paruosta.\n";
