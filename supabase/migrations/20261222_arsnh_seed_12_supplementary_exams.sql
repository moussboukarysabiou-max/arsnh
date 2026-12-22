-- ARSNH — Banque initiale d'évaluations pour les 12 modules complémentaires
-- Examens créés en BROUILLON. Les corrigés restent dans la table protégée.
-- Exécuter après 20261222_arsnh_admin_exam_management.sql.
begin;

do $arsnh$
declare
  v record;
  v_course_id uuid;
  v_module_id uuid;
  v_assessment_id uuid;
  v_question jsonb;
  v_option jsonb;
  v_question_id uuid;
  v_option_id uuid;
  v_correct_id uuid;
  v_qno integer;
  v_ono integer;
  v_seq integer;
  v_code text;
  v_questions jsonb;
begin
  for v in
    select * from (values
      ('SUP01','Prévention et prise en charge de la malnutrition aiguë et chronique','ARSNH-D', '[{"prompt":"Quel critère anthropométrique est couramment utilisé pour dépister la malnutrition aiguë chez l’enfant de 6 à 59 mois ?","points":1,"options":[{"text":"Périmètre brachial","correct":true},{"text":"Taille pour l’âge seule","correct":false},{"text":"Indice de masse corporelle adulte","correct":false}]},{"prompt":"L’œdème nutritionnel bilatéral prenant le godet est un signe évocateur de :","points":1,"options":[{"text":"Malnutrition aiguë sévère","correct":true},{"text":"Surpoids","correct":false},{"text":"Déshydratation simple","correct":false}]},{"prompt":"La prise en charge nutritionnelle doit être guidée en premier lieu par :","points":1,"options":[{"text":"Le dépistage, les complications et le protocole national applicable","correct":true},{"text":"Le poids seul sans examen clinique","correct":false},{"text":"Une supplémentation identique pour tous","correct":false}]}]'),
('SUP02','Physiologie et physiopathologie nutritionnelles','ARSNH-A', '[{"prompt":"Où débute principalement la digestion enzymatique de l’amidon ?","points":1,"options":[{"text":"Dans la bouche grâce à l’amylase salivaire","correct":true},{"text":"Dans le côlon grâce à la bile","correct":false},{"text":"Dans l’estomac grâce à la pepsine","correct":false}]},{"prompt":"Quel organe joue un rôle central dans la régulation de la glycémie par l’insuline et le glucagon ?","points":1,"options":[{"text":"Le pancréas endocrine","correct":true},{"text":"La vésicule biliaire","correct":false},{"text":"La rate","correct":false}]},{"prompt":"L’absorption de la majorité des nutriments se déroule principalement dans :","points":1,"options":[{"text":"L’intestin grêle","correct":true},{"text":"L’œsophage","correct":false},{"text":"Le rectum","correct":false}]}]'),
('SUP03','Maladies non transmissibles et nutrition','ARSNH-D', '[{"prompt":"Quel facteur alimentaire contribue à réduire le risque cardiovasculaire lorsqu’il remplace les acides gras saturés ?","points":1,"options":[{"text":"Les acides gras insaturés","correct":true},{"text":"Les acides gras trans","correct":false},{"text":"Le sodium ajouté","correct":false}]},{"prompt":"Dans la prévention du diabète de type 2, quelle stratégie est pertinente ?","points":1,"options":[{"text":"Une alimentation équilibrée et une activité physique régulière","correct":true},{"text":"L’exclusion systématique de tous les fruits","correct":false},{"text":"Le remplacement de l’eau par des boissons sucrées","correct":false}]},{"prompt":"Pour surveiller l’hypertension artérielle, il est généralement recommandé de limiter :","points":1,"options":[{"text":"Les apports excessifs en sodium","correct":true},{"text":"Les fibres alimentaires","correct":false},{"text":"L’eau potable","correct":false}]}]'),
('SUP04','VIH et nutrition','ARSNH-D', '[{"prompt":"Pourquoi l’infection par le VIH peut-elle augmenter le risque de dénutrition ?","points":1,"options":[{"text":"Inflammation, infections opportunistes et baisse des apports peuvent accroître les besoins et les pertes","correct":true},{"text":"Elle augmente toujours l’absorption de tous les nutriments","correct":false},{"text":"Elle supprime les besoins énergétiques","correct":false}]},{"prompt":"Quelle approche est appropriée pour le conseil nutritionnel d’une personne vivant avec le VIH ?","points":1,"options":[{"text":"Individualiser selon l’état clinique, nutritionnel, les traitements et les habitudes alimentaires","correct":true},{"text":"Appliquer un régime restrictif identique à tous","correct":false},{"text":"Interrompre le traitement antirétroviral en cas de perte d’appétit","correct":false}]},{"prompt":"En cas de diarrhée persistante, quelle priorité nutritionnelle est importante ?","points":1,"options":[{"text":"Évaluer l’hydratation et les apports, puis rechercher la cause avec l’équipe soignante","correct":true},{"text":"Supprimer durablement tous les aliments","correct":false},{"text":"Réduire systématiquement l’eau","correct":false}]}]'),
('SUP05','Tuberculose et nutrition','ARSNH-D', '[{"prompt":"La tuberculose active peut favoriser la perte de poids principalement par :","points":1,"options":[{"text":"L’inflammation, l’augmentation des besoins et la diminution des apports","correct":true},{"text":"Une baisse constante des dépenses énergétiques","correct":false},{"text":"Une absorption accrue de tous les nutriments","correct":false}]},{"prompt":"Quel élément doit être intégré au suivi nutritionnel d’un patient atteint de tuberculose ?","points":1,"options":[{"text":"Évolution pondérale et apports alimentaires","correct":true},{"text":"Couleur des vêtements","correct":false},{"text":"Groupe sanguin uniquement","correct":false}]},{"prompt":"Le conseil nutritionnel pendant le traitement antituberculeux doit :","points":1,"options":[{"text":"Compléter le traitement médical et tenir compte de la tolérance et de l’état nutritionnel","correct":true},{"text":"Remplacer les médicaments","correct":false},{"text":"Imposer un jeûne prolongé","correct":false}]}]'),
('SUP06','Tables de composition alimentaire et science des aliments','ARSNH-B', '[{"prompt":"Une table de composition alimentaire indique généralement les teneurs en nutriments :","points":1,"options":[{"text":"Pour une quantité de référence définie, souvent 100 g de partie comestible","correct":true},{"text":"Pour une portion toujours identique quel que soit l’aliment","correct":false},{"text":"Uniquement pour les aliments crus","correct":false}]},{"prompt":"Pour calculer l’apport d’un nutriment à partir d’une table, il faut notamment connaître :","points":1,"options":[{"text":"La quantité consommée et la teneur du nutriment pour la base de référence","correct":true},{"text":"La couleur de l’emballage uniquement","correct":false},{"text":"Le prix de l’aliment","correct":false}]},{"prompt":"Pourquoi faut-il vérifier la partie comestible et l’état de l’aliment dans une table ?","points":1,"options":[{"text":"Parce que préparation, humidité et parties non comestibles modifient les valeurs rapportées","correct":true},{"text":"Parce que les nutriments sont identiques dans tous les états","correct":false},{"text":"Parce que cela remplace la mesure des portions","correct":false}]}]'),
('SUP07','Nutrition maternelle, nourrisson et jeune enfant','ARSNH-C', '[{"prompt":"Quelle pratique est recommandée pendant les six premiers mois de vie, selon les recommandations internationales ?","points":1,"options":[{"text":"Allaitement maternel exclusif","correct":true},{"text":"Introduction systématique de bouillies dès la naissance","correct":false},{"text":"Eau et jus en complément de l’allaitement","correct":false}]},{"prompt":"À partir de quel âge l’alimentation complémentaire est-elle généralement introduite ?","points":1,"options":[{"text":"Vers 6 mois, tout en poursuivant l’allaitement","correct":true},{"text":"À 2 mois","correct":false},{"text":"À 18 mois seulement","correct":false}]},{"prompt":"Pendant la grossesse, les besoins en fer augmentent notamment en raison :","points":1,"options":[{"text":"De l’expansion de la masse érythrocytaire maternelle et des besoins fœto-placentaires","correct":true},{"text":"De la disparition de la production sanguine","correct":false},{"text":"De l’arrêt de la croissance fœtale","correct":false}]}]'),
('SUP08','Nutrition communautaire et santé publique','ARSNH-E', '[{"prompt":"Quelle étape précède logiquement la conception d’une intervention nutritionnelle communautaire ?","points":1,"options":[{"text":"Analyse de situation et identification participative des besoins","correct":true},{"text":"Choix immédiat des activités sans diagnostic","correct":false},{"text":"Évaluation finale avant le démarrage","correct":false}]},{"prompt":"Un indicateur de couverture d’un programme mesure principalement :","points":1,"options":[{"text":"La proportion de la population cible ayant reçu le service défini","correct":true},{"text":"Le nombre de réunions internes seulement","correct":false},{"text":"Le coût total sans dénominateur","correct":false}]},{"prompt":"Pourquoi associer les communautés à la conception d’une intervention ?","points":1,"options":[{"text":"Pour améliorer sa pertinence, son acceptabilité et son appropriation","correct":true},{"text":"Pour supprimer le suivi-évaluation","correct":false},{"text":"Pour éviter toute adaptation locale","correct":false}]}]'),
('SUP09','Évaluation nutritionnelle, anthropométrie et diététique','ARSNH-D', '[{"prompt":"Quel élément est indispensable pour interpréter correctement une mesure anthropométrique chez l’enfant ?","points":1,"options":[{"text":"Âge exact, sexe et indice de référence approprié","correct":true},{"text":"La profession des parents uniquement","correct":false},{"text":"Le poids sans autre information","correct":false}]},{"prompt":"L’indice de masse corporelle chez l’adulte se calcule par :","points":1,"options":[{"text":"Poids en kg divisé par la taille en mètres au carré","correct":true},{"text":"Taille en cm divisée par le poids","correct":false},{"text":"Poids multiplié par la taille","correct":false}]},{"prompt":"Un diagnostic diététique doit notamment intégrer :","points":1,"options":[{"text":"Données cliniques, anthropométriques, alimentaires et contexte individuel","correct":true},{"text":"Uniquement une liste d’aliments interdits","correct":false},{"text":"Le seul résultat d’un questionnaire sans validation","correct":false}]}]'),
('SUP10','Méthodologie de recherche, biostatistiques et analyse des données nutritionnelles','ARSNH-F', '[{"prompt":"Dans une étude transversale, l’exposition et l’événement sont généralement mesurés :","points":1,"options":[{"text":"Sur une même période de référence","correct":true},{"text":"Après un suivi obligatoire de dix ans","correct":false},{"text":"Uniquement à partir d’essais randomisés","correct":false}]},{"prompt":"Une valeur p inférieure au seuil alpha indique :","points":1,"options":[{"text":"Une incompatibilité des données avec l’hypothèse nulle au seuil retenu, sous les hypothèses du test","correct":true},{"text":"La probabilité que l’hypothèse nulle soit vraie","correct":false},{"text":"Une preuve automatique de causalité","correct":false}]},{"prompt":"Pourquoi définir les critères d’inclusion et d’exclusion avant la collecte ?","points":1,"options":[{"text":"Pour rendre la sélection des participants explicite et reproductible","correct":true},{"text":"Pour modifier les résultats après analyse","correct":false},{"text":"Pour garantir que tous les résultats seront significatifs","correct":false}]}]'),
('SUP11','Évaluation de l’état nutritionnel','ARSNH-D', '[{"prompt":"Quel ensemble de données améliore l’évaluation nutritionnelle clinique ?","points":1,"options":[{"text":"Anthropométrie, histoire alimentaire, examen clinique et données biologiques pertinentes","correct":true},{"text":"Poids isolé uniquement","correct":false},{"text":"Préférences vestimentaires","correct":false}]},{"prompt":"Chez l’enfant, le rapport poids-pour-taille sert principalement à apprécier :","points":1,"options":[{"text":"L’émaciation ou la maigreur aiguë","correct":true},{"text":"Le niveau d’instruction","correct":false},{"text":"La taille définitive à l’âge adulte","correct":false}]},{"prompt":"Pourquoi répéter une mesure anthropométrique douteuse ?","points":1,"options":[{"text":"Pour réduire l’erreur de mesure et vérifier sa cohérence","correct":true},{"text":"Pour choisir la valeur la plus favorable","correct":false},{"text":"Pour remplacer l’étalonnage des instruments","correct":false}]}]'),
('SUP12','Sécurité alimentaire et nutritionnelle','ARSNH-E', '[{"prompt":"La sécurité alimentaire repose classiquement sur quelles dimensions ?","points":1,"options":[{"text":"Disponibilité, accès, utilisation et stabilité","correct":true},{"text":"Production, exportation et publicité uniquement","correct":false},{"text":"Prix, transport et emballage uniquement","correct":false}]},{"prompt":"L’accès économique aux aliments dépend notamment :","points":1,"options":[{"text":"Des revenus, des prix et du pouvoir d’achat des ménages","correct":true},{"text":"De la seule pluviométrie","correct":false},{"text":"Uniquement du nombre de marchés","correct":false}]},{"prompt":"La stabilité de la sécurité alimentaire concerne :","points":1,"options":[{"text":"La continuité dans le temps des autres dimensions malgré les chocs","correct":true},{"text":"La quantité d’aliments consommée lors d’un seul repas","correct":false},{"text":"La composition nutritionnelle d’un seul produit","correct":false}]}]')
    ) as x(module_code,module_title,course_code,questions_json)
  loop
    v_questions := v.questions_json::jsonb;
    select id into v_course_id from public.arsnh_courses where course_code=v.course_code;
    if v_course_id is null then
      raise exception 'Formation % introuvable',v.course_code;
    end if;

    select id into v_module_id from public.arsnh_course_modules
    where course_id=v_course_id and module_code=v.module_code;
    if v_module_id is null then
      select coalesce(max(sequence_no),0)+1 into v_seq
      from public.arsnh_course_modules where course_id=v_course_id;
      insert into public.arsnh_course_modules
        (course_id,module_code,title,sequence_no,published,estimated_minutes)
      values(v_course_id,v.module_code,v.module_title,v_seq,false,60)
      returning id into v_module_id;
    else
      update public.arsnh_course_modules set title=v.module_title
      where id=v_module_id;
    end if;

    v_code := v.module_code || '-EVAL-001';
    select id into v_assessment_id from public.arsnh_assessments
    where course_id=v_course_id and assessment_code=v_code;

    if v_assessment_id is null then
      insert into public.arsnh_assessments
        (course_id,assessment_code,title,instructions,duration_minutes,max_attempts,passing_score,published)
      values(v_course_id,v_code,'Évaluation — '||v.module_title,
        'QCM : une seule réponse correcte par question.',20,2,70,false)
      returning id into v_assessment_id;
    end if;

    if exists(select 1 from public.arsnh_assessment_attempts
      where assessment_code=v_code and enrollment_id in
      (select id from public.arsnh_enrollments where course_id=v_course_id)) then
      raise exception 'Des tentatives existent déjà pour %. Migration interrompue pour protéger les résultats.',v_code;
    end if;

    delete from public.arsnh_assessment_questions where assessment_id=v_assessment_id;
    v_qno := 0;
    for v_question in select value from jsonb_array_elements(v_questions)
    loop
      v_qno := v_qno+1;
      insert into public.arsnh_assessment_questions
        (assessment_id,prompt,question_type,points,sequence_no,published)
      values(v_assessment_id,v_question->>'prompt','single_choice',1,v_qno,false)
      returning id into v_question_id;
      v_ono := 0;
      v_correct_id := null;
      for v_option in select value from jsonb_array_elements(v_question->'options')
      loop
        v_ono := v_ono+1;
        insert into public.arsnh_assessment_options(question_id,option_text,sequence_no)
        values(v_question_id,v_option->>'text',v_ono)
        returning id into v_option_id;
        if (v_option->>'correct')::boolean then v_correct_id:=v_option_id; end if;
      end loop;
      if v_correct_id is null then raise exception 'Corrigé manquant pour % question %',v_code,v_qno; end if;
      insert into public.arsnh_assessment_answer_keys(question_id,option_id)
      values(v_question_id,v_correct_id);
    end loop;
  end loop;
end;
$arsnh$;

commit;

-- Vérification : 12 examens en brouillon, 36 questions, 36 corrigés protégés.
select a.assessment_code,a.title,a.published,count(q.id) as nombre_questions
from public.arsnh_assessments a
left join public.arsnh_assessment_questions q on q.assessment_id=a.id
where a.assessment_code like 'SUP%-EVAL-001'
group by a.id,a.assessment_code,a.title,a.published
order by a.assessment_code;
