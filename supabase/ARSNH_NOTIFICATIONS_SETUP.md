# ARSNH — Activation des notifications natives

Les fichiers applicatifs et la migration sont présents dans le dépôt. L'activation complète nécessite encore une configuration dans le projet Supabase : les clés privées ne doivent jamais être ajoutées au dépôt GitHub ni dans le code navigateur.

## 1. Appliquer la migration SQL

Dans Supabase > SQL Editor, ouvrir puis exécuter une seule fois :

`supabase/migrations/20261229_arsnh_account_approval_notifications_v1.sql`

Effet :
- les nouveaux comptes deviennent des demandes en attente ;
- les comptes et rôles déjà existants ne sont pas modifiés ;
- la Direction générale reçoit une notification persistante lors d'une nouvelle demande ;
- l'approbation crée/active le rôle apprenant ;
- le refus bloque l'accès apprenant ;
- une notification persistante est créée pour l'apprenant après décision.

## 2. Générer les clés VAPID

Sur un ordinateur disposant de Node.js, exécuter :

```bash
npx web-push generate-vapid-keys
```

Conserver les deux valeurs affichées (Public Key et Private Key) dans un gestionnaire de secrets. Ne pas les publier.

Dans Supabase > Edge Functions > Secrets, ajouter :
- `VAPID_PUBLIC_KEY` : valeur publique ;
- `VAPID_PRIVATE_KEY` : valeur privée ;
- `VAPID_SUBJECT` : adresse de contact, par exemple `mailto:contact@arsnh.org` ;
- `ARSNH_WEBHOOK_SECRET` : chaîne aléatoire longue, générée spécialement pour ce webhook.

Supabase fournit normalement `SUPABASE_URL` et `SUPABASE_SERVICE_ROLE_KEY` à l'environnement des Edge Functions. Ne jamais exposer la clé service-role au navigateur.

## 3. Publier l'Edge Function

Déployer `supabase/functions/arsnh-push-dispatch/index.ts` dans le projet Supabase sous le nom `arsnh-push-dispatch`. Le fichier `supabase/config.toml` désactive la vérification JWT de cette fonction ; la fonction vérifie à la place l'en-tête secret `x-arsnh-webhook-secret`.

## 4. Enregistrer la clé publique VAPID

Après la migration, dans SQL Editor, exécuter en remplaçant le texte d'exemple par la clé publique VAPID (jamais la clé privée) :

```sql
insert into public.arsnh_push_public_config(id, vapid_public_key)
values (true, 'COLLER_ICI_LA_CLE_PUBLIQUE_VAPID')
on conflict (id) do update
set vapid_public_key = excluded.vapid_public_key, updated_at = now();
```

## 5. Créer le webhook de notifications

Dans Supabase > Database > Webhooks, créer un webhook :
- nom : `arsnh-native-push` ;
- table : `arsnh_notifications` ;
- événement : `INSERT` uniquement ;
- méthode : `POST` ;
- URL : `https://srygxdxahdlypgylvkvx.supabase.co/functions/v1/arsnh-push-dispatch` ;
- en-tête personnalisé : `x-arsnh-webhook-secret: [la même valeur que ARSNH_WEBHOOK_SECRET]` ;
- Content-Type : `application/json`.

Le webhook transmet le nouvel enregistrement de notification à l'Edge Function, qui envoie la notification native aux appareils abonnés du destinataire. Les abonnements invalides sont supprimés automatiquement.

## 6. Activer sur les appareils

Après déploiement de GitHub Pages et exécution de la migration :
1. la Direction générale se connecte à l'espace pédagogique ;
2. elle clique sur « Activer les notifications sur cet appareil » et autorise les notifications ;
3. chaque apprenant fait la même opération sur son propre appareil ;
4. tester une nouvelle demande puis son approbation.

L'autorisation est propre à chaque navigateur/appareil. Le navigateur doit prendre en charge Push API et les notifications système. Sur iPhone/iPad, l'application Web doit être ajoutée à l'écran d'accueil et les notifications autorisées selon la version d'iOS.

## Limite hors connexion

La notification peut apparaître même si la page ARSNH est fermée, grâce au service worker et au service Push du navigateur. Un appareil totalement hors réseau ne peut pas afficher instantanément une nouvelle alerte : le service Push peut la remettre lorsque l'appareil retrouve une connexion, dans les limites du navigateur et du système. L'historique persistant reste consultable à la reconnexion.
