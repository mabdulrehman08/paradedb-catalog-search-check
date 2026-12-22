CREATE EXTENSION IF NOT EXISTS pg_search;
BEGIN;
CREATE TABLE catalog (id integer PRIMARY KEY, title text NOT NULL, available boolean NOT NULL);
INSERT INTO catalog VALUES
    (1, 'Trail running shoe trail running shoe', false),
    (2, 'Trail running shoe', true),
    (3, 'Road running shoe', true),
    (4, 'Trail backpack', true);
CREATE INDEX catalog_search ON catalog USING paradedb (id, title, available);

-- Phrase matching suppresses partial matches. Availability removes stale offers.
CREATE VIEW available_matches AS
SELECT id, title, pdb.score(id) AS score
FROM catalog
WHERE title ### 'trail running shoe' AND available
ORDER BY score DESC, id;

SELECT * FROM available_matches;
DO $$
BEGIN
    IF (SELECT array_agg(id ORDER BY id) FROM available_matches) IS DISTINCT FROM ARRAY[2] THEN
        RAISE EXCEPTION 'Expected only the available phrase match';
    END IF;
END
$$;

-- The very next search reflects an inventory correction in Postgres.
UPDATE catalog SET available = false WHERE id = 2;
DO $$
BEGIN
    IF EXISTS (SELECT FROM available_matches) THEN
        RAISE EXCEPTION 'Unavailable item leaked into results after update';
    END IF;
END
$$;
ROLLBACK;

