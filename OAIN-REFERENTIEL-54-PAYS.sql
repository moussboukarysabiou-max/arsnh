-- OAIN DATA — Referentiel geographique des 54 pays africains
-- ARSNH | Version 1.0 | 24 decembre 2026
-- A executer apres OAIN-INSTALLATION-SUPABASE.sql.
-- Codes ISO 3166-1 alpha-2 et alpha-3.
-- Regroupement en cinq regions utilise par le referentiel OAIN.

BEGIN;

INSERT INTO oain.countries (iso3, iso2, name_fr, name_en, region_id)
SELECT v.iso3::char(3), v.iso2::char(2), v.name_fr, v.name_en, r.region_id
FROM (VALUES
  ('DZA','DZ','Algérie','Algeria','NORTH'),
  ('EGY','EG','Égypte','Egypt','NORTH'),
  ('LBY','LY','Libye','Libya','NORTH'),
  ('MAR','MA','Maroc','Morocco','NORTH'),
  ('SDN','SD','Soudan','Sudan','NORTH'),
  ('TUN','TN','Tunisie','Tunisia','NORTH'),

  ('AGO','AO','Angola','Angola','CENTRAL'),
  ('CMR','CM','Cameroun','Cameroon','CENTRAL'),
  ('CAF','CF','République centrafricaine','Central African Republic','CENTRAL'),
  ('TCD','TD','Tchad','Chad','CENTRAL'),
  ('COG','CG','République du Congo','Republic of the Congo','CENTRAL'),
  ('COD','CD','République démocratique du Congo','Democratic Republic of the Congo','CENTRAL'),
  ('GNQ','GQ','Guinée équatoriale','Equatorial Guinea','CENTRAL'),
  ('GAB','GA','Gabon','Gabon','CENTRAL'),
  ('STP','ST','Sao Tomé-et-Principe','Sao Tome and Principe','CENTRAL'),

  ('BEN','BJ','Bénin','Benin','WEST'),
  ('BFA','BF','Burkina Faso','Burkina Faso','WEST'),
  ('CPV','CV','Cabo Verde','Cabo Verde','WEST'),
  ('CIV','CI','Côte d’Ivoire','Côte d’Ivoire','WEST'),
  ('GMB','GM','Gambie','Gambia','WEST'),
  ('GHA','GH','Ghana','Ghana','WEST'),
  ('GIN','GN','Guinée','Guinea','WEST'),
  ('GNB','GW','Guinée-Bissau','Guinea-Bissau','WEST'),
  ('LBR','LR','Libéria','Liberia','WEST'),
  ('MLI','ML','Mali','Mali','WEST'),
  ('MRT','MR','Mauritanie','Mauritania','WEST'),
  ('NER','NE','Niger','Niger','WEST'),
  ('NGA','NG','Nigéria','Nigeria','WEST'),
  ('SEN','SN','Sénégal','Senegal','WEST'),
  ('SLE','SL','Sierra Leone','Sierra Leone','WEST'),
  ('TGO','TG','Togo','Togo','WEST'),

  ('BDI','BI','Burundi','Burundi','EAST'),
  ('COM','KM','Comores','Comoros','EAST'),
  ('DJI','DJ','Djibouti','Djibouti','EAST'),
  ('ERI','ER','Érythrée','Eritrea','EAST'),
  ('ETH','ET','Éthiopie','Ethiopia','EAST'),
  ('KEN','KE','Kenya','Kenya','EAST'),
  ('MDG','MG','Madagascar','Madagascar','EAST'),
  ('MWI','MW','Malawi','Malawi','EAST'),
  ('MUS','MU','Maurice','Mauritius','EAST'),
  ('MOZ','MZ','Mozambique','Mozambique','EAST'),
  ('RWA','RW','Rwanda','Rwanda','EAST'),
  ('SYC','SC','Seychelles','Seychelles','EAST'),
  ('SOM','SO','Somalie','Somalia','EAST'),
  ('SSD','SS','Soudan du Sud','South Sudan','EAST'),
  ('TZA','TZ','Tanzanie','Tanzania','EAST'),
  ('UGA','UG','Ouganda','Uganda','EAST'),
  ('ZMB','ZM','Zambie','Zambia','EAST'),
  ('ZWE','ZW','Zimbabwe','Zimbabwe','EAST'),

  ('BWA','BW','Botswana','Botswana','SOUTH'),
  ('SWZ','SZ','Eswatini','Eswatini','SOUTH'),
  ('LSO','LS','Lesotho','Lesotho','SOUTH'),
  ('NAM','NA','Namibie','Namibia','SOUTH'),
  ('ZAF','ZA','Afrique du Sud','South Africa','SOUTH')
) AS v(iso3, iso2, name_fr, name_en, region_code)
JOIN oain.regions r ON r.code = v.region_code
ON CONFLICT (iso3) DO UPDATE
SET iso2 = EXCLUDED.iso2,
    name_fr = EXCLUDED.name_fr,
    name_en = EXCLUDED.name_en,
    region_id = EXCLUDED.region_id,
    is_active = true;

COMMIT;

-- Controle 1 : total de pays doit etre 54.
SELECT COUNT(*) AS total_pays FROM oain.countries WHERE is_active = true;

-- Controle 2 : repartition attendue selon le referentiel OAIN.
SELECT r.code, r.name, COUNT(c.country_id) AS nombre_pays
FROM oain.regions r
LEFT JOIN oain.countries c ON c.region_id = r.region_id AND c.is_active = true
GROUP BY r.region_id, r.code, r.name
ORDER BY r.code;

-- Controle 3 : verifier l'unicite et la presence des codes ISO.
SELECT iso3, iso2, name_fr
FROM oain.countries
WHERE iso3 IS NULL OR iso2 IS NULL
ORDER BY name_fr;
