INSERT INTO platforms (igdb_id, name, abbreviation)
VALUES
    (130, 'Nintendo Switch', 'Switch'),
    (48, 'PlayStation 4', 'PS4'),
    (167, 'PlayStation 5', 'PS5'),
    (37, 'Nintendo 3DS', '3DS')
ON CONFLICT (igdb_id) DO NOTHING;

INSERT INTO games (
    id,
    igdb_game_id,
    status,
    rating,
    platform_id,
    shelf_location_id,
    shelf_order_number
)
VALUES
    (1, 26764, 'Endless', 8, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), 2, 1),
    (2, 109462, 'Endless', 8, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), 2, 2),
    (3, 90101, 'Endless', 7, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), 2, 3),
    (4, 152354, 'Endless', 9, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), 2, 4),
    (5, 191408, 'Endless', 6, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), 2, 5),

    (6, 28540, 'Finished', 6, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 1),
    (7, 103054, 'Finished', 7, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 2),
    (8, 133004, 'Abandoned', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 3),
    (9, 7334, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 4),
    (10, 9509, 'Endless', 7, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 5),
    (11, 19564, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 6),
    (12, 119133, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 7),
    (13, 75235, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 8),
    (14, 19560, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 9),
    (15, 112875, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 10),
    (16, 113112, 'Finished', 8, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 11),
    (17, 136625, 'Abandoned', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 12),
    (18, 11156, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 13),
    (19, 112874, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 14),
    (20, 135243, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 15),
    (21, 112916, 'Endless', 6, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 16),
    (22, 239392, 'Endless', 7, (SELECT id FROM platforms WHERE abbreviation = 'PS5'), 1, 17),
    (23, 25076, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 18),
    (24, 132181, 'Finished', 8, (SELECT id FROM platforms WHERE abbreviation = 'PS5'), 1, 19),
    (25, 347668, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS5'), 1, 20),
    (26, 23331, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 21),
    (27, 76882, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 22),
    (28, 19565, 'Finished', 6, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 23),
    (29, 134581, 'Finished', 6, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 24),
    (30, 325594, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS5'), 1, 25),
    (31, 152202, 'Abandoned', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS5'), 1, 26),
    (32, 6036, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 27),
    (33, 26192, 'Finished', 10, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 28),
    (34, 10962, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), 1, 29),

    (35, 17000, 'Endless', 10, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), NULL, NULL),
    (36, 337036, 'Endless', 8, (SELECT id FROM platforms WHERE abbreviation = 'Switch'), NULL, NULL),
    (37, 6403, 'Endless', 8, (SELECT id FROM platforms WHERE abbreviation = '3DS'), NULL, NULL),
    (38, 2687, 'Endless', 8, (SELECT id FROM platforms WHERE abbreviation = '3DS'), NULL, NULL),
    (39, 19686, 'Finished', 8, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), NULL, NULL),
    (40, 115115, 'Finished', 8, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), NULL, NULL),
    (41, 222341, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS5'), NULL, NULL),
    (42, 14362, 'Backlog', NULL, (SELECT id FROM platforms WHERE abbreviation = 'PS4'), NULL, NULL);