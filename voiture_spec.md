# Specification voiture joueur

## Role de la voiture

La voiture de police est l'element central du jeu. Le plaisir doit venir en premier de sa conduite : accelerer, glisser, corriger sa trajectoire, prendre des risques et rester proche du fugitif.

Le comportement vise un style arcade, lisible et nerveux, pas une simulation realiste.

## Objectif de sensation

La voiture doit etre :

- facile a comprendre en quelques secondes ;
- amusante meme seule sur une carte vide ;
- lourde juste assez pour donner du poids aux virages ;
- capable de drifter facilement ;
- difficile a maitriser parfaitement a haute vitesse ;
- reactive a la manette ;
- spectaculaire dans les virages, impacts et poursuites.

Le joueur doit sentir que le drift est la bonne solution pour prendre les virages serres.

## Camera et orientation

- Vue 3/4 proche d'une vue isometrique.
- La camera suit la voiture.
- La camera reste orientee vers le nord et ne tourne pas avec la voiture.
- Le joueur voit assez loin devant pour anticiper le fugitif et les virages.
- La voiture doit rester legerement sous le centre de l'ecran pour laisser de la place devant.

## Controle manette

Controle recommande :

- Stick gauche : direction.
- Gachette droite : acceleration.
- Gachette gauche : frein / marche arriere si la voiture est presque arretee.
- Bouton face bas : frein a main / drift.
- Bouton face droit : tir de sommation.
- Bouton face gauche : boost.
- Bouton haut ou Start : pause.

Le controle doit rester confortable avec une seule logique : regarder la route, tourner, drifter, poursuivre.

## Direction

La voiture tourne lentement quand elle roule vite sans drifter.

Comportement voulu :

- a basse vitesse, la voiture tourne facilement ;
- a vitesse moyenne, elle tourne correctement ;
- a haute vitesse, elle tourne large ;
- avec le frein a main, elle peut prendre un virage serre en drift.

La direction doit etre plus permissive que realiste. Le joueur doit pouvoir corriger une erreur sans perdre totalement le controle.

## Acceleration et vitesse

La voiture doit accelerer rapidement, mais pas atteindre sa vitesse maximale instantanement.

Comportement voulu :

- depart assez nerveux ;
- bonne reprise apres un virage ;
- vitesse maximale suffisante pour rendre la poursuite tendue ;
- perte de vitesse moderee pendant un drift ;
- grosse perte de vitesse en cas de collision frontale.

La vitesse doit toujours rester lisible avec la camera 3/4.

## Freinage

Le frein normal sert a ralentir proprement.

Comportement voulu :

- freinage stable ;
- pas de tete-a-queue avec le frein normal seul ;
- si la voiture est presque arretee, le frein peut devenir marche arriere ;
- le frein normal est utile pour preparer certains virages, mais moins important que le drift.

## Drift

Le drift est la mecanique principale de la conduite.

Activation :

- le joueur maintient le bouton de frein a main ;
- si la voiture a assez de vitesse, l'arriere decroche ;
- la voiture glisse lateralement tout en gardant une direction controlable.

Comportement voulu :

- entree en drift rapide et lisible ;
- angle de drift facile a declencher ;
- possibilite de tenir le drift pendant un virage ;
- sortie de drift progressive quand le joueur relache le frein a main ;
- petite perte de vitesse pendant le drift ;
- grosse perte de vitesse si l'angle devient trop extreme ou si le joueur percute un obstacle.

Le drift doit permettre :

- de prendre des virages serres ;
- de rester proche du fugitif ;
- de charger le score de style ;
- de preparer une interception.

## Etats de conduite

La voiture peut etre pensee avec ces etats :

- Conduite normale : acceleration, freinage et virages larges.
- Drift : glisse controlee avec angle plus fort.
- Recuperation : retour progressif a l'adherence apres un drift.
- Collision : perte temporaire de controle selon la force de l'impact.
- Bloquee : si la voiture est coincee ou retournee, possibilite de reset.

Ces etats peuvent aider a organiser le script Godot.

## Collisions

Les collisions doivent etre spectaculaires mais pas trop punitives.

Comportement voulu :

- petit choc : ralentit legerement et secoue la voiture ;
- choc lateral : peut aider a pousser le fugitif ;
- choc frontal : grosse perte de vitesse ;
- choc contre decor : ralentit fortement, mais le joueur peut repartir vite ;
- collision avec le fugitif : augmente la jauge d'arrestation.

Le jeu doit eviter que le joueur reste bloque longtemps contre un mur.

## Interaction avec le fugitif

La voiture de police doit pouvoir arreter le fugitif par pression et contact.

Actions utiles :

- rester proche du fugitif ;
- percuter le fugitif sur le cote ;
- le pousser contre un mur ou un obstacle ;
- le ralentir avec un tir ;
- utiliser le boost pour combler l'ecart.

La meilleure conduite doit combiner drift, positionnement et impact controle.

## Tir de sommation

Le tir est une aide, pas le coeur du jeu.

Comportement voulu :

- tir vers l'avant de la voiture ;
- munitions limitees ;
- precision importante ;
- effet principal : ralentir legerement le fugitif ou augmenter un peu sa jauge d'arrestation ;
- pas de destruction directe du fugitif par les tirs seuls.

Le tir doit recompenser un bon alignement derriere le fugitif.

## Boost

Le boost sert a creer des retours spectaculaires dans la poursuite.

Comportement voulu :

- acceleration forte mais courte ;
- controle un peu plus difficile pendant le boost ;
- utile en ligne droite ou en sortie de drift ;
- recharge possible avec le score de style ou des bonus sur la carte.

Le boost ne doit pas etre permanent.

## Score de style lie a la voiture

La voiture genere du style quand le joueur conduit avec risque et maitrise.

Actions qui donnent du style :

- drift long ;
- drift proche d'un obstacle ;
- poursuite tres proche du fugitif ;
- tir precis ;
- impact lateral propre ;
- raccourci pris sans collision ;
- enchainement drift + boost + interception.

Le style doit encourager la belle conduite sans empecher de gagner simplement.

## Feedbacks visuels et sonores

La voiture doit donner beaucoup de retour au joueur.

Feedbacks importants :

- fumee des pneus pendant le drift ;
- traces de pneus au sol ;
- son de crissement en drift ;
- bruit moteur qui monte avec l'acceleration ;
- choc visuel et sonore lors des collisions ;
- petite vibration camera lors des gros impacts ;
- sirene ou gyrophare pour renforcer le role de police ;
- effet visuel court pendant le boost ;
- flash ou son sec lors d'un tir.

## Parametres a ajuster dans Godot

Liste de variables utiles a exposer dans l'inspecteur :

- vitesse_max ;
- acceleration ;
- freinage ;
- force_direction ;
- direction_min_vitesse ;
- adherence_normale ;
- adherence_drift ;
- force_drift ;
- perte_vitesse_drift ;
- force_boost ;
- duree_boost ;
- recul_collision ;
- multiplicateur_impact_fugitif ;
- munitions_max ;
- delai_entre_tirs.

Ces parametres permettront de tester rapidement plusieurs sensations sans reecrire le code.

## Priorite de developpement voiture

1. Faire avancer, tourner et freiner la voiture.
2. Ajouter une camera 3/4 fixe nord.
3. Ajouter le drift au frein a main.
4. Ajuster la vitesse et la direction jusqu'a ce que la conduite soit amusante seule.
5. Ajouter collisions simples et reset si bloque.
6. Ajouter boost.
7. Ajouter tir de sommation.
8. Ajouter feedbacks visuels et sonores.
9. Connecter drift, boost, tir et collisions au score de style.

## Test de validation

La voiture est prete pour le prototype si :

- conduire sur une carte vide est deja agreable ;
- un virage serre est plus fun en drift qu'en freinage classique ;
- le joueur peut corriger une erreur sans frustration ;
- les collisions ralentissent sans casser le rythme ;
- le boost donne envie de tenter des actions risquees ;
- le tir aide la poursuite sans la remplacer ;
- la manette donne une sensation naturelle.
