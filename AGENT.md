# AGENT.md — postmarketOS Venue8 Lite

Ce fichier décrit comment travailler dans ce repo `pmaports` pour créer une variante custom de postmarketOS adaptée à la Dell Venue 8 Pro.

L’objectif n’est pas de forker postmarketOS en distribution indépendante. L’objectif est de travailler proprement dans `pmaports`, avec une branche dédiée, un package custom maintenable, et une image basée sur `generic-x86_64`.

## 1. Contexte du projet

Matériel cible :

```txt
Dell Venue 8 Pro
Tablette tactile Intel x86_64
Base actuelle : postmarketOS Generic x86_64 EFI System
```

Objectifs prioritaires :

```txt
1. fiabilité
2. performance
3. fluidité
4. interface tactile utilisable
5. clavier virtuel performant
6. absence de packages superflus
7. configuration reproductible
```

Choix techniques recommandés :

```txt
Base device : generic-x86_64
Base Intel : device-generic-x86_64-intel + oem-intel
UI : Phosh
Compositor : phoc
Clavier virtuel : Squeekboard
Mémoire : zram
Build tool : pmbootstrap
Repo de travail : pmaports
```

## 2. Rôle des repos postmarketOS

Ne pas confondre `pmaports` et `pmbootstrap`.

```txt
pmaports    = repo à modifier
pmbootstrap = outil de build/install
```

`pmaports` contient les recettes de paquets postmarketOS : `APKBUILD`, devices, kernels, UI, packages OEM, configs et scripts.

`pmbootstrap` sert à :

- initialiser l’environnement ;
- gérer les chroots ;
- builder les packages ;
- générer les images ;
- installer/flasher postmarketOS ;
- pointer vers un clone local de `pmaports`.

Le développement de cette variante Dell Venue 8 Pro doit donc se faire dans ce repo `pmaports`, pas dans le repo `pmbootstrap`.

## 3. Hypothèse de départ

On part du principe que le repo `pmaports` est déjà cloné.

Exemple d’emplacement possible :

```sh
./src/pmaports-venue8
```

Vérifier que `pmbootstrap` utilise bien ce clone :

```sh
pmbootstrap config aports
```

Si ce n’est pas le bon chemin :

```sh
pmbootstrap config aports ./src/pmaports-venue8
```

Ou lors d’une initialisation propre :

```sh
pmbootstrap init --aports ./src/pmaports-venue8
```

## 4. Branche de travail

Créer une branche dédiée :

```sh
git checkout -b venue8-lite
```

Nom recommandé :

```txt
venue8-lite
```

Ne pas travailler directement sur `main` ou `master`.

## 5. Stratégie de développement

La stratégie recommandée est progressive.

Ne pas copier tout `device-generic-x86_64`.

Ne pas créer tout de suite un fork complet du device générique.

Créer plutôt un package complémentaire :

```txt
device-dell-venue8pro-custom
```

Ce package doit dépendre de la base générique Intel et ajouter uniquement ce qui est spécifique à la Dell Venue 8 Pro.

## 6. Emplacement du package custom

Créer le package ici :

```txt
device/testing/device-dell-venue8pro-custom/
```

Structure recommandée :

```txt
device/testing/device-dell-venue8pro-custom/
├── APKBUILD
├── deviceinfo
├── post-install
├── files/
│   ├── etc/
│   │   ├── sysctl.d/
│   │   │   └── 99-venue8pro.conf
│   │   ├── modprobe.d/
│   │   │   └── venue8pro.conf
│   │   └── profile.d/
│   │       └── venue8pro.sh
│   └── usr/
│       ├── local/
│       │   └── bin/
│       │       ├── venue8-healthcheck
│       │       ├── venue8-collect-info
│       │       └── venue8-apply-user-settings
│       └── share/
│           └── squeekboard/
│               └── keyboards/
│                   ├── fr-tablet.yaml
│                   └── terminal-tablet.yaml
└── README.md
```

## 7. Rôle du package `device-dell-venue8pro-custom`

Le package doit :

- ajouter les réglages Dell Venue 8 Pro ;
- installer les scripts de diagnostic ;
- installer les layouts Squeekboard custom ;
- ajouter les réglages sysctl ;
- documenter les choix ;
- dépendre des paquets Intel/generic nécessaires ;
- rester simple et maintenable.

Le package ne doit pas :

- remplacer inutilement `device-generic-x86_64` ;
- patcher agressivement le kernel ;
- appliquer des paramètres expérimentaux par défaut ;
- supprimer des composants critiques ;
- masquer les erreurs ;
- transformer le repo en fork difficile à maintenir.

## 8. Base de dépendances recommandée

Le package custom doit viser une base de dépendances comme :

```txt
device-generic-x86_64
device-generic-x86_64-intel
oem-intel
postmarketos-ui-phosh
squeekboard
zram-init
linux-firmware-i915
mesa-dri-gallium
mesa-egl
mesa-gles
networkmanager
iwd
brightnessctl
iio-sensor-proxy
pipewire
wireplumber
alsa-utils
evtest
libinput
```

Certains noms peuvent varier selon l’état courant de `pmaports`. Vérifier avec :

```sh
pmbootstrap search <package-name>
```

Ou dans le repo :

```sh
find . -name APKBUILD | grep '<package-name>'
```

## 9. Paquets à éviter par défaut

Ne pas ajouter par défaut :

```txt
plasma-mobile
gnome-shell
gnome-software
discover
flatpak
packagekit
tracker
baloo
cups
avahi
suite bureautique
apps lourdes
navigateurs lourds au démarrage
```

Le principe est : rien qui ne sert pas directement à l’expérience tablette minimale.

## 10. UI retenue

Le choix UI principal est :

```txt
Phosh + phoc + Squeekboard
```

Raisons :

- interface tactile cohérente ;
- intégration native avec Squeekboard ;
- plus léger qu’un GNOME Shell complet ;
- plus sobre que Plasma Mobile ;
- plus simple à rendre utilisable sur tablette que Sway.

Alternatives non prioritaires :

```txt
Plasma Mobile : trop lourd pour V1
GNOME Shell : trop lourd pour cette tablette
Sway : intéressant pour debug/hacker mode, pas pour UI principale
```

## 11. Clavier virtuel

Le clavier virtuel principal est :

```txt
Squeekboard
```

Créer deux layouts :

```txt
fr-tablet.yaml
terminal-tablet.yaml
```

Objectifs du layout `fr-tablet.yaml` :

- touches grandes ;
- usage tactile confortable ;
- accents accessibles ;
- touche Backspace large ;
- touche Entrée large ;
- accès rapide aux chiffres.

Objectifs du layout `terminal-tablet.yaml` :

- accès à `/`, `\`, `|`, `~`, `-`, `_`, `.`, `:`;
- touches `Esc`, `Tab`, `Ctrl`;
- saisie shell utilisable sans clavier physique.

## 12. Réglages performance

Activer zram.

Fichier à installer :

```txt
/etc/sysctl.d/99-venue8pro.conf
```

Contenu initial recommandé :

```conf
vm.swappiness=100
vm.vfs_cache_pressure=50
kernel.nmi_watchdog=0
```

Ces réglages sont raisonnables pour une machine avec peu de RAM, mais doivent être validés avec des tests réels.

## 13. Réglages à ne pas appliquer par défaut

Ne pas appliquer par défaut :

```txt
intel_idle.max_cstate=1
nomodeset
```

`intel_idle.max_cstate=1` peut aider en cas de freeze/suspend instable sur certains Bay Trail, mais peut augmenter la consommation et la chauffe.

`nomodeset` doit être réservé à une entrée de boot de secours, car il peut casser ou fortement dégrader les performances graphiques.

## 14. Mode de boot recommandé

Prévoir deux entrées :

```txt
Venue8 normal
Venue8 safe mode
```

Mode normal :

```txt
quiet
```

Mode safe :

```txt
nomodeset 3
```

Le mode safe est uniquement destiné à récupérer la main en cas de problème graphique.

## 15. Scripts à fournir

### 15.1 `venue8-collect-info`

Objectif : collecter l’inventaire matériel.

Doit produire un fichier avec :

- OS ;
- kernel ;
- CPU ;
- EFI 32/64 ;
- RAM ;
- stockage ;
- PCI ;
- USB ;
- paquets pertinents ;
- `/etc/deviceinfo` ;
- logs `dmesg` filtrés.

### 15.2 `venue8-healthcheck`

Objectif : vérifier l’état courant :

- CPU ;
- RAM ;
- EFI ;
- GPU/DRM ;
- tactile ;
- réseau ;
- audio ;
- capteurs ;
- zram.

### 15.3 `venue8-apply-user-settings`

Objectif : appliquer les réglages de session utilisateur :

```sh
gsettings set org.gnome.desktop.interface enable-animations false
```

Seulement si `gsettings` est disponible.

## 16. Commandes d’inventaire matériel

À exécuter sur la tablette :

```sh
cat /proc/cpuinfo | grep 'model name' | head -1
cat /sys/firmware/efi/fw_platform_size 2>/dev/null
free -h
lsblk
lspci -nn
lsusb
cat /etc/deviceinfo
apk info | grep -E 'oem|intel|firmware|phosh|squeekboard'
dmesg | grep -Ei 'i915|baytrail|byt|firmware|touch|goodix|silead|elan|wifi|bluetooth|audio|sst'
```

Ces sorties doivent être sauvegardées dans :

```txt
docs/hardware-inventory.md
```

## 17. Build du package

Depuis le repo `pmaports` :

```sh
pmbootstrap build device-dell-venue8pro-custom
```

Si le package ne build pas :

1. lire l’erreur complète ;
2. vérifier l’`APKBUILD` ;
3. vérifier les chemins dans `source` ;
4. vérifier les permissions des scripts ;
5. ne pas contourner avec des hacks silencieux.

## 18. Installation avec le package custom

Pour générer une image avec le package custom :

```sh
pmbootstrap install --add device-dell-venue8pro-custom
```

Selon le workflow exact, on peut aussi installer progressivement sur le système déjà existant, mais la cible finale doit rester reproductible par `pmbootstrap`.

## 19. Workflow de commits

Faire des commits petits et explicites.

Exemples :

```txt
device-dell-venue8pro-custom: add initial package
device-dell-venue8pro-custom: add sysctl tuning
device-dell-venue8pro-custom: add healthcheck scripts
device-dell-venue8pro-custom: add squeekboard layouts
docs: add Dell Venue 8 Pro install notes
docs: add hardware inventory template
```

Éviter :

```txt
misc fixes
wip
update stuff
test
big changes
```

## 20. Règles de modification

Avant de modifier un fichier existant de `pmaports`, se demander :

```txt
Est-ce vraiment spécifique à la Dell Venue 8 Pro ?
Est-ce que ça casse potentiellement d’autres devices ?
Peut-on le faire dans le package custom à la place ?
Est-ce testable ?
Est-ce documenté ?
```

Par défaut, préférer ajouter un package custom plutôt que modifier un package générique.

## 21. Règles pour l’agent IA

Quand un agent travaille dans ce repo, il doit respecter ces règles :

1. ne pas partir du principe que le modèle exact de Venue 8 Pro est connu ;
2. ne pas inventer de paramètres kernel ;
3. ne pas supprimer de fichiers upstream sans raison ;
4. ne pas copier tout `device-generic-x86_64` sauf justification forte ;
5. privilégier un package complémentaire ;
6. garder le système minimal ;
7. documenter chaque réglage ;
8. rendre les changements reproductibles ;
9. toujours prévoir un retour arrière ;
10. ne pas optimiser au détriment de la fiabilité.

## 22. Ordre de travail recommandé

### Étape 1 — vérifier la base

```sh
git status
pmbootstrap config aports
pmbootstrap status
```

### Étape 2 — créer la branche

```sh
git checkout -b venue8-lite
```

### Étape 3 — créer le package

```sh
mkdir -p device/testing/device-dell-venue8pro-custom
```

### Étape 4 — ajouter l’APKBUILD minimal

Créer :

```txt
device/testing/device-dell-venue8pro-custom/APKBUILD
```

### Étape 5 — ajouter les fichiers

Créer :

```txt
deviceinfo
post-install
files/etc/sysctl.d/99-venue8pro.conf
files/usr/local/bin/venue8-healthcheck
files/usr/local/bin/venue8-collect-info
```

### Étape 6 — builder

```sh
pmbootstrap build device-dell-venue8pro-custom
```

### Étape 7 — tester sur tablette

Ne valider une modification qu’après test réel ou justification claire.

## 23. Exemple d’`APKBUILD` de départ

À adapter selon les conventions exactes du repo courant :

```sh
# Maintainer: Alex Matic <salnikoff.a@gmail.com>
pkgname=device-dell-venue8pro-custom
pkgver=0.1
pkgrel=0
pkgdesc="Dell Venue 8 Pro custom configuration for postmarketOS"
url="https://postmarketos.org"
arch="x86_64"
license="MIT"
depends="
	device-generic-x86_64
	device-generic-x86_64-intel
	oem-intel
	postmarketos-ui-phosh
	squeekboard
	zram-init
	linux-firmware-i915
	mesa-dri-gallium
	mesa-egl
	mesa-gles
	networkmanager
	iwd
	brightnessctl
	iio-sensor-proxy
	pipewire
	wireplumber
	alsa-utils
	evtest
	libinput
"
source="
	deviceinfo
	post-install
	99-venue8pro.conf
	venue8-healthcheck
	venue8-collect-info
"
options="!check"

package() {
	install -Dm644 "$srcdir/deviceinfo" \
		"$pkgdir/etc/deviceinfo"

	install -Dm755 "$srcdir/post-install" \
		"$pkgdir/usr/lib/postmarketos/post-install.d/venue8pro-custom"

	install -Dm644 "$srcdir/99-venue8pro.conf" \
		"$pkgdir/etc/sysctl.d/99-venue8pro.conf"

	install -Dm755 "$srcdir/venue8-healthcheck" \
		"$pkgdir/usr/local/bin/venue8-healthcheck"

	install -Dm755 "$srcdir/venue8-collect-info" \
		"$pkgdir/usr/local/bin/venue8-collect-info"
}

sha512sums="
SKIP  deviceinfo
SKIP  post-install
SKIP  99-venue8pro.conf
SKIP  venue8-healthcheck
SKIP  venue8-collect-info
"
```

Remarque : `SKIP` est acceptable pour une première itération locale, mais il faudra générer des checksums propres si le package doit être partagé ou upstreamé.

## 24. Exemple de `deviceinfo` initial

À ne pas considérer comme définitif tant que l’inventaire matériel n’est pas fait.

```sh
deviceinfo_format_version="0"
deviceinfo_name="Dell Venue 8 Pro Custom"
deviceinfo_manufacturer="Dell"
deviceinfo_codename="dell-venue8pro-custom"
deviceinfo_arch="x86_64"
deviceinfo_keyboard="false"
deviceinfo_external_storage="false"
deviceinfo_screen_width="800"
deviceinfo_screen_height="1280"
```

Les dimensions et capacités doivent être validées sur la tablette réelle.

## 25. Tests d’acceptation minimum

Avant de considérer une version comme utilisable :

```txt
- boot à froid OK
- reboot OK
- Phosh démarre
- tactile OK
- Squeekboard OK
- Wi-Fi OK
- zram actif
- pas de service lourd inutile
- scripts de diagnostic OK
- retour arrière possible
```

Commandes utiles :

```sh
free -h
zramctl
rc-update show
dmesg | grep -Ei 'i915|drm|kms|error|fail'
libinput list-devices
nmcli device
wpctl status
```

## 26. Documentation à maintenir

Créer ou maintenir :

```txt
docs/hardware-inventory.md
docs/install.md
docs/test-plan.md
docs/troubleshooting.md
docs/known-issues.md
```

## 27. Sources utiles

- pmaports.git wiki : https://wiki.postmarketos.org/wiki/Pmaports.git
- pmaports GitLab : https://gitlab.postmarketos.org/postmarketOS/pmaports
- pmbootstrap documentation : https://docs.postmarketos.org/pmbootstrap/main/index.html
- deviceinfo reference : https://docs.postmarketos.org/pmaports/main/deviceinfo-reference.html
- Generic x86_64 wiki : https://wiki.postmarketos.org/wiki/Generic_x86_64_(generic-x86_64)
- Squeekboard documentation : https://world.pages.gitlab.gnome.org/Phosh/squeekboard/

## 28. Décision finale

Toujours garder cette direction :

```txt
Ne pas créer une distro custom lourde.
Créer une variante postmarketOS propre, minimaliste et reproductible.
S’appuyer sur generic-x86_64.
Ajouter seulement ce qui est nécessaire à la Dell Venue 8 Pro.
Prioriser la fiabilité avant toute optimisation.
```