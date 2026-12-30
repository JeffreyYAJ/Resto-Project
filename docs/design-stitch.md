# Design mobile — Prompts pour Stitch

> **Statut : proposition de travail.** Ce document prépare la conception du parcours client. Valider la liste des pages avant de produire ou d’intégrer les écrans. Il ne remplace pas le cahier des charges fonctionnel.

## Objectif

Concevoir, page par page, une interface mobile simple pour commander un repas auprès d’une cantine de l’Université de Yaoundé I. Les écrans visent d’abord les téléphones Android d’entrée de gamme et une connexion parfois lente.

## Règles à appliquer à toutes les pages

- Concevoir une seule page mobile à la fois, en priorité pour une largeur de 360 px.
- Interface en français, textes courts et lisibles en extérieur.
- Une action principale clairement visible par page.
- Afficher seulement le contenu nécessaire à la tâche de la page.
- Prévoir de grands boutons faciles à toucher et une navigation simple.
- Garder une apparence légère : pas d’animations lourdes, de décorations envahissantes, de carrousels ni de sections promotionnelles inventées.
- Réutiliser la direction visuelle du projet : vert profond, accent orange, fond clair chaud, contraste élevé, cartes sobres et typographie lisible. Consulter `screens/campus_ngoa_ek_l_dining/DESIGN.md`.
- Ne pas inventer de prix, de promotions, de restaurants, d’avis, de délais ou de règles métier. Utiliser des exemples explicitement fictifs uniquement si un contenu d’exemple est indispensable.
- Ne pas ajouter de navigation ou de fonctionnalité qui n’est pas demandée dans le prompt de la page.
- Conserver les mêmes composants, couleurs, espacements et style d’icônes d’une page à l’autre.

## Pages du premier lot — parcours client

### 1. Connexion et création de compte

**Contenu attendu :** connexion avec identifiant client et mot de passe ; accès à la création de compte avec prénom, nom, numéro WhatsApp et mot de passe. Garder les deux modes compacts et ne pas afficher tous les champs d’inscription en même temps que le formulaire de connexion.

**Prompt Stitch :**

> Crée l’écran mobile « Connexion » de Restaurant U, une application de commande de repas pour le campus de l’Université de Yaoundé I. Affiche un formulaire simple avec identifiant client et mot de passe, un bouton principal « Se connecter » et un lien « Créer un compte ». Prévois un mode création de compte accessible séparément avec prénom, nom, numéro WhatsApp et mot de passe. Interface en français, champs et boutons faciles à toucher, style sobre vert profond et orange, lisible sur un téléphone Android d’entrée de gamme. N’ajoute ni connexion Google, ni récupération par e-mail, ni autre méthode non spécifiée. Pas de contenu marketing.

### 2. Accueil — choix d’une cantine

**Contenu attendu :** recherche simple et liste de cantines disponibles. Chaque résultat donne le nom et les informations utiles au choix ; pas de promotions ni de contenu secondaire.

**Prompt Stitch :**

> Crée l’écran mobile d’accueil de Restaurant U. La tâche principale est de choisir une cantine du campus. Affiche un titre court, un champ de recherche et une liste verticale compacte de cantines, avec leur nom et une information de disponibilité si elle est fournie. Chaque élément mène au menu de la cantine. Prévois un état vide si aucune cantine ne correspond à la recherche. Interface en français, une seule action principale par élément, visuels sobres. N’ajoute pas de bannière, de promotions, de notes ou de filtres non demandés.

### 3. Menu d’une cantine

**Contenu attendu :** nom de la cantine, plats du jour, prix FCFA et action d’ajout au panier. Une recherche ou des catégories ne sont à montrer que si elles restent utiles et disponibles.

**Prompt Stitch :**

> Crée la page mobile du menu d’une cantine sélectionnée dans Restaurant U. Affiche le nom de la cantine puis une liste verticale de plats disponibles. Pour chaque plat, montre uniquement son nom, sa description courte si elle existe, son prix en FCFA et un bouton « Ajouter ». Les plats indisponibles doivent être clairement signalés et ne pas pouvoir être ajoutés. Ajoute un accès discret au panier avec son nombre d’articles. Garde la page compacte et facile à parcourir ; n’ajoute ni avis, ni recommandations, ni badges inventés.

### 4. Panier

**Contenu attendu :** plats sélectionnés, quantités modifiables, sous-total, frais de livraison et total lorsque ces montants sont connus. Le panier reste limité à une seule cantine.

**Prompt Stitch :**

> Crée la page mobile « Mon panier » de Restaurant U pour une commande provenant d’une seule cantine. Affiche les plats choisis, leur prix et un contrôle simple pour modifier chaque quantité ou retirer un plat. Présente clairement le sous-total, les frais de livraison et le total, sans inventer de montants. Le bouton principal est « Continuer ». Prévois un état panier vide avec un bouton pour retourner aux cantines. N’ajoute ni suggestions d’achat, ni codes promo, ni articles d’une autre cantine.

### 5. Livraison et paiement

**Contenu attendu :** lieu de livraison sur le campus (faculté, bâtiment, salle, repère et indications), récapitulatif du montant et paiement cash pour le MVP.

**Prompt Stitch :**

> Crée la page mobile « Livraison et paiement » de Restaurant U. Permets de renseigner le lieu de livraison sur le campus avec faculté, bâtiment, salle, repère et indications complémentaires. Affiche un récapitulatif compact des montants connus : sous-total, frais de livraison et total en FCFA. Pour ce premier parcours, propose uniquement le paiement en espèces (« Cash »). Le bouton principal est « Confirmer la commande ». Ne demande pas de données de carte ou de portefeuille mobile et n’invente aucun tarif.

### 6. Confirmation de commande

**Contenu attendu :** confirmation que la commande a été envoyée et indication de son statut initial, sans prétendre qu’elle est déjà acceptée ou payée.

**Prompt Stitch :**

> Crée l’écran mobile de confirmation après l’envoi d’une commande dans Restaurant U. Indique clairement que la commande a été envoyée à la cantine et affiche son statut actuel sans laisser croire qu’elle est déjà acceptée. Montre seulement le numéro de commande s’il est disponible et le moyen de paiement choisi. Propose deux actions : « Suivre ma commande » (action principale) et « Voir mes commandes ». Pas de confettis, de promotions ni d’informations inventées.

### 7. Mes commandes

**Contenu attendu :** liste des commandes en cours et passées, avec statut, date et total si disponibles.

**Prompt Stitch :**

> Crée la page mobile « Mes commandes » de Restaurant U. Affiche une liste simple des commandes avec, pour chacune, le nom de la cantine, la date, le total en FCFA si disponible et le statut réel de la commande. Les commandes en cours doivent être faciles à repérer et ouvrir leur page de suivi. Prévois un état vide avec un lien vers les cantines. N’invente pas d’historique, de statut ni de bouton d’annulation.

### 8. Détail et suivi d’une commande

**Contenu attendu :** statut actuel, progression si elle reflète les états réellement fournis, récapitulatif minimal et code de livraison uniquement lorsqu’il est disponible.

**Prompt Stitch :**

> Crée la page mobile de détail et de suivi d’une commande Restaurant U. Mets le statut réel de la commande en évidence, puis montre une progression courte uniquement à partir des statuts fournis par le système. Affiche un résumé compact des plats, du total en FCFA, du lieu de livraison et du paiement cash. Le code de livraison ne s’affiche que lorsqu’il est disponible ; présente-le alors clairement pour le montrer au livreur. N’invente ni position GPS, ni heure d’arrivée, ni contact direct, ni actions de changement de commande.

## Hors périmètre de ce premier lot

- Interfaces du livreur.
- Interfaces du sous-administrateur de restaurant.
- Interface d’administration principale.
- Paiement mobile, remboursement et portefeuille financier.
- Notifications push et récupération de mot de passe par WhatsApp.

Ces pages et fonctionnalités seront définies dans des lots séparés, selon le cahier des charges et après validation de leur périmètre.

phase 2

## Lot additionnel proposé — opérations MVP

Une fois le parcours client stabilisé, concevoir ces écrans un par un. Avant chaque prompt ci-dessous, appliquer les règles générales de ce document et demander à Stitch de reprendre le style des premiers écrans, sans les redessiner.

### 9. Restaurant — commandes à traiter

**Contenu attendu :** liste des commandes qui attendent l’action du restaurant. Chaque commande ouvre son détail.

**Prompt Stitch :**

> Crée l’écran mobile du sous-administrateur de restaurant « Commandes à traiter » pour Restaurant U. Affiche uniquement les commandes qui attendent une action du restaurant. Pour chaque commande, montre un identifiant court, l’heure si elle est disponible et le nombre d’articles. Un toucher ouvre le détail. Prévois un état vide. Interface en français, liste compacte, texte lisible et commandes faciles à toucher. N’ajoute ni chiffres de vente, ni graphiques, ni délais ou commandes fictives.

### 10. Restaurant — détail d’une commande

**Contenu attendu :** articles et quantités, informations utiles de la commande et actions confirmer/refuser. Le statut réel doit rester clair.

**Prompt Stitch :**

> Crée l’écran mobile de détail d’une commande reçue par un restaurant dans Restaurant U. Affiche l’identifiant, les articles avec leurs quantités, le total si disponible, le mode de paiement et les informations de livraison nécessaires à la préparation. Mets en évidence le statut actuel. Propose les actions « Confirmer » et « Refuser », avec une confirmation simple avant le refus. N’ajoute pas de modification de commande, de minuterie, de délai de livraison ou d’action non spécifiée.

## Interface livreur — prompts détaillés

Réutiliser exactement les couleurs, la typographie, les espacements, les formes et les composants des écrans livreur déjà validés. Générer une seule page à la fois, en format mobile, avec une largeur principale de 360 px. Ne montrer que les données réellement disponibles et n’ajouter ni carte, ni itinéraire GPS, ni gain estimé, ni durée d’arrivée.

### 11A. Accueil livreur — propositions

**Contenu attendu :** état de disponibilité du livreur, liste des propositions reçues et état vide. C’est la première page après connexion.

**Prompt Stitch :**

> Crée l’écran mobile principal du livreur dans Restaurant U. Affiche en haut un titre court « Livraisons » et un interrupteur clairement nommé « Disponible » ou « Indisponible ». Sous l’interrupteur, affiche une section compacte « Nouvelles propositions ». Lorsque plusieurs propositions existent, affiche une carte par proposition avec le nom du restaurant, le lieu de livraison, le nombre d’articles et un bouton « Voir ». Si aucune proposition n’est disponible, affiche uniquement un état vide simple : « Aucune proposition pour le moment ». Ajoute une barre de navigation basse avec quatre entrées : « Propositions », « Ma livraison », « Historique » et « Compte ». N’ajoute ni carte, ni gains, ni distance, ni délai estimé. Interface en français, mobile-first, contrastée et facile à utiliser d’une main.

### 11B. Détail d’une proposition

**Contenu attendu :** informations nécessaires pour accepter une livraison et les deux actions accepter/refuser. Refuser doit rester secondaire et explicite.

**Prompt Stitch :**

> Crée l’écran mobile « Détail de proposition » pour le livreur dans Restaurant U. Affiche un titre compact, puis les informations essentielles : restaurant de retrait, emplacement de livraison sur le campus, nombre d’articles et mode de paiement si il est disponible. Place les boutons « Accepter la livraison » comme action principale et « Refuser » comme action secondaire. Si une confirmation est nécessaire pour refuser, utilise une simple fenêtre de confirmation. N’affiche ni carte, ni heure d’arrivée, ni gain calculé, ni informations personnelles inutiles. Conserve la même identité visuelle que les écrans précédents.

### 11C. Livraison active

**Contenu attendu :** commande attribuée, étape actuelle, lieu de retrait, lieu de livraison, montant cash à encaisser et signalement d’un problème.

**Prompt Stitch :**

> Crée l’écran mobile « Ma livraison » pour un livreur dans Restaurant U. Affiche clairement le statut réel de la livraison en haut. Présente seulement les informations nécessaires : restaurant de retrait, lieu de livraison, résumé compact des articles ou leur nombre, mode de paiement et montant cash à encaisser uniquement si le paiement est en espèces. Ajoute une action secondaire « Signaler un problème ». Ne mets aucune carte, aucun itinéraire, aucune heure d’arrivée inventée et aucune action permettant de confirmer la remise avant la saisie du code. Barre de navigation basse avec les mêmes quatre entrées que l’écran précédent.

### 11D. Saisie du code de livraison

**Contenu attendu :** saisie du code communiqué par le client, nombre de tentatives si disponible et confirmation de remise uniquement après validation.

**Prompt Stitch :**

> Crée l’écran mobile de validation de remise pour le livreur dans Restaurant U. Affiche un titre court « Code de livraison », une consigne simple demandant au client de communiquer son code, un champ unique pour saisir les chiffres du code et un bouton principal « Valider ». Si le nombre de tentatives restantes est fourni par le système, affiche-le discrètement. Prévois un état d’erreur court et compréhensible lorsqu’un code est incorrect, sans révéler de détail technique. N’ajoute ni affichage du code attendu, ni confirmation automatique, ni champ inutile.

### 11E. Confirmation de remise

**Contenu attendu :** confirmation que la livraison est terminée après validation réussie du code, puis retour vers les propositions.

**Prompt Stitch :**

> Crée l’écran mobile de confirmation après la remise d’une livraison dans Restaurant U. Affiche uniquement un message clair « Livraison terminée », l’identifiant de la commande s’il est disponible et un bouton principal « Voir les propositions ». Ne montre ni confettis, ni animation décorative, ni montant gagné, ni informations non confirmées. Le style doit rester sobre, compact et cohérent avec les écrans précédents.

### 11F. Signalement d’un problème

**Contenu attendu :** sélection simple du motif du problème, champ facultatif pour une précision courte et confirmation avant la libération de la livraison.

**Prompt Stitch :**

> Crée une bottom sheet mobile pour « Signaler un problème » dans l’application livreur Restaurant U. Propose une liste courte de motifs uniquement si elle est fournie par le système ; sinon affiche un champ texte simple « Que s’est-il passé ? ». Ajoute un bouton secondaire « Annuler » et un bouton principal « Envoyer le problème ». Avant de libérer définitivement la livraison, demander une confirmation simple avec les actions « Retour » et « Confirmer ». Ne demande ni photo, ni appel, ni position GPS.

### 11G. Historique des livraisons

**Contenu attendu :** liste simple des livraisons passées avec le restaurant, la date, le statut et le résumé disponible.

**Prompt Stitch :**

> Crée l’écran mobile « Historique » pour le livreur dans Restaurant U. Affiche une liste verticale compacte des livraisons terminées ou annulées, chacune avec la date si elle est disponible, le nom du restaurant, un statut clair et un identifiant court. Aucun graphique ni tableau de bord ne doit apparaître. Prévois un état vide si aucune livraison n’existe. L’élément doit seulement ouvrir le détail si ce détail existe déjà. Ajoute la barre de navigation basse habituelle.

### 11H. Compte du livreur

**Contenu attendu :** identité courte, état du compte, informations utiles et déconnexion. Pas de gestion financière dans le MVP.

**Prompt Stitch :**

> Crée l’écran mobile « Compte » pour le livreur dans Restaurant U. Affiche uniquement le nom, le statut du compte ou de disponibilité si il est disponible, une action vers l’aide ou le support et un bouton « Se déconnecter ». N’ajoute aucune modification de profil, aucun solde financier, aucun reversement, aucune statistique et aucune promotion. Mets les actions secondaires en dessous d’une présentation courte et sobre. Ajoute la barre de navigation basse habituelle.

## Ordre conseillé dans Stitch

1. Générer la page Connexion et création de compte.
2. Générer l’Accueil, puis le Menu.
3. Générer le Panier, puis Livraison et paiement.
4. Générer Confirmation, Mes commandes et Détail / suivi.
5. Après validation du parcours client, générer les pages restaurant et livreur nécessaires au MVP.
6. Générer ensuite les deux pages de gestion de comptes pour l’admin principal.
7. Vérifier la cohérence visuelle et retirer tout élément ajouté qui ne figure pas dans le périmètre.

## Ordre recommandé pour produire les écrans livreur

1. Accueil — propositions.
2. Détail d’une proposition.
3. Livraison active.
4. Saisie du code de livraison.
5. Confirmation de remise.
6. Signalement d’un problème.
7. Historique des livraisons.
8. Compte du livreur.

Commencer uniquement par **Accueil — propositions**. Valider cette page, puis poursuivre une page à la fois afin de préserver une navigation et une identité visuelle constantes.
