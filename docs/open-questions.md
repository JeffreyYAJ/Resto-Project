# Questions ouvertes et options retenues par défaut

## 1. Authentification client

Question : faut-il utiliser un email synthétique dérivé de l’identifiant client avec Supabase Auth, ou une authentification personnalisée dédiée ?

Option par défaut recommandée : utiliser un email synthétique stable dérivé de l’identifiant (ex. 3A17@resto-u.local) et garder l’authentification côté Supabase Auth, mais avec un mécanisme de login personnalisé basé sur l’identifiant + mot de passe. Cela conserve la compatibilité avec les outils de Supabase et réduit le risque d’intégration.

## 2. Fournisseur WhatsApp

Question : quel fournisseur SaaS utiliser pour les codes de récupération, les notifications et la vérification de numéro ?

Option par défaut recommandée : préparer une couche d’abstraction `notification_service` pour permettre de brancher WhatsApp Business, Twilio, ou un provider local sans modifier le cœur métier.

## 3. Gestion des identifiants clients

Question : comment gérer la saturation des identifiants à 3A17 ?

Option par défaut recommandée : générer l’identifiant aléatoirement parmi les 26 000 possibilités, puis déclencher une alerte si l’utilisation dépasse un seuil de remplissage configurable dans settings.

## 4. Validation de paiement mobile

Question : quel niveau de preuve doit être exigé pour confirmer un paiement mobile ?

Option par défaut recommandée : demander référence de transaction, opérateur, montant attendu, heure, et preuve de dépôt ; jamais accepter uniquement une capture d’écran comme preuve suffisante.

## 5. Tâches planifiées

Question : faut-il centraliser la logique des expirations dans des fonctions SQL ou dans des services externes ?

Option par défaut recommandée : conserver la logique critique dans PostgreSQL via pg_cron et fonctions SQL idempotentes.

## 6. Journal d’activité

Question : à quel niveau de détail détailler les événements ?

Option par défaut recommandée : stocker action, acteur, cible, horodatage et payload JSON léger, sans permettre de modification par les rôles applicatifs.

## 7. Mode maintenance

Question : comment afficher le message sur mobile et sur le web ?

Option par défaut recommandée : bannière simple en français, explicite et sans détails techniques, tout en maintenant les commandes déjà actives.

## 8. Modèle de notifications

Question : faut-il prévoir le Push Web uniquement ou ajouter un centre d’alertes in-app dès le début ?

Option par défaut recommandée : prévoir le centre d’alertes in-app à partir de la phase 1 et le Push Web à la phase 5.

## 9. Identifiant de connexion client

Décision de cadrage confirmée : la connexion client reste **identifiant généré `3A17` + mot de passe**. Le numéro WhatsApp reste une coordonnée de contact unique, pas un identifiant de connexion. L’email synthétique est utilisé uniquement en interne pour Supabase Auth.

## 10. Comptes opérationnels

Décision de cadrage confirmée : les comptes opérationnels utiliseront le numéro de téléphone comme identifiant de connexion. La création applicative de ces comptes est reportée; aucun mécanisme de mot de passe temporaire ne sera implémenté avant validation de sa remise et de son renouvellement.

## 11. Premier administrateur principal

Décision de cadrage confirmée : provisionner le premier administrateur par une commande d’administration lancée depuis une machine de confiance, avec la clé Supabase uniquement dans l’environnement d’exécution. La commande et son parcours de remise d’accès restent à implémenter et à tester avant ouverture de la gestion des comptes.

## 12. Paramètres de sécurité à valider

- Option proposée : limiter la création de comptes clients à 5 tentatives par identifiant de requête et par fenêtre de 15 minutes; la limite et la fenêtre sont réglables dans `settings`.
- Option proposée : déclencher une alerte lorsque 80 % des identifiants clients disponibles sont utilisés.
- La vérification du numéro WhatsApp et la récupération de mot de passe sont reportées à la phase 8; la création de compte de phase 1 ne prouve donc pas la propriété du numéro.

Ces valeurs sont des paramètres initiaux proposés, non des règles métier définitivement validées.
