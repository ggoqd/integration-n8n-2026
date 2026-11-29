CREATE TABLE IF NOT EXISTS spares (
    spare_code        TEXT PRIMARY KEY,
    spare_name        TEXT,
    spare_description TEXT,
    spare_type        TEXT,
    spare_status      TEXT,
    price             TEXT,          -- строкой: "30" должно остаться "30"
    quantity          INTEGER,
    updated_at        TEXT,          -- строкой: 9 знаков наносекунд не должны обрезаться
    is_deleted        BOOLEAN NOT NULL DEFAULT FALSE,
    last_seen_at      TIMESTAMPTZ,
    deleted_at        TIMESTAMPTZ
);