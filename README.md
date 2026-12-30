# Restaurant U

Projet de plateforme de commande et livraison pour les restaurants et cantines de l’Université de Yaoundé I.

## Phase 0 — fondations

La phase 0 a été démarrée avec :
- documentation du cahier des charges,
- architecture technique du projet,
- diagramme de machine à états,
- matrice RLS,
- liste des questions ouvertes,
- structure initiale du dépôt.

## Phase 1 — démarrée

Implémentations ajoutées :
- authentification client par identifiant synthétique avec Supabase Auth,
- inscription client via Edge Function,
- création des restaurants, sous-administrateurs et livreurs via Edge Function réservée à l’administrateur,
- activation de RLS sur les tables applicatives,
- écrans mobiles pour la liste et la création des comptes,
- journaux d’activité pour les créations de comptes,
- test SQL pgTAP de base pour les comptes et RLS.

La Phase 1 reste à valider après application des migrations sur une base locale ou de test.

## Références

- [docs/cahier-des-charges.md](docs/cahier-des-charges.md)
- [docs/architecture.md](docs/architecture.md)
- [docs/machine-etats.md](docs/machine-etats.md)
- [docs/rls-matrix.md](docs/rls-matrix.md)
- [docs/open-questions.md](docs/open-questions.md)

## Statut

Phase 0 en cours, sans génération de migrations ni d’écrans fonctionnels tant que la validation n’est pas donnée.
