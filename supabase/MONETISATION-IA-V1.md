# ARSNH — Monétisation des assistants IA (V1)

## Architecture
- Les cours de formation ARSNH restent gratuits.
- Les assistants IA peuvent fonctionner avec des crédits prépayés.
- L'apprenant choisit un forfait, effectue un transfert Mobile Money, puis saisit la référence.
- La Direction générale vérifie le transfert dans le compte opérateur et valide manuellement la demande.
- La validation crédite le portefeuille une seule fois.
- Une RPC atomique débite les crédits avant chaque génération.

## Moyens affichés dans le parcours de paiement
- Orange Money Burkina Faso : +226 44 04 03 73 — Mahamadou Bello Issa Adam.
- Nita : +227 88 25 04 53 — Sabiou Moussa Boukary.
- Amanata : +227 88 25 04 53 — Sabiou Moussa Boukary.

## Déploiement prudent
1. Ouvrir Supabase > SQL Editor.
2. Exécuter le fichier `supabase/monetisation-ia-v1.sql` une seule fois.
3. Contrôler la présence des quatre tables `arsnh_ai_*` et des quatre RPC.
4. Définir et approuver les prix des forfaits avant de les insérer dans `arsnh_ai_packages`.
5. Construire ensuite la page portefeuille et le tableau de validation administrateur.
6. Intégrer le contrôle de session et le débit côté serveur dans chaque route IA avant d'activer la facturation.

## Sécurité / limites actuelles
- Ne jamais placer une clé Supabase `service_role` dans GitHub Pages.
- Ne jamais considérer une référence saisie par l'utilisateur comme preuve de paiement.
- La validation est manuelle et ne doit être faite qu'après vérification réelle du transfert.
- Le SQL crée le portefeuille mais ne facture pas encore les appels IA existants.
- Les assistants ne doivent être déclarés payants qu'après intégration du contrôle de crédits dans le Worker.
- Ne pas exécuter cette migration sur une base qui ne contient pas `public.is_arsnh_admin()`.
