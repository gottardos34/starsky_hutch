# Specification camera

## Role

La camera doit rendre la conduite lisible, confortable et spectaculaire. Elle suit la voiture de police sans tourner avec elle, pour garder une orientation stable vers le nord.

## Vue

- Vue 3/4 proche d'une vue isometrique.
- Camera placee en hauteur et legerement en arriere de la voiture.
- Orientation fixe vers le nord.
- La voiture reste visible en permanence.
- Le joueur doit voir assez loin devant pour anticiper virages, obstacles et fugitif.

## Comportement de suivi

- La camera suit la position de la voiture avec un leger lissage.
- Elle ne doit pas coller brutalement aux mouvements.
- Elle doit rester stable pendant les drifts.
- Elle peut avancer legerement dans la direction de la vitesse pour montrer plus de route.
- La voiture peut etre legerement sous le centre de l'ecran pour laisser plus d'espace devant.

## Sensation souhaitee

- Lisible avant spectaculaire.
- Aucun mouvement qui donne le mal de mer.
- Le drift doit etre visible sans que la camera tourne.
- Les impacts peuvent provoquer une petite secousse courte.
- Le boost peut eloigner tres legerement la camera ou augmenter le champ de vision.

## Contraintes

- Ne pas tourner avec la voiture.
- Ne pas zoomer trop fort pendant l'action.
- Ne pas cacher la voiture derriere des decors.
- Ne pas rendre les virages difficiles a lire.
- Garder une camera simple pour le prototype.

## Parametres a exposer

- distance_camera ;
- hauteur_camera ;
- decalage_avant ;
- vitesse_suivi ;
- anticipation_vitesse ;
- intensite_secousse ;
- duree_secousse ;
- fov_normal ;
- fov_boost.

## Test de validation

La camera est bonne si :

- on comprend toujours ou va la voiture ;
- on voit les virages avant d'y arriver ;
- le drift reste agreable a regarder ;
- la poursuite du fugitif reste lisible ;
- la camera ne gene jamais le controle.
