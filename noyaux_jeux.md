Vue : 3/4 un peu comme en iso qui suit la voiture mais qui reste orientée vers le "nord"
Véhicules : arcade, virage lent quand on drift pas, le drift est la mecanique principale pour faire des virages sec
Objectif : On est des flic et il faut arreter une voiture qui s'enfuit
Durée d’une partie : 5 minutes dans un monde fermée
Plateforme cible : PC avec manette pour le controle
Inspiration : Starsky et Hutch PC

## Fiche prototype

### Pitch court

Jeu de course-poursuite arcade en vue 3/4 fixe vers le nord. Le joueur controle une voiture de police et doit arreter un fugitif dans une petite zone fermee avant la fin du chrono. Le drift est la mecanique centrale pour prendre les virages serres, garder la pression et reussir les interceptions.

### Version jouable minimale

- Une voiture de police controlee a la manette.
- Une voiture fugitive controlee par une IA simple.
- Une petite carte fermee avec routes, virages, obstacles et quelques raccourcis.
- Un chrono de 5 minutes.
- Une jauge d'arrestation du fugitif.
- Un ecran de victoire si le fugitif est arrete.
- Un ecran de defaite si le temps est ecoule.

### Regle d'arrestation

Le fugitif possede une jauge d'arrestation. Cette jauge monte quand le joueur reste proche de lui, et elle monte plus vite quand le joueur le percute ou le bloque. Quand la jauge est pleine, la poursuite est terminee et le joueur gagne.

### Gameplay principal

- Acceleration, freinage, direction et frein a main.
- Virages larges possibles sans drift, mais virages serres difficiles.
- Drift indispensable pour suivre le fugitif efficacement.
- Impacts utiles, mais trop de collisions mal controlees font perdre du temps.
- Le joueur doit choisir entre conduite propre, raccourcis et conduite agressive.

### Bonus et armes

Les bonus doivent rendre la poursuite plus fun sans remplacer la conduite. Le joueur doit toujours avoir besoin de bien drifter, bien se placer et rester proche du fugitif.

Pour la premiere demo, il vaut mieux ajouter peu de bonus, mais qu'ils soient tres lisibles :

- Boost moteur : donne une acceleration courte pour rattraper le fugitif apres un mauvais virage.
- Tir de sommation : permet de tirer vers l'avant si la voiture de police est bien alignee derriere le fugitif.
- Pare-chocs renforce : pendant quelques secondes, les impacts remplissent plus vite la jauge d'arrestation.

Le tir ne doit pas detruire directement le fugitif. Il doit plutot le ralentir, augmenter legerement sa jauge d'arrestation ou lui faire perdre un peu de controle. Les munitions doivent etre limitees pour eviter que le joueur gagne seulement en tirant.

Regle recommandee pour le prototype :

- le tir fonctionne seulement vers l'avant ;
- il faut etre proche ou moyennement proche du fugitif ;
- chaque tir reussi ralentit legerement le fugitif ;
- les munitions sont rares ;
- le boost et le tir se recuperent sur la carte ou apres certaines actions reussies.

Objectif des bonus : creer des moments de poursuite spectaculaires, pas transformer le jeu en shooter.

### Style et spectacle

Le jeu doit recompenser le joueur quand il conduit avec panache. Le but n'est pas seulement d'arreter le fugitif, mais de le faire de maniere spectaculaire : drifts propres, poursuite serree, tirs bien places, impacts controles et cascades.

Le score de style peut monter avec :

- Drift long : garder un drift pendant plusieurs secondes.
- Drift serre : passer pres d'un mur ou d'un obstacle pendant un drift.
- Poursuite collee : rester tres proche du fugitif sans le perdre.
- Tir precis : toucher le fugitif avec peu de munitions.
- Interception propre : percuter le fugitif sur le cote sans se retourner ni s'arreter.
- Raccourci risque : prendre un passage dangereux sans collision.
- Combo de poursuite : enchainer drift, proximite, tir et impact dans une courte periode.

Exemples de messages de style :

- "Drift propre"
- "Proximite dangereuse"
- "Tir parfait"
- "Interception musclee"
- "Raccourci ose"
- "Combo poursuite"
- "Arret spectaculaire"

Le score de style peut servir a :

- augmenter le score final ;
- donner une meilleure note en fin de partie ;
- recharger lentement le boost ;
- donner quelques munitions bonus apres un gros combo ;
- encourager le joueur a prendre des risques.

Regle importante : le style ne doit pas etre obligatoire pour gagner. Il doit donner envie de rejouer pour faire une poursuite plus belle, plus rapide et plus impressionnante.

### IA du fugitif

Pour la premiere version, l'IA doit rester simple :

- suivre un circuit ou une suite de points sur la carte ;
- accelerer dans les lignes droites ;
- ralentir avant certains virages ;
- changer parfois de chemin si plusieurs routes existent ;
- essayer de repartir si elle est bloquee.

### Carte de prototype

La premiere carte doit etre petite mais interessante :

- un grand virage large pour apprendre le drift ;
- deux ou trois virages serres ;
- une ligne droite pour prendre de la vitesse ;
- un rond-point ou une place ouverte ;
- quelques obstacles fixes ;
- un ou deux raccourcis risqués.

### Priorites de developpement

1. Faire une voiture agreable a conduire.
2. Ajouter le drift et le frein a main.
3. Creer une carte de test simple.
4. Ajouter le fugitif avec une IA basique.
5. Ajouter la jauge d'arrestation.
6. Ajouter le chrono, la victoire et la defaite.
7. Ajouter un boost simple.
8. Ajouter un tir limite pour ralentir le fugitif.
9. Ajouter un score de style simple.
10. Ajouter les sons, effets de pneus et impacts.
11. Faire tester la demo et ajuster le feeling.

### Ce qu'il ne faut pas faire au debut

- Grande ville ouverte.
- Plusieurs voitures jouables.
- Systeme de degats complexe.
- Multijoueur.
- Garage ou tuning.
- Missions nombreuses.
- Cinematiques ou histoire avancee.

### Objectif de la premiere demo

Obtenir une partie courte, lisible et rejouable ou le joueur comprend rapidement le but, apprend a drifter, rattrape le fugitif et a envie de relancer pour faire une meilleure poursuite.
