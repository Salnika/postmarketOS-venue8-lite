# Spécifications — postmarketOS Venue8 Lite

## 1. Résumé du projet

**Nom de travail :** `pmOS Venue8 Lite`  
**Cible matérielle :** Dell Venue 8 Pro / tablette tactile x86_64 Intel Atom  
**Base actuelle :** postmarketOS Generic x86_64 EFI System  
**Objectif :** créer une image postmarketOS custom, fiable, fluide, légère et adaptée à un usage tactile sur Dell Venue 8 Pro.

Le projet ne vise pas à créer une distribution indépendante. L’objectif est de produire une variante maintenable de postmarketOS basée sur `generic-x86_64`, enrichie par une configuration spécifique Dell Venue 8 Pro.

La priorité est :

1. fiabilité ;
2. performance ;
3. fluidité tactile ;
4. simplicité de maintenance ;
5. absence de superflu ;
6. ergonomie tablette ;
7. possibilité de reproduire l’image facilement.

## 2. Philosophie générale

La tablette Dell Venue 8 Pro est un matériel ancien, contraint en RAM, CPU et stockage. La stratégie ne doit donc pas être de reproduire une expérience tablette moderne complète, mais de construire une interface sobre, stable et réactive.

Le système doit éviter :

- les animations inutiles ;
- les services en arrière-plan non essentiels ;
- les shells graphiques lourds ;
- les indexeurs ;
- les stores graphiques ;
- les surcouches cosmétiques ;
- les dépendances difficiles à maintenir ;
- les optimisations agressives qui diminuent la stabilité.

Le système doit privilégier :

- Wayland ;
- une interface tactile stable ;
- un clavier virtuel utilisable ;
- des composants simples ;
- des paquets standards postmarketOS/Alpine ;
- une configuration reproductible ;
- un chemin de retour en cas de bug graphique ou boot cassé.

## 3. Décision d’architecture

### 3.1 Approche retenue

L’approche recommandée est :

```txt
postmarketOS generic-x86_64
+ configuration Intel/OEM
+ Phosh minimal
+ Squeekboard
+ zram
+ services réduits
+ package custom device-dell-venue8pro-custom
+ scripts de diagnostic
```

Cette approche est préférable à un fork complet de postmarketOS.

### 3.2 Pourquoi ne pas forker postmarketOS

Un fork complet augmenterait fortement la charge de maintenance :

- suivi des mises à jour Alpine/postmarketOS ;
- sécurité ;
- rebuilds fréquents ;
- gestion des paquets ;
- risque de divergence ;
- difficulté à upstreamer les corrections.

Le bon niveau de customisation est un package local et une configuration reproductible.

### 3.3 Niveau de customisation visé

Le projet doit produire :

- une liste de paquets minimale ;
- un profil `pmbootstrap` documenté ;
- un package local `device-dell-venue8pro-custom` ;
- une configuration système ;
- une configuration UI ;
- un layout clavier ;
- un script de healthcheck ;
- une checklist de tests ;
- une procédure de build.

## 4. Contraintes matérielles attendues

La Dell Venue 8 Pro existe en plusieurs variantes. La spec doit rester compatible avec les variantes proches, mais les réglages finaux devront être validés sur la machine réelle.

Points à vérifier :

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

Contraintes probables :

- CPU Intel Atom Bay Trail ou génération proche ;
- GPU Intel intégré via `i915`;
- RAM limitée ;
- stockage eMMC ;
- écran tactile 8 pouces ;
- possible UEFI 32-bit avec CPU 64-bit selon modèle ;
- Wi-Fi/Bluetooth parfois dépendant de firmware propriétaire ;
- audio potentiellement fragile selon chipset ;
- rotation automatique dépendante des capteurs ;
- suspend potentiellement instable.

## 5. Objectifs fonctionnels

### 5.1 Objectifs obligatoires

Le système doit permettre :

- boot fiable ;
- login graphique tactile ;
- Wi-Fi fonctionnel ;
- tactile fonctionnel ;
- clavier virtuel utilisable ;
- navigation fluide dans l’interface ;
- accès terminal ;
- gestion luminosité ;
- mise en veille testable ;
- récupération en cas de problème graphique ;
- installation/reconstruction reproductible.

### 5.2 Objectifs importants

Le système devrait permettre :

- rotation écran ;
- son fonctionnel ;
- autonomie correcte ;
- clavier virtuel avec layout français adapté ;
- layout clavier terminal ;
- monitoring simple ;
- backup/restauration de configuration ;
- SSH activable à la demande ;
- mode debug.

### 5.3 Objectifs non prioritaires

Les éléments suivants ne sont pas prioritaires pour la V1 :

- caméra ;
- Bluetooth ;
- accélération vidéo parfaite ;
- store graphique ;
- Flatpak ;
- environnement bureautique complet ;
- animations ;
- thèmes complexes ;
- multitâche avancé ;
- expérience utilisateur proche iPad/Android.

## 6. Objectifs non fonctionnels

### 6.1 Fiabilité

Le système doit :

- booter de manière répétable ;
- conserver une entrée boot de secours ;
- éviter les paramètres kernel risqués par défaut ;
- documenter les modifications ;
- limiter les scripts magiques ;
- pouvoir revenir à une configuration générique.

### 6.2 Performance

Le système doit :

- limiter l’usage RAM ;
- limiter les services au démarrage ;
- activer zram ;
- éviter les shells lourds ;
- éviter les indexeurs ;
- éviter les stores applicatifs ;
- éviter les effets visuels ;
- éviter le lancement automatique de navigateurs ou apps lourdes.

### 6.3 Fluidité

La fluidité dépendra principalement de :

- choix du shell graphique ;
- nombre de services ;
- mémoire disponible ;
- accélération GPU `i915` ;
- absence d’animations ;
- clavier virtuel réactif ;
- scaling raisonnable.

### 6.4 Maintenabilité

Le projet doit être versionnable dans un repo :

```txt
venue8-lite/
├── README.md
├── docs/
│   ├── specs.md
│   ├── hardware-inventory.md
│   ├── test-plan.md
│   └── troubleshooting.md
├── packages/
│   └── device-dell-venue8pro-custom/
├── configs/
│   ├── sysctl/
│   ├── modprobe/
│   ├── phosh/
│   ├── squeekboard/
│   └── openrc/
├── scripts/
│   ├── collect-hardware-info.sh
│   ├── venue8-healthcheck.sh
│   ├── venue8-apply-tweaks.sh
│   └── venue8-backup-config.sh
└── build/
    ├── pmbootstrap.md
    └── package-list.txt
```

## 7. Choix de l’interface graphique

### 7.1 Choix recommandé : Phosh

Le shell recommandé est :

```txt
Phosh + phoc + squeekboard
```

Raisons :

- conçu pour les écrans tactiles ;
- compatible Wayland ;
- intégration naturelle avec Squeekboard ;
- plus léger qu’un GNOME Shell complet ;
- mieux adapté à une tablette ancienne que Plasma Mobile dans ce contexte ;
- déjà bien intégré dans l’écosystème postmarketOS.

### 7.2 Alternatives évaluées

#### Plasma Mobile

Avantages :

- interface moderne ;
- bonne expérience tactile ;
- écosystème KDE.

Inconvénients :

- plus lourd ;
- plus d’animations ;
- plus de services ;
- plus de complexité ;
- risque de moins bonne fluidité sur matériel ancien.

Décision : non retenu pour V1.

#### GNOME Shell

Avantages :

- bonne cohérence tactile ;
- mature ;
- applications GTK bien intégrées.

Inconvénients :

- trop lourd ;
- consommation RAM importante ;
- animations nombreuses ;
- peu adapté à une tablette Atom ancienne.

Décision : non retenu.

#### Sway

Avantages :

- léger ;
- performant ;
- très configurable ;
- excellent pour usage clavier/terminal.

Inconvénients :

- expérience tactile moins prête à l’emploi ;
- intégration clavier virtuel à construire ;
- ergonomie tablette moins naturelle ;
- plus de configuration manuelle.

Décision : intéressant pour un profil “debug/hacker”, mais non retenu comme UI principale.

## 8. Clavier virtuel

### 8.1 Choix recommandé : Squeekboard

Squeekboard est retenu comme clavier virtuel principal.

Objectifs :

- clavier tactile fiable ;
- layout français ;
- layout terminal ;
- touches assez grandes pour écran 8 pouces ;
- latence minimale ;
- pas d’autocorrection lourde ;
- possibilité de layout custom YAML.

### 8.2 Layouts à créer

Créer au minimum :

```txt
fr-tablet.yaml
terminal-tablet.yaml
```

#### Layout `fr-tablet`

Objectif :

- saisie quotidienne ;
- grandes touches ;
- accès rapide aux accents ;
- touche Entrée large ;
- touche Backspace large ;
- chiffres accessibles rapidement.

#### Layout `terminal-tablet`

Objectif :

- usage shell ;
- accès à `/`, `\`, `|`, `~`, `-`, `_`, `.`, `:`;
- touches `Esc`, `Tab`, `Ctrl`;
- flèches directionnelles si possible ;
- layout compact mais utilisable.

### 8.3 Emplacement recommandé

Les layouts utilisateur doivent être placés dans un dossier versionné puis installés au bon emplacement par le package custom ou par un script post-install.

Structure recommandée :

```txt
configs/squeekboard/
├── fr-tablet.yaml
└── terminal-tablet.yaml
```

## 9. Paquets système

### 9.1 Paquets de base recommandés

Liste initiale :

```txt
postmarketos-ui-phosh
squeekboard
device-generic-x86_64-intel
oem-intel
linux-firmware-i915
mesa-dri-gallium
mesa-egl
mesa-gles
networkmanager
iwd
zram-init
brightnessctl
iio-sensor-proxy
pipewire
wireplumber
alsa-utils
evtest
libinput
htop
nano
openssh
```

`openssh` peut être installé mais désactivé par défaut.

### 9.2 Paquets à éviter par défaut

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
bluetooth stack complète si non utilisée
suite bureautique
apps lourdes au démarrage
```

### 9.3 Navigateurs

Le navigateur n’est pas prioritaire dans la V1.

Options :

- Firefox ESR ou Firefox si besoin réel ;
- navigateur léger si disponible et stable ;
- aucun navigateur par défaut dans l’image minimale.

Décision recommandée :

```txt
ne pas installer de navigateur lourd dans l’image minimale
```

L’installer ensuite selon usage.

## 10. Services

### 10.1 Services nécessaires

```txt
networkmanager
dbus
seatd ou équivalent selon stack
pipewire/wireplumber si audio validé
zram-init
```

### 10.2 Services optionnels

```txt
sshd
bluetooth
iio-sensor-proxy
```

### 10.3 Services à désactiver si présents

```sh
doas rc-update del cups default
doas rc-update del avahi-daemon default
doas rc-update del bluetooth default
```

À n’appliquer que si les services existent et ne sont pas nécessaires.

## 11. Optimisations mémoire

### 11.1 zram

zram doit être activé.

Objectif :

```txt
zram-size = 50% RAM
algorithm = lz4 ou lzo
swappiness = 100
```

### 11.2 sysctl recommandé

Créer :

```txt
/etc/sysctl.d/99-venue8pro.conf
```

Contenu initial :

```conf
vm.swappiness=100
vm.vfs_cache_pressure=50
kernel.nmi_watchdog=0
```

Ces paramètres doivent être testés avant inclusion définitive.

## 12. Optimisations graphiques

### 12.1 Accélération GPU

Le système doit utiliser le pilote Intel `i915`.

À vérifier :

```sh
dmesg | grep -Ei 'i915|drm|kms'
glxinfo | grep -Ei 'opengl|renderer'
```

### 12.2 Paramètres à éviter

Éviter par défaut :

```txt
nomodeset
```

`nomodeset` doit rester réservé au mode de secours, car il peut dégrader fortement l’expérience graphique.

### 12.3 Animations

Désactiver les animations GTK/GNOME si possible :

```sh
gsettings set org.gnome.desktop.interface enable-animations false
```

Créer un script qui applique ce réglage dans la session utilisateur.

## 13. Gestion de l’énergie

### 13.1 Objectif V1

L’objectif V1 n’est pas d’obtenir une autonomie parfaite, mais une stabilité correcte.

Priorités :

1. éviter les freezes ;
2. éviter les pertes de tactile après veille ;
3. éviter les pertes de Wi-Fi après veille ;
4. réduire ensuite la consommation.

### 13.2 Suspend

Tester :

```sh
loginctl suspend
```

Puis vérifier :

```sh
dmesg | tail -100
journalctl -b | grep -Ei 'suspend|resume|i915|wifi|touch'
```

### 13.3 Kernel parameter optionnel

En cas d’instabilité Bay Trail :

```txt
intel_idle.max_cstate=1
```

Ne pas appliquer par défaut. Ce paramètre peut améliorer la stabilité sur certaines machines, mais peut augmenter la consommation.

## 14. Rotation et capteurs

### 14.1 Objectif

La rotation automatique est souhaitable mais pas bloquante en V1.

### 14.2 Paquet

```txt
iio-sensor-proxy
```

### 14.3 Tests

```sh
monitor-sensor
```

Si la rotation automatique n’est pas fiable, prévoir :

- orientation fixe portrait ;
- orientation fixe paysage ;
- raccourci manuel de rotation.

## 15. Audio

### 15.1 Objectif V1

L’audio est important mais ne doit pas bloquer la première image.

### 15.2 Stack recommandée

```txt
pipewire
wireplumber
alsa-utils
```

### 15.3 Tests

```sh
aplay -l
speaker-test -c 2
wpctl status
```

## 16. Wi-Fi

### 16.1 Objectif

Wi-Fi stable après boot et après veille.

### 16.2 Stack recommandée

```txt
NetworkManager + iwd
```

Alternative :

```txt
NetworkManager + wpa_supplicant
```

### 16.3 Tests

```sh
ip link
nmcli device
nmcli radio wifi
dmesg | grep -Ei 'wifi|wlan|firmware|brcm|rtl|ath|iwlwifi'
```

## 17. Boot et récupération

### 17.1 Entrées de boot

Prévoir deux entrées :

```txt
Venue8 normal
Venue8 safe mode
```

### 17.2 Mode normal

Sans paramètre risqué.

Exemple :

```txt
quiet
```

### 17.3 Mode safe

Objectif : récupérer la main en cas de bug graphique.

Exemple :

```txt
nomodeset 3
```

Le mode safe n’est pas destiné à l’usage quotidien.

## 18. Package custom

### 18.1 Nom

```txt
device-dell-venue8pro-custom
```

### 18.2 Rôle

Ce package doit :

- déclarer la configuration device custom ;
- installer les fichiers de configuration ;
- ajouter les scripts de diagnostic ;
- installer les layouts Squeekboard ;
- documenter les réglages appliqués ;
- ne pas remplacer inutilement les paquets upstream.

### 18.3 Structure proposée

```txt
packages/device-dell-venue8pro-custom/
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
│   ├── usr/
│   │   ├── local/
│   │   │   └── bin/
│   │   │       ├── venue8-healthcheck
│   │   │       ├── venue8-collect-info
│   │   │       └── venue8-apply-user-settings
│   │   └── share/
│   │       └── squeekboard/
│   │           └── keyboards/
│   │               ├── fr-tablet.yaml
│   │               └── terminal-tablet.yaml
│   └── README.venue8pro
```

### 18.4 Règles

Le package ne doit pas :

- patcher agressivement le kernel ;
- supprimer des composants critiques ;
- masquer les erreurs de boot ;
- appliquer des paramètres expérimentaux sans documentation ;
- rendre le système dépendant d’un script non versionné.

## 19. `deviceinfo`

Le fichier `deviceinfo` devra être ajusté après inventaire complet de la tablette.

Objectifs :

- identifier proprement le device ;
- conserver la compatibilité generic-x86_64 ;
- ne pas mentir sur les fonctionnalités ;
- documenter les limites.

Exemple de base à affiner :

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

Les valeurs exactes doivent être validées sur la machine.

## 20. Scripts

### 20.1 `venue8-collect-info`

Objectif : collecter l’inventaire matériel.

```sh
#!/bin/sh
set -eu

OUT="${1:-venue8-hardware-info.txt}"

{
  echo "=== OS ==="
  cat /etc/os-release || true

  echo
  echo "=== Kernel ==="
  uname -a

  echo
  echo "=== CPU ==="
  grep 'model name' /proc/cpuinfo | head -1 || true

  echo
  echo "=== EFI ==="
  cat /sys/firmware/efi/fw_platform_size 2>/dev/null || echo "no EFI info"

  echo
  echo "=== Memory ==="
  free -h

  echo
  echo "=== Block devices ==="
  lsblk

  echo
  echo "=== PCI ==="
  lspci -nn || true

  echo
  echo "=== USB ==="
  lsusb || true

  echo
  echo "=== APK relevant packages ==="
  apk info | grep -E 'oem|intel|firmware|phosh|squeekboard|mesa|pipewire|wireplumber' || true

  echo
  echo "=== Deviceinfo ==="
  cat /etc/deviceinfo || true

  echo
  echo "=== Dmesg relevant ==="
  dmesg | grep -Ei 'i915|baytrail|byt|firmware|touch|goodix|silead|elan|wifi|bluetooth|audio|sst|drm|kms' || true
} > "$OUT"

echo "Wrote $OUT"
```

### 20.2 `venue8-healthcheck`

Objectif : vérifier rapidement l’état système.

```sh
#!/bin/sh
set -eu

echo "=== CPU ==="
grep 'model name' /proc/cpuinfo | head -1 || true

echo
echo "=== RAM ==="
free -h

echo
echo "=== EFI ==="
cat /sys/firmware/efi/fw_platform_size 2>/dev/null || echo "no EFI info"

echo
echo "=== GPU / DRM ==="
dmesg | grep -Ei 'i915|drm|kms' | tail -40 || true

echo
echo "=== Touch devices ==="
libinput list-devices | grep -Ei 'touch|tablet|screen' -A8 || true

echo
echo "=== Network ==="
ip link
nmcli device 2>/dev/null || true

echo
echo "=== Audio ==="
wpctl status 2>/dev/null || true
aplay -l 2>/dev/null || true

echo
echo "=== Sensors ==="
timeout 3 monitor-sensor 2>/dev/null || true
```

### 20.3 `venue8-apply-user-settings`

Objectif : appliquer les réglages utilisateur non globaux.

```sh
#!/bin/sh
set -eu

if command -v gsettings >/dev/null 2>&1; then
  gsettings set org.gnome.desktop.interface enable-animations false || true
fi
```

## 21. Procédure de build

### 21.1 Préparation

Installer `pmbootstrap`.

Initialiser :

```sh
pmbootstrap init
```

Choix recommandés :

```txt
vendor: generic
device: x86_64
user interface: phosh
```

### 21.2 Paquets additionnels

Ajouter :

```sh
pmbootstrap install --add oem-intel,device-generic-x86_64-intel,linux-firmware-i915,zram-init,brightnessctl,iio-sensor-proxy,evtest,libinput,pipewire,wireplumber,alsa-utils
```

Selon les versions, certains paquets peuvent être déjà inclus ou porter un nom légèrement différent.

### 21.3 Build image

```sh
pmbootstrap install
```

Puis générer/flasher selon la méthode retenue pour la tablette.

## 22. Procédure d’installation progressive sur système existant

Comme la tablette possède déjà postmarketOS Generic x86_64 EFI System, il faut d’abord valider la customisation sur l’installation existante.

### 22.1 Vérifier OEM Intel

```sh
apk info | grep -E 'oem|intel'
```

Installer si nécessaire :

```sh
doas apk add oem-intel device-generic-x86_64-intel linux-firmware-i915
```

### 22.2 Installer stack UI

```sh
doas apk add postmarketos-ui-phosh squeekboard
```

### 22.3 Installer outils

```sh
doas apk add zram-init brightnessctl iio-sensor-proxy evtest libinput pipewire wireplumber alsa-utils htop nano
```

### 22.4 Activer zram

```sh
doas rc-update add zram-init boot
```

### 22.5 Appliquer sysctl

```sh
doas mkdir -p /etc/sysctl.d
doas tee /etc/sysctl.d/99-venue8pro.conf >/dev/null <<'EOF'
vm.swappiness=100
vm.vfs_cache_pressure=50
kernel.nmi_watchdog=0
EOF
```

### 22.6 Désactiver animations

Depuis la session utilisateur :

```sh
gsettings set org.gnome.desktop.interface enable-animations false
```

## 23. Plan de test

### 23.1 Tests boot

- boot à froid 5 fois ;
- reboot 5 fois ;
- extinction complète ;
- démarrage après charge ;
- démarrage sur batterie.

Succès :

- aucun blocage ;
- pas d’écran noir permanent ;
- login accessible ;
- tactile utilisable.

### 23.2 Tests tactile

- tap simple ;
- double tap ;
- scroll ;
- drag ;
- clavier virtuel ;
- saisie de texte longue ;
- saisie terminal.

Succès :

- aucune perte tactile ;
- clavier responsive ;
- pas de latence excessive.

### 23.3 Tests Wi-Fi

- connexion réseau ;
- reconnexion après reboot ;
- reconnexion après veille ;
- test ping ;
- téléchargement paquet.

Commandes :

```sh
nmcli device
ping -c 5 postmarketos.org
doas apk update
```

### 23.4 Tests GPU

- session Phosh ;
- rotation si activée ;
- lancement terminal ;
- navigation interface ;
- absence de tearing visible ;
- pas de crash compositor.

Commandes :

```sh
dmesg | grep -Ei 'i915|drm|kms|error|fail'
```

### 23.5 Tests mémoire

- RAM au boot ;
- RAM après 10 minutes ;
- RAM après ouverture terminal/clavier ;
- comportement sous pression mémoire.

Commandes :

```sh
free -h
zramctl
htop
```

### 23.6 Tests suspend

- suspend manuel ;
- reprise après 30 secondes ;
- reprise après 5 minutes ;
- Wi-Fi après reprise ;
- tactile après reprise ;
- audio après reprise.

Commandes :

```sh
loginctl suspend
journalctl -b | grep -Ei 'suspend|resume|i915|wifi|touch'
```

### 23.7 Tests audio

- sortie audio ;
- volume ;
- reprise audio après veille.

Commandes :

```sh
wpctl status
speaker-test -c 2
```

## 24. Critères d’acceptation V0

La V0 est acceptée si :

- la tablette boote correctement ;
- Phosh démarre ;
- le tactile fonctionne ;
- Squeekboard fonctionne ;
- Wi-Fi fonctionne ;
- zram est actif ;
- les animations sont désactivées ;
- aucun service lourd inutile n’est actif ;
- un script de diagnostic fonctionne ;
- le système reste utilisable après reboot.

## 25. Critères d’acceptation V1

La V1 est acceptée si :

- l’installation est reproductible ;
- la liste de paquets est documentée ;
- le package custom existe ;
- les scripts sont installés ;
- le layout clavier custom est installé ;
- la configuration sysctl est installée ;
- le système passe le plan de test boot/tactile/Wi-Fi/mémoire ;
- un mode safe boot existe ou est documenté.

## 26. Critères d’acceptation V2

La V2 est acceptée si :

- le package custom peut être rebuild avec pmbootstrap ;
- l’image peut être reconstruite depuis un repo propre ;
- la documentation permet de réinstaller sans connaissance implicite ;
- les bugs connus sont listés ;
- les choix kernel sont documentés ;
- les réglages expérimentaux sont optionnels.

## 27. Roadmap

### Phase 0 — Inventaire

Objectif : connaître exactement la tablette.

Livrables :

- `hardware-inventory.md`;
- logs `dmesg`;
- liste paquets ;
- état tactile/Wi-Fi/audio/suspend.

### Phase 1 — Stabilisation système existant

Objectif : transformer l’installation Generic actuelle en base propre.

Livrables :

- Phosh fonctionnel ;
- Squeekboard fonctionnel ;
- zram actif ;
- services inutiles désactivés ;
- scripts diagnostic installés.

### Phase 2 — Reproductibilité

Objectif : documenter et automatiser.

Livrables :

- repo `venue8-lite`;
- package list ;
- scripts ;
- config versionnée ;
- procédure install.

### Phase 3 — Package custom

Objectif : formaliser la customisation.

Livrables :

- `device-dell-venue8pro-custom`;
- `APKBUILD`;
- `deviceinfo`;
- layouts clavier ;
- sysctl ;
- scripts.

### Phase 4 — Image custom

Objectif : build complet via pmbootstrap.

Livrables :

- image bootable ;
- instructions flash/install ;
- checklist validation.

### Phase 5 — Polish minimal

Objectif : améliorer l’expérience sans alourdir.

Livrables :

- layout clavier final ;
- scaling validé ;
- orientation validée ;
- raccourcis utiles ;
- fond d’écran simple ;
- thème sobre.

## 28. Risques

### 28.1 UEFI 32-bit

Risque : certaines variantes nécessitent une gestion particulière du boot.

Mitigation :

- vérifier `fw_platform_size`;
- conserver une clé USB de secours ;
- documenter l’entrée boot ;
- ne pas supprimer l’entrée Generic fonctionnelle.

### 28.2 Suspend instable

Risque : freeze, perte Wi-Fi, perte tactile.

Mitigation :

- suspend non bloquant en V1 ;
- test manuel ;
- option `intel_idle.max_cstate=1` uniquement si nécessaire ;
- documenter les effets batterie/chauffe.

### 28.3 Audio difficile

Risque : chipset audio Intel/SST problématique.

Mitigation :

- ne pas bloquer la V1 ;
- tester PipeWire/WirePlumber ;
- documenter ALSA ;
- garder logs.

### 28.4 Clavier virtuel insuffisant

Risque : Squeekboard layout smartphone trop petit/inadapté.

Mitigation :

- layout YAML custom ;
- layout terminal dédié ;
- touches agrandies ;
- tests de saisie réelle.

### 28.5 Surcharge RAM

Risque : Phosh + apps peuvent consommer trop.

Mitigation :

- zram ;
- pas d’app lourde par défaut ;
- pas de navigateur au boot ;
- services réduits ;
- monitoring RAM.

## 29. Backlog technique

### Priorité haute

- inventaire matériel ;
- confirmer modèle exact ;
- vérifier EFI 32/64 ;
- installer/valider `oem-intel`;
- installer/valider Phosh ;
- installer/valider Squeekboard ;
- activer zram ;
- créer scripts de diagnostic ;
- tester Wi-Fi/tactile/reboot.

### Priorité moyenne

- créer layout Squeekboard custom ;
- config scaling ;
- rotation manuelle/auto ;
- audio ;
- suspend ;
- package custom.

### Priorité basse

- thème graphique ;
- fond d’écran ;
- navigateur ;
- Bluetooth ;
- caméra ;
- contribution upstream.

## 30. Commandes de référence

### Inventaire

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

### Installation paquets

```sh
doas apk add oem-intel device-generic-x86_64-intel linux-firmware-i915
doas apk add postmarketos-ui-phosh squeekboard
doas apk add zram-init brightnessctl iio-sensor-proxy evtest libinput
doas apk add pipewire wireplumber alsa-utils
```

### Services

```sh
rc-update show
doas rc-update add zram-init boot
```

### Diagnostic

```sh
dmesg | grep -Ei 'i915|drm|kms'
libinput list-devices
nmcli device
zramctl
free -h
wpctl status
```

## 31. Références

- postmarketOS pmbootstrap documentation: https://docs.postmarketos.org/pmbootstrap/main/index.html
- postmarketOS deviceinfo reference: https://docs.postmarketos.org/pmaports/main/deviceinfo-reference.html
- postmarketOS Generic x86_64 OEM Intel note: https://postmarketos.org/edge/2024/01/09/generic_x86_64_oem/
- postmarketOS Phosh wiki: https://wiki.postmarketos.org/wiki/Phosh
- Squeekboard documentation: https://world.pages.gitlab.gnome.org/Phosh/squeekboard/
