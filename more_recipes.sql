USE recipe_app_db;

-- Inserăm 6 rețete noi cu alias-uri explicite pe coloane
INSERT INTO recipes (title, description, instructions, prep_time_minutes, servings, is_public)
SELECT tmp.title, tmp.description, tmp.instructions, tmp.prep_time_minutes, tmp.servings, tmp.is_public
FROM (
    SELECT 
        'Paste penne cremoase cu pui și cașcaval' AS title,
        'Paste consistente în sos alb fin cu piept de pui rumenit și cașcaval topit.' AS description,
        JSON_ARRAY(
            'Fierbe pastele penne în apă cu sare conform instrucțiunilor.',
            'Taie pieptul de pui cubulețe și rumenește-l în unt și ulei de măsline.',
            'Adaugă smântâna, cașcavalul ras, sare și piper, apoi amestecă cu pastele fierte.'
        ) AS instructions,
        25 AS prep_time_minutes,
        3 AS servings,
        TRUE AS is_public
    UNION ALL
    SELECT 
        'Pilaf clasic cu orez basmati și pui',
        'Mâncare caldă și aromată cu orez basmati pufos, piept de pui și ceapă călită.',
        JSON_ARRAY(
            'Toacă mărunt ceapa galbenă și călește-o în ulei de măsline.',
            'Adaugă pieptul de pui tăiat cuburi și rumenește-l ușor.',
            'Pune orezul basmati spălat, apă caldă, sare și piper, apoi fierbe la foc mic 15 minute.'
        ),
        30, 3, TRUE
    UNION ALL
    SELECT 
        'Cartofi gratinați la cuptor cu smântână și cașcaval',
        'Garnitură sau fel principal cremos cu felii subțiri de cartofi și crustă aurie.',
        JSON_ARRAY(
            'Taie cartofii felii subțiri și așază-i într-un vas uns cu unt.',
            'Amestecă smântâna cu ouăle bătute, sare și piper negru.',
            'Toarnă amestecul peste cartofi, presară cașcaval ras și coace 35 de minute.'
        ),
        45, 4, TRUE
    UNION ALL
    SELECT 
        'Salată proaspătă de roșii și castraveți',
        'Salată rapidă și răcoritoare, ideală lângă orice fel principal.',
        JSON_ARRAY(
            'Taie roșiile și castraveții cuburi sau felii.',
            'Adaugă ceapa galbenă tăiată julien fin.',
            'Asezonează cu ulei de măsline, sare și piper negru.'
        ),
        10, 2, TRUE
    UNION ALL
    SELECT 
        'Cartofi țărănești rumeniți cu ceapă',
        'Cartofi fragezi la interior și crocanți la exterior, trași la tigaie cu ceapă.',
        JSON_ARRAY(
            'Fierbe cartofii în coajă 15 minute, apoi curăță-i și taie-i cuburi.',
            'Rumenește ceapa galbenă în ulei de măsline și unt.',
            'Adaugă cartofii, condimentează cu sare și piper și rumenește-i 10 minute.'
        ),
        30, 3, TRUE
    UNION ALL
    SELECT 
        'Paste penne cu sos de roșii și cașcaval',
        'Rețetă rapidă de cină cu sos proaspăt de roșii și ceapă călită.',
        JSON_ARRAY(
            'Fierbe pastele penne în apă cu sare.',
            'Călește ceapa în ulei de măsline și adaugă roșiile tăiate cubulețe.',
            'Combină sosul cu pastele și servește cu cașcaval ras deasupra.'
        ),
        20, 2, TRUE
) AS tmp
WHERE NOT EXISTS (
    SELECT 1 FROM recipes r WHERE r.title = tmp.title
);

-- Asociem ingredientele exacte din tabela `ingredients` pentru fiecare dintre cele 6 rețete
INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity, unit)
SELECT r.id, i.id, v.qty, v.unit
FROM (
    -- 1. Paste penne cremoase cu pui și cașcaval
    SELECT 'Paste penne cremoase cu pui și cașcaval' AS r_title, 'Paste penne' AS i_name, 300 AS qty, 'g' AS unit UNION ALL
    SELECT 'Paste penne cremoase cu pui și cașcaval', 'Piept de pui', 350, 'g' UNION ALL
    SELECT 'Paste penne cremoase cu pui și cașcaval', 'Smântână', 200, 'g' UNION ALL
    SELECT 'Paste penne cremoase cu pui și cașcaval', 'Cașcaval', 100, 'g' UNION ALL
    SELECT 'Paste penne cremoase cu pui și cașcaval', 'Unt', 25, 'g' UNION ALL
    SELECT 'Paste penne cremoase cu pui și cașcaval', 'Sare', 1, 'tsp' UNION ALL
    SELECT 'Paste penne cremoase cu pui și cașcaval', 'Piper negru', 1, 'tsp' UNION ALL

    -- 2. Pilaf clasic cu orez basmati și pui
    SELECT 'Pilaf clasic cu orez basmati și pui', 'Orez basmati', 250, 'g' UNION ALL
    SELECT 'Pilaf clasic cu orez basmati și pui', 'Piept de pui', 300, 'g' UNION ALL
    SELECT 'Pilaf clasic cu orez basmati și pui', 'Ceapă galbenă', 1, 'pcs' UNION ALL
    SELECT 'Pilaf clasic cu orez basmati și pui', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Pilaf clasic cu orez basmati și pui', 'Sare', 1, 'tsp' UNION ALL
    SELECT 'Pilaf clasic cu orez basmati și pui', 'Piper negru', 1, 'tsp' UNION ALL

    -- 3. Cartofi gratinați la cuptor cu smântână și cașcaval
    SELECT 'Cartofi gratinați la cuptor cu smântână și cașcaval', 'Cartofi', 700, 'g' UNION ALL
    SELECT 'Cartofi gratinați la cuptor cu smântână și cașcaval', 'Smântână', 250, 'g' UNION ALL
    SELECT 'Cartofi gratinați la cuptor cu smântână și cașcaval', 'Cașcaval', 150, 'g' UNION ALL
    SELECT 'Cartofi gratinați la cuptor cu smântână și cașcaval', 'Ouă', 2, 'pcs' UNION ALL
    SELECT 'Cartofi gratinați la cuptor cu smântână și cașcaval', 'Unt', 20, 'g' UNION ALL
    SELECT 'Cartofi gratinați la cuptor cu smântână și cașcaval', 'Sare', 1, 'tsp' UNION ALL

    -- 4. Salată proaspătă de roșii și castraveți
    SELECT 'Salată proaspătă de roșii și castraveți', 'Roșii', 3, 'pcs' UNION ALL
    SELECT 'Salată proaspătă de roșii și castraveți', 'Castraveți', 2, 'pcs' UNION ALL
    SELECT 'Salată proaspătă de roșii și castraveți', 'Ceapă galbenă', 1, 'pcs' UNION ALL
    SELECT 'Salată proaspătă de roșii și castraveți', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Salată proaspătă de roșii și castraveți', 'Sare', 1, 'tsp' UNION ALL

    -- 5. Cartofi țărănești rumeniți cu ceapă
    SELECT 'Cartofi țărănești rumeniți cu ceapă', 'Cartofi', 600, 'g' UNION ALL
    SELECT 'Cartofi țărănești rumeniți cu ceapă', 'Ceapă galbenă', 2, 'pcs' UNION ALL
    SELECT 'Cartofi țărănești rumeniți cu ceapă', 'Unt', 30, 'g' UNION ALL
    SELECT 'Cartofi țărănești rumeniți cu ceapă', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Cartofi țărănești rumeniți cu ceapă', 'Sare', 1, 'tsp' UNION ALL
    SELECT 'Cartofi țărănești rumeniți cu ceapă', 'Piper negru', 1, 'tsp' UNION ALL

    -- 6. Paste penne cu sos de roșii și cașcaval
    SELECT 'Paste penne cu sos de roșii și cașcaval', 'Paste penne', 250, 'g' UNION ALL
    SELECT 'Paste penne cu sos de roșii și cașcaval', 'Roșii', 4, 'pcs' UNION ALL
    SELECT 'Paste penne cu sos de roșii și cașcaval', 'Ceapă galbenă', 1, 'pcs' UNION ALL
    SELECT 'Paste penne cu sos de roșii și cașcaval', 'Cașcaval', 80, 'g' UNION ALL
    SELECT 'Paste penne cu sos de roșii și cașcaval', 'Ulei de măsline', 2, 'tbsp' UNION ALL
    SELECT 'Paste penne cu sos de roșii și cașcaval', 'Sare', 1, 'tsp'
) v
JOIN recipes r ON r.title = v.r_title
JOIN ingredients i ON i.name = v.i_name
WHERE NOT EXISTS (
    SELECT 1 FROM recipe_ingredients ri 
    WHERE ri.recipe_id = r.id AND ri.ingredient_id = i.id
);

SELECT id, title, prep_time_minutes, servings FROM recipes;