USE recipe_app_db;

-- 1. Adăugăm coloana `category` în tabela `recipes` (dacă nu există deja)
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'recipe_app_db'
      AND TABLE_NAME = 'recipes'
      AND COLUMN_NAME = 'category'
);
SET @sql = IF(@col_exists = 0,
    "ALTER TABLE recipes ADD COLUMN category VARCHAR(60) NOT NULL DEFAULT 'Proteice' AFTER servings",
    "SELECT 'Coloana category există deja'"
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2. Adăugăm câteva ingrediente noi utile pentru rețetele de fibre, proteine și desert
INSERT INTO ingredients (name, category, default_unit)
SELECT tmp.name, tmp.category, tmp.default_unit
FROM (
    SELECT 'Fasole roșie (conservă)' AS name, 'Cămară' AS category, 'g' AS default_unit UNION ALL
    SELECT 'Năut (conservă)', 'Cămară', 'g' UNION ALL
    SELECT 'Ovăz', 'Cămară', 'g' UNION ALL
    SELECT 'Spanac proaspăt', 'Legume', 'g' UNION ALL
    SELECT 'Dovlecel', 'Legume', 'pcs' UNION ALL
    SELECT 'Morcovi', 'Legume', 'pcs' UNION ALL
    SELECT 'Brânză telemea', 'Lactate și Ouă', 'g' UNION ALL
    SELECT 'Iaurt grecesc', 'Lactate și Ouă', 'g' UNION ALL
    SELECT 'Banane', 'Fructe', 'pcs' UNION ALL
    SELECT 'Miere', 'Cămară', 'tbsp'
) AS tmp
WHERE NOT EXISTS (
    SELECT 1 FROM ingredients i WHERE i.name = tmp.name
);

-- 3. Încadrăm cele 9 rețete existente în cele 6 categorii
UPDATE recipes SET category = 'Proteice' WHERE title IN ('Omletă cu cașcaval și roșii', 'Piept de pui la tigaie cu roșii');
UPDATE recipes SET category = 'Energie & Carbohidrați' WHERE title IN ('Paste penne cremoase cu pui și cașcaval', 'Pilaf clasic cu orez basmati și pui');
UPDATE recipes SET category = 'Fibre & Legume' WHERE title IN ('Salată proaspătă de roșii și castraveți', 'Cartofi țărănești rumeniți cu ceapă');
UPDATE recipes SET category = 'Ușoare & Rapide' WHERE title IN ('Paste penne cu sos de roșii și cașcaval');
UPDATE recipes SET category = 'Comfort Food' WHERE title IN ('Cartofi gratinați la cuptor cu smântână și cașcaval');
UPDATE recipes SET category = 'Desert & Gustări' WHERE title IN ('Clătite clasice');

-- 4. Inserăm 9 rețete noi pentru ca fiecare dintre cele 6 categorii să aibă câte 3 rețete
INSERT INTO recipes (title, description, instructions, prep_time_minutes, servings, category, is_public)
SELECT tmp.title, tmp.description, tmp.instructions, tmp.prep_time_minutes, tmp.servings, tmp.category, TRUE
FROM (
    -- Proteice (al 3-lea preparat)
    SELECT 
        'Omletă proteică cu spanac și telemea' AS title,
        'Mic dejun bogat în proteine și fier, gata în 10 minute.' AS description,
        JSON_ARRAY(
            'Bate ouăle cu un praf de sare și piper negru.',
            'Călește scurt spanacul proaspăt în unt, apoi toarnă ouăle.',
            'Presară brânza telemea sfărâmată și împăturește omleta.'
        ) AS instructions,
        12 AS prep_time_minutes, 1 AS servings, 'Proteice' AS category
    UNION ALL
    -- Energie & Carbohidrați (al 3-lea preparat)
    SELECT 
        'Terci cremos de ovăz cu banană și miere',
        'Mic dejun energetic cu carbohidrați lenți pentru toată dimineața.',
        JSON_ARRAY(
            'Fierbe fulgii de ovăz în lapte la foc mic 5-7 minute amestecând continuu.',
            'Adaugă banana feliată și o lingură de miere.',
            'Servește cald.'
        ),
        10, 1, 'Energie & Carbohidrați'
    UNION ALL
    -- Fibre & Legume (al 3-lea preparat)
    SELECT 
        'Salată bogată în fibre cu năut, fasole roșie și legume',
        'Salată sățioasă plină de fibre vegetale, roșii și castraveți crocanți.',
        JSON_ARRAY(
            'Clătește bine năutul și fasolea roșie.',
            'Taie roșiile, castraveții și ceapa galbenă cubulețe.',
            'Amestecă totul cu ulei de măsline, sare și piper negru.'
        ),
        12, 2, 'Fibre & Legume'
    UNION ALL
    -- Ușoare & Rapide (încă 2 preparate -> total 3)
    SELECT 
        'Dovlecei sotați rapid cu ulei de măsline și telemea',
        'Cină ușoară și rapidă, cu puține calorii și gust proaspăt.',
        JSON_ARRAY(
            'Taie dovleceii rondele sau semiluni.',
            'Sotează-i 6-8 minute în ulei de măsline cu sare și piper.',
            'Servește cu brânză telemea rasă deasupra.'
        ),
        15, 2, 'Ușoare & Rapide'
    UNION ALL
    SELECT 
        'Bol rapid cu iaurt grecesc, ovăz și banană',
        'Gustare sau mic dejun fără gătire, gata în 3 minute.',
        JSON_ARRAY(
            'Pune iaurtul grecesc într-un bol.',
            'Adaugă fulgii de ovăz și felii proaspete de banană.',
            'Stropește cu miere deasupra.'
        ),
        5, 1, 'Ușoare & Rapide'
    UNION ALL
    -- Comfort Food (încă 2 preparate -> total 3)
    SELECT 
        'Orez cremos cu unt, smântână și cașcaval',
        'Preparat cald și reconfortant, gata în mai puțin de 25 de minute.',
        JSON_ARRAY(
            'Fierbe orezul basmati în apă cu sare până devine pufos.',
            'Încorporează untul, smântâna și cașcavalul ras cât orezul este fierbinte.',
            'Asezonează cu piper negru proaspăt măcinat.'
        ),
        22, 2, 'Comfort Food'
    UNION ALL
    SELECT 
        'Tocăniță cremoasă de pui cu morcovi și smântână',
        'Mâncare caldă de casă cu sos fin și legume dulci.',
        JSON_ARRAY(
            'Călește ceapa și morcovii tăiați rondele în ulei de măsline.',
            'Adaugă pieptul de pui cubulețe și rumenește-l ușor.',
            'Toarnă puțină apă, fierbe 15 minute și drege sosul cu smântână, sare și piper.'
        ),
        35, 3, 'Comfort Food'
    UNION ALL
    -- Desert & Gustări (încă 2 preparate -> total 3)
    SELECT 
        'Clătite pufoase cu banană și ovăz',
        'Variantă sănătoasă de clătite fără făină rafinată, îndulcite natural.',
        JSON_ARRAY(
            'Pasează banana și amestec-o cu ouăle și fulgii de ovăz măcinați.',
            'Coace clătite mici într-o tigaie unsă cu puțin unt.',
            'Servește-le cu miere.'
        ),
        15, 2, 'Desert & Gustări'
    UNION ALL
    SELECT 
        'Mousse rapid de iaurt grecesc cu miere și banană',
        'Desert cremos și răcoritor, gata în câteva minute.',
        JSON_ARRAY(
            'Pasează banana până devine piure fin.',
            'Încorporează iaurtul grecesc și mierea.',
            'Servește rece.'
        ),
        5, 2, 'Desert & Gustări'
) AS tmp
WHERE NOT EXISTS (
    SELECT 1 FROM recipes r WHERE r.title = tmp.title
);

-- 5. Asociem ingredientele pentru cele 9 rețete noi
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity, unit)
SELECT r.id, i.id, v.qty, v.unit
FROM (
    SELECT 'Omletă proteică cu spanac și telemea' AS r_title, 'Ouă' AS i_name, 3 AS qty, 'pcs' AS unit UNION ALL
    SELECT 'Omletă proteică cu spanac și telemea', 'Spanac proaspăt', 60, 'g' UNION ALL
    SELECT 'Omletă proteică cu spanac și telemea', 'Brânză telemea', 50, 'g' UNION ALL
    SELECT 'Omletă proteică cu spanac și telemea', 'Unt', 10, 'g' UNION ALL
    SELECT 'Omletă proteică cu spanac și telemea', 'Sare', 1, 'tsp' UNION ALL

    SELECT 'Terci cremos de ovăz cu banană și miere', 'Ovăz', 70, 'g' UNION ALL
    SELECT 'Terci cremos de ovăz cu banană și miere', 'Lapte', 200, 'ml' UNION ALL
    SELECT 'Terci cremos de ovăz cu banană și miere', 'Banane', 1, 'pcs' UNION ALL
    SELECT 'Terci cremos de ovăz cu banană și miere', 'Miere', 1, 'tbsp' UNION ALL

    SELECT 'Salată bogată în fibre cu năut, fasole roșie și legume', 'Năut (conservă)', 150, 'g' UNION ALL
    SELECT 'Salată bogată în fibre cu năut, fasole roșie și legume', 'Fasole roșie (conservă)', 150, 'g' UNION ALL
    SELECT 'Salată bogată în fibre cu năut, fasole roșie și legume', 'Roșii', 2, 'pcs' UNION ALL
    SELECT 'Salată bogată în fibre cu năut, fasole roșie și legume', 'Castraveți', 1, 'pcs' UNION ALL
    SELECT 'Salată bogată în fibre cu năut, fasole roșie și legume', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Salată bogată în fibre cu năut, fasole roșie și legume', 'Sare', 1, 'tsp' UNION ALL

    SELECT 'Dovlecei sotați rapid cu ulei de măsline și telemea', 'Dovlecel', 2, 'pcs' UNION ALL
    SELECT 'Dovlecei sotați rapid cu ulei de măsline și telemea', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Dovlecei sotați rapid cu ulei de măsline și telemea', 'Brânză telemea', 60, 'g' UNION ALL
    SELECT 'Dovlecei sotați rapid cu ulei de măsline și telemea', 'Sare', 1, 'tsp' UNION ALL

    SELECT 'Bol rapid cu iaurt grecesc, ovăz și banană', 'Iaurt grecesc', 200, 'g' UNION ALL
    SELECT 'Bol rapid cu iaurt grecesc, ovăz și banană', 'Ovăz', 40, 'g' UNION ALL
    SELECT 'Bol rapid cu iaurt grecesc, ovăz și banană', 'Banane', 1, 'pcs' UNION ALL
    SELECT 'Bol rapid cu iaurt grecesc, ovăz și banană', 'Miere', 1, 'tbsp' UNION ALL

    SELECT 'Orez cremos cu unt, smântână și cașcaval', 'Orez basmati', 200, 'g' UNION ALL
    SELECT 'Orez cremos cu unt, smântână și cașcaval', 'Unt', 25, 'g' UNION ALL
    SELECT 'Orez cremos cu unt, smântână și cașcaval', 'Smântână', 100, 'g' UNION ALL
    SELECT 'Orez cremos cu unt, smântână și cașcaval', 'Cașcaval', 80, 'g' UNION ALL
    SELECT 'Orez cremos cu unt, smântână și cașcaval', 'Sare', 1, 'tsp' UNION ALL

    SELECT 'Tocăniță cremoasă de pui cu morcovi și smântână', 'Piept de pui', 350, 'g' UNION ALL
    SELECT 'Tocăniță cremoasă de pui cu morcovi și smântână', 'Morcovi', 2, 'pcs' UNION ALL
    SELECT 'Tocăniță cremoasă de pui cu morcovi și smântână', 'Ceapă galbenă', 1, 'pcs' UNION ALL
    SELECT 'Tocăniță cremoasă de pui cu morcovi și smântână', 'Smântână', 150, 'g' UNION ALL
    SELECT 'Tocăniță cremoasă de pui cu morcovi și smântână', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Tocăniță cremoasă de pui cu morcovi și smântână', 'Sare', 1, 'tsp' UNION ALL

    SELECT 'Clătite pufoase cu banană și ovăz', 'Banane', 2, 'pcs' UNION ALL
    SELECT 'Clătite pufoase cu banană și ovăz', 'Ouă', 2, 'pcs' UNION ALL
    SELECT 'Clătite pufoase cu banană și ovăz', 'Ovăz', 80, 'g' UNION ALL
    SELECT 'Clătite pufoase cu banană și ovăz', 'Unt', 10, 'g' UNION ALL
    SELECT 'Clătite pufoase cu banană și ovăz', 'Miere', 1, 'tbsp' UNION ALL

    SELECT 'Mousse rapid de iaurt grecesc cu miere și banană', 'Iaurt grecesc', 250, 'g' UNION ALL
    SELECT 'Mousse rapid de iaurt grecesc cu miere și banană', 'Banane', 1, 'pcs' UNION ALL
    SELECT 'Mousse rapid de iaurt grecesc cu miere și banană', 'Miere', 2, 'tbsp'
) v
JOIN recipes r ON r.title = v.r_title
JOIN ingredients i ON i.name = v.i_name
WHERE NOT EXISTS (
    SELECT 1 FROM recipe_ingredients ri 
    WHERE ri.recipe_id = r.id AND ri.ingredient_id = i.id
);

SELECT category, COUNT(*) AS total_retete FROM recipes GROUP BY category;