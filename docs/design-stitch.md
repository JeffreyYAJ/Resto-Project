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

## Ordre conseillé dans Stitch

1. Générer la page Connexion et création de compte.
2. Générer l’Accueil, puis le Menu.
3. Générer le Panier, puis Livraison et paiement.
4. Générer Confirmation, Mes commandes et Détail / suivi.
5. Vérifier la cohérence visuelle et retirer tout élément ajouté qui ne figure pas dans le périmètre.
