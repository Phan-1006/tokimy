# Tokimy

<img src="tokimy.svg" width="128" alt="">

Horloges et widgets de bureau pour Hyprland, avec effet de profondeur : le sujet de votre fond d'écran passe devant l'heure, ou devant n'importe quel autre widget.

*Desktop clocks and widgets for Hyprland with a depth effect. The interface is in French or English, depending on `LANG`.*

![Horloge derrière une montagne, avec la météo et le système](captures/horloge.jpg)

- 6 horloges : classique, empilée, aiguilles, anneau, en toutes lettres, japonaise (kanji à la verticale)
- 6 widgets : météo, système, musique, agenda, contributions GitHub, sorties anime
- vos propres widgets : texte, image ou GIF, résultat d'une commande, conky, fichier QML
- éditeur à la souris : position, taille, police, couleur, opacité, ombre, profondeur
- brouillons à garder, reprendre et renommer : le bureau ne change que si vous cliquez sur « Appliquer »
- couleurs tirées du fond d'écran, qui changent avec lui et restent lisibles selon ce qu'il y a derrière
- galerie de thèmes en ligne, montrés sur votre propre fond d'écran
- thèmes en un seul fichier `.tokimy`

## Installer

Il faut Hyprland, [Quickshell](https://quickshell.org) 0.3 ou plus, Python 3 avec Pillow, et les polices Rubik et Material Symbols Rounded.

```sh
git clone https://github.com/elvisali029-boop/tokimy.git
cd tokimy
./tokimy status        # vérifie ce qui manque
./tokimy installer     # Tokimy dans le menu des applications, et la commande tokimy
./tokimy setup-depth   # facultatif : effet de profondeur (171 Mo + dépendances Python)
./tokimy edit
```

Ensuite, Tokimy s'ouvre depuis le menu des applications (clic droit : afficher ou masquer les widgets). `./tokimy desinstaller` le retire du menu en gardant vos réglages.

Les **mises à jour** se font depuis l'éditeur : Tokimy les cherche toutes les 6 h, prévient par une notification, et Réglages › Tokimy les installe en un clic (jamais par-dessus des fichiers modifiés à la main). Le **modèle de l'effet de profondeur** se télécharge aussi depuis Réglages, sans terminal.

Pour le lancer avec la session, ajoutez `tokimy start` (chemin complet) au démarrage de Hyprland. `tokimy basculer` ouvre ou ferme Tokimy : associez-le à un raccourci clavier.

## Ajouter ses propres widgets

![Heure en toutes lettres, horloge à aiguilles et calendrier fait avec une commande](captures/style.jpg)

Dans l'éditeur, onglet Widgets :

- **Texte** : ce que vous voulez, sur plusieurs lignes.
- **Image, GIF** : le chemin d'une image de l'ordinateur (GIF et WebP animés compris).
- **Commande** : affiche ce qu'écrit une commande, relancée de toutes les secondes à toutes les heures. Exemples : `uptime -p`, `cat ~/notes.txt`, `sensors`. Elle est arrêtée au bout de 30 secondes.
- **Conky** : vos configurations conky, redessinées par Tokimy (voir plus bas).
- **Fichier QML** : pour tout le reste. Placez-le dans `~/.config/tokimy/widgets/`, il apparaît dans l'éditeur. Nom sans espace ni accent ; les tirets s'affichent comme des espaces.

```sh
mkdir -p ~/.config/tokimy/widgets
cp exemples/Compte-a-rebours.qml ~/.config/tokimy/widgets/
```

Un widget QML est un élément visuel ordinaire (pas une fenêtre) qui a sa propre taille. S'il déclare `u` (échelle), `teinte` ou `police`, Tokimy les remplit avec les choix de l'éditeur. Avec `property bool interactif: true`, il reçoit les clics. Après une modification du fichier, relancez Tokimy.

Une commande, un conky ou un fichier QML agit avec vos droits : n'ajoutez que ce que vous comprenez.

## Agenda

Le widget **Agenda** montre vos prochains événements de la semaine, regroupés par jour, avec « dans 25 min » pour le prochain. Il n'y a pas de compte à connecter : dans l'éditeur, onglet Réglages › Agenda, ajoutez une ou plusieurs sources.

- **Adresse iCal** : Google Agenda (Paramètres › votre agenda › « Adresse secrète au format iCal »), Nextcloud, Proton, Outlook, et toute adresse `https://` ou `webcal://`.
- **Fichier `.ics`** ou dossier de fichiers `.ics`.
- **khal** : si khal est installé, un interrupteur ajoute ses agendas.

Les répétitions, les dates sautées, les occurrences déplacées et les fuseaux horaires sont pris en compte. Sans connexion, le dernier état reste affiché. Il faut `python-icalendar` et `python-dateutil` (`./tokimy status` vérifie).

## GitHub

Le widget **GitHub** dessine vos contributions des 26 dernières semaines, aux couleurs du widget (donc du fond d'écran), avec le total de l'année, la série de jours en cours et votre record. Dans Réglages › GitHub, entrez votre nom d'utilisateur : pas de jeton, c'est la même page publique que votre profil. Rafraîchi toutes les heures.

## Pour les otakus

- **Sorties anime** : les prochains épisodes avec le temps restant, à votre heure. Cherchez vos animes dans l'éditeur pour les suivre ; sans liste, le widget montre les sorties les plus attendues.
- **Japonaise** : l'heure et la date en kanji, à la verticale. Il faut une police japonaise, par exemple Noto Sans CJK.
- Le thème **Otaku** de la galerie réunit les deux.

## Conky

Avec [conky](https://github.com/brndnmtthws/conky) installé, ajoutez le widget **Conky** et choisissez une configuration : celles de `~/.config/conky/`, `~/.conky/` et `~/.conkyrc` sont trouvées automatiquement. Un exemple est fourni.

Conky fournit les informations, Tokimy les dessine. Votre conky se déplace et s'agrandit donc comme les autres widgets, avec ombre et effet de profondeur. Votre fichier n'est pas modifié.

- Gérés : textes et variables, couleurs, polices, barres, graphiques, `alignr`, `alignc`, `goto`, `hr`, et l'ancienne syntaxe (avant conky 1.10).
- Pas gérés : dessins Lua/Cairo (anneaux…), `image`, `offset` et `voffset`.

Si le même conky est déjà lancé ailleurs, arrêtez-le pour ne pas le voir en double.

## Widgets déjà installés

L'onglet « Déjà là » liste les widgets Quickshell posés sur votre bureau (dans `~/.config/quickshell/`). Pour chacun :

- **Modifier** : déplacer, agrandir ou masquer chaque bloc à la souris.
- **Supprimer** : il ne s'affiche plus, même au démarrage. Rien n'est effacé, **Remettre** le fait revenir.
- **Comme à l'origine** : enlève toutes les modifications de Tokimy.

Les mêmes actions existent en commandes : `tokimy existants`, `modifier`, `retirer`, `remettre`, `origine`.

Pour modifier un widget, Tokimy ajoute deux lignes marquées « ajouté par Tokimy » à son code et un dossier `tokimy_retouche`. Une copie complète est d'abord gardée dans `~/.local/share/tokimy/sauvegardes/`. Les réglages sont dans `~/.config/tokimy/retouches/`.

Limites : Quickshell seulement (conky a son propre widget, eww n'est pas géré), et fenêtres qui couvrent l'écran. Si vous changez beaucoup la structure du widget, ses modifications peuvent s'appliquer au mauvais bloc.

## Masquer d'autres widgets

Si vous avez déjà des widgets Quickshell, Tokimy peut les fermer pendant qu'il est ouvert, puis les relancer quand il se ferme. Quitter l'éditeur ferme alors aussi Tokimy ; `tokimy start` l'affiche sans l'éditeur.

```sh
./tokimy masquer nom-de-config autre-config   # noms utilisés avec qs -c
./tokimy masquer --aucun                      # ne plus rien masquer
```

## Éditeur

![L'éditeur ouvert à droite, avec l'horloge sélectionnée](captures/editeur.jpg)

| Geste | Effet |
|---|---|
| Glisser | déplacer (aimanté au centre) |
| Molette | changer la taille |
| Flèches, Maj + flèches | déplacer de 1 ou 10 pixels |
| Suppr | supprimer |
| Ctrl + P | aperçu sans l'éditeur, clic ou Échap pour revenir |
| Ctrl + S | garder en brouillon |
| Ctrl + Z | annuler |
| Échap | fermer l'éditeur (les widgets restent, sauf si Tokimy en masque d'autres : il se ferme et les remet) |
| Ctrl + Q | quitter Tokimy |

Tout ce que vous faites dans l'éditeur est un brouillon. **Appliquer** le met sur le bureau. Si vous fermez sans appliquer, Tokimy demande quoi faire : appliquer, garder en brouillon, ne pas appliquer ou continuer. C'est pareil quand vous modifiez un widget déjà installé.

### Brouillons

L'onglet **Brouillons** garde autant de bureaux que vous voulez, sans rien changer au vôtre. Chacun est montré en miniature et peut être modifié, renommé, copié ou supprimé. Pour en utiliser un, ouvrez-le puis cliquez sur **Appliquer**.

Si vous ouvrez un brouillon alors qu'un autre travail est en cours, ce travail est mis de côté dans la liste. Un brouillon garde les widgets, images et commandes compris, mais pas les réglages (ville, agenda…). Tout reste dans `~/.local/share/tokimy/brouillons.json`.

## Couleurs

Tokimy tire jusqu'à cinq teintes du fond d'écran. Sans widget sélectionné, **Accorder au fond d'écran** les applique à tout le bureau : *Discret* (presque blanc ou noir), *Une couleur* ou *Multicolore*. Pour un seul widget, choisissez une pastille « Du fond ».

Quand le fond change, les couleurs suivent. Chaque teinte est éclaircie ou assombrie selon ce qu'il y a derrière le widget. *Blanc*, *Noir* et les couleurs tapées à la main ne bougent pas, ni les couleurs écrites dans une configuration conky.

## Fond d'écran

Détecté avec Caelestia, awww/swww et hyprpaper. Sinon, indiquez l'image dans Réglages.
Testé seulement avec Caelestia pour l'instant.

## Thèmes

![La galerie de thèmes](captures/galerie.jpg)

L'onglet Thèmes ouvre la **galerie** : chaque thème y est montré sur votre fond d'écran. **Essayer** le met dans le brouillon, Ctrl + Z l'enlève. Si le sujet de votre photo cachait un widget, l'effet de profondeur est retiré pour lui.

Pour partager le vôtre : *Mes thèmes*, enregistrez, puis **Partager**. GitHub s'ouvre avec le thème déjà rempli. Voir [galerie/](galerie/README.md).

`tokimy export mon-theme.tokimy` et `tokimy import mon-theme.tokimy` pour échanger des fichiers sans passer par la galerie.

Un thème ne contient que des réglages, jamais de code : tout champ inconnu est ignoré à l'import. La ville, le fond d'écran, les images, les commandes, les conky et les widgets personnels ne sont pas exportés. À l'import, ceux que vous avez déjà sont gardés. Vos textes, eux, font partie du thème.

## Vie privée

L'adresse d'un agenda est secrète : elle reste dans votre `config.json`, ne s'affiche jamais en entier et n'entre jamais dans un thème. Seul le serveur de l'agenda la reçoit, pour envoyer vos événements, gardés en cache dans `~/.cache/tokimy/agenda/`.

Le widget GitHub n'envoie que votre nom d'utilisateur à github.com ; il n'est pas mis dans les thèmes.

Le widget Sorties anime, s'il est posé, envoie à [AniList](https://anilist.co) vos recherches et la liste des animes suivis ; les affiches viennent aussi de son site. Cette liste ne fait pas partie des thèmes.

La météo n'envoie rien tant qu'aucune ville n'est choisie. Ensuite, le nom cherché et les coordonnées partent chez Open-Meteo (ou MET Norway en secours). La galerie est téléchargée depuis GitHub à l'ouverture de l'éditeur. Partager un thème envoie à GitHub son contenu, textes compris. Le détourage et le choix des couleurs se font sur votre ordinateur.

## Organisation

- `shell/` : interface Quickshell. `Tokimy.qml` contient l'état, `Hote.qml` place un widget, un fichier par horloge ou widget.
- `retouche/` : module ajouté aux widgets existants pour les modifier.
- `scripts/` : fond d'écran, détourage, météo, système, thèmes, galerie.
- `galerie/` : les thèmes en ligne. `index.json` est refait par GitHub à chaque ajout.
- Nouveau widget intégré : un fichier QML avec `u` (échelle), `teinte` et `police`, une ligne dans `catalogue` (`Tokimy.qml`) et son type dans `TYPES` (`scripts/theme.py`).

## Participer

Première version, essayée sur un seul ordinateur (CachyOS, Hyprland avec Caelestia) : les retours sur d'autres configurations sont bienvenus.

Travaillez sur une branche et ouvrez une pull request vers `main`.

## Licence

[GPL-3.0](LICENSE)

Photo des captures : [Cervin au coucher du soleil](https://commons.wikimedia.org/wiki/File:Matterhorn_sunset_2016_%28Unsplash%29.jpg), CC0.
