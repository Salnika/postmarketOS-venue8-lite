# INIT.md — Bootstrap du projet postmarketOS Venue8 Lite

Ce document explique comment initialiser le projet **pmOS Venue8 Lite** depuis un dossier vide contenant uniquement :

```txt
specs-pmos-venue8-lite.md
AGENT.md
```

Le but est de guider un agent IA ou un développeur pour transformer ce dossier de départ en environnement de travail complet permettant :

1. de récupérer `pmaports` ;
2. de travailler depuis macOS ;
3. d’utiliser Docker comme environnement Linux pour `pmbootstrap` ;
4. de créer le package custom `device-dell-venue8pro-custom` ;
5. de générer une image postmarketOS ;
6. d’exporter l’image dans `out/` ;
7. de flasher l’image depuis un PC Windows.

## Note d'implémentation actuelle

La convention de ce repo est maintenant verrouillée sur les chemins locaux
suivants :

```txt
src/pmaports-venue8/  # clone pmaports
out/                 # artefacts flashables
scripts/             # commandes Docker/pmbootstrap
docs/                # inventaire, tests, dépannage
```

Les exemples historiques qui mentionnent `pmaports/` à la racine doivent être
lus comme `src/pmaports-venue8/` pour cette implémentation.

## 1. Hypothèse de départ

Le dossier initial ressemble à ceci :

```txt
venue8-lite/
├── AGENT.md
└── specs-pmos-venue8-lite.md
```

Ce dossier n’est pas encore un clone de `pmaports`.

Il sert de dossier projet principal.

## 2. Architecture finale recommandée

L’agent doit créer cette structure :

```txt
venue8-lite/
├── AGENT.md
├── INIT.md
├── specs-pmos-venue8-lite.md
├── README.md
├── Dockerfile.pmbootstrap
├── docker-compose.yml
├── scripts/
│   ├── pmos-shell.sh
│   ├── pmos-init.sh
│   ├── pmos-status.sh
│   ├── pmos-build-package.sh
│   ├── pmos-build-image.sh
│   ├── pmos-export.sh
│   └── pmos-clean.sh
├── out/
│   └── .gitkeep
└── pmaports/
    ├── device/
    ├── main/
    ├── community/
    ├── testing/
    └── ...
```

Le repo `pmaports` doit être cloné dans le sous-dossier :

```txt
venue8-lite/pmaports/
```

Cette organisation permet de garder :

- les specs projet à la racine ;
- les scripts Docker à la racine ;
- le clone upstream dans `pmaports/` ;
- les images générées dans `out/`.

## 3. Rôles des éléments

### 3.1 Racine du projet

La racine `venue8-lite/` contient les fichiers propres au projet :

```txt
AGENT.md
INIT.md
specs-pmos-venue8-lite.md
Dockerfile.pmbootstrap
docker-compose.yml
scripts/
out/
```

### 3.2 `pmaports/`

Le dossier `pmaports/` contient le repo officiel postmarketOS `pmaports`.

C’est là que seront ajoutés ou modifiés les packages postmarketOS.

Le package custom doit être créé ici :

```txt
pmaports/device/testing/device-dell-venue8pro-custom/
```

### 3.3 `out/`

Le dossier `out/` sert à récupérer les images générées.

L’objectif final est d’obtenir un fichier du type :

```txt
out/postmarketOS-venue8-lite.img
out/postmarketOS-venue8-lite.img.xz
```

Ce fichier sera copié vers un PC Windows pour être flashé avec balenaEtcher ou Rufus.

## 4. Pré-requis sur macOS

Installer :

- Docker Desktop ;
- Git ;
- un éditeur : VSCode, Cursor, Zed ou équivalent ;
- suffisamment d’espace disque.

Prévoir au minimum :

```txt
30 Go libres pour tests simples
60 Go ou plus recommandé pour builds confortables
```

Vérifier Docker :

```sh
docker --version
docker compose version
```

## 5. Initialisation du dossier projet

Depuis le dossier `venue8-lite/` :

```sh
mkdir -p scripts out
touch out/.gitkeep
```

Créer un `.gitignore` à la racine du projet :

```sh
cat > .gitignore <<'EOF'
# Build outputs
out/*
!out/.gitkeep

# Docker / local state
.docker/
.cache/
.tmp/

# pmbootstrap local outputs if copied here
*.img
*.img.xz
*.tar
*.tar.xz

# macOS
.DS_Store

# Editors
.vscode/
.idea/
EOF
```

## 6. Cloner `pmaports`

Depuis la racine `venue8-lite/` :

```sh
git clone https://gitlab.postmarketos.org/postmarketOS/pmaports.git pmaports
```

Créer une branche de travail :

```sh
cd pmaports
git checkout -b venue8-lite
cd ..
```

Vérifier :

```sh
test -d pmaports/device && echo "pmaports OK"
```

## 7. Ajouter `AGENT.md` dans `pmaports`

Le fichier `AGENT.md` existe déjà à la racine du projet.

L’agent doit le copier dans le repo `pmaports`, pour que les instructions soient visibles depuis le contexte de travail principal :

```sh
cp AGENT.md pmaports/AGENT.md
```

Puis commit dans `pmaports` :

```sh
cd pmaports
git add AGENT.md
git commit -m "docs: add Venue 8 Pro agent instructions"
cd ..
```

## 8. Créer le Dockerfile

Créer à la racine du projet :

```txt
Dockerfile.pmbootstrap
```

Contenu :

```Dockerfile
FROM debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/home/builder/.local/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    binfmt-support \
    bzip2 \
    ca-certificates \
    coreutils \
    curl \
    dosfstools \
    e2fsprogs \
    file \
    git \
    kmod \
    openssl \
    parted \
    python3 \
    python3-pip \
    python3-venv \
    qemu-user-static \
    rsync \
    sudo \
    tar \
    util-linux \
    xz-utils \
    build-essential \
    shellcheck \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash builder \
    && echo "builder ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/builder \
    && chmod 0440 /etc/sudoers.d/builder

USER builder
WORKDIR /home/builder

RUN git clone --depth=1 https://gitlab.postmarketos.org/postmarketOS/pmbootstrap.git /home/builder/pmbootstrap \
    && mkdir -p /home/builder/.local/bin \
    && ln -sf /home/builder/pmbootstrap/pmbootstrap.py /home/builder/.local/bin/pmbootstrap

WORKDIR /work
```

## 9. Créer `docker-compose.yml`

Créer à la racine :

```txt
docker-compose.yml
```

Contenu :

```yaml
services:
  pmbootstrap:
    build:
      context: .
      dockerfile: Dockerfile.pmbootstrap
    container_name: venue8-pmbootstrap
    privileged: true
    working_dir: /work/pmaports
    volumes:
      - ./pmaports:/work/pmaports
      - ./out:/work/out
      - pmbootstrap-work:/home/builder/.local/var/pmbootstrap
      - pmbootstrap-cache:/home/builder/.cache
    environment:
      - PATH=/home/builder/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
    stdin_open: true
    tty: true

volumes:
  pmbootstrap-work:
  pmbootstrap-cache:
```

Notes importantes :

- le repo `pmaports` est monté dans `/work/pmaports` ;
- le dossier `out` est monté dans `/work/out` ;
- l’état de `pmbootstrap` est gardé dans des volumes Docker ;
- le container est en mode `privileged`, nécessaire pour limiter les blocages liés aux opérations de build/image.

## 10. Créer les scripts projet

### 10.1 `scripts/pmos-shell.sh`

```sh
cat > scripts/pmos-shell.sh <<'EOF'
#!/bin/sh
set -eu

docker compose run --rm pmbootstrap bash
EOF

chmod +x scripts/pmos-shell.sh
```

### 10.2 `scripts/pmos-init.sh`

```sh
cat > scripts/pmos-init.sh <<'EOF'
#!/bin/sh
set -eu

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap init --aports /work/pmaports
'
EOF

chmod +x scripts/pmos-init.sh
```

Pendant `pmbootstrap init`, choisir :

```txt
Vendor: generic
Device codename: x86_64
User interface: phosh
```

Si `pmbootstrap` demande plus de détails, garder les choix simples et proches de la configuration generic x86_64.

### 10.3 `scripts/pmos-status.sh`

```sh
cat > scripts/pmos-status.sh <<'EOF'
#!/bin/sh
set -eu

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap status
  echo
  echo "aports:"
  pmbootstrap config aports
'
EOF

chmod +x scripts/pmos-status.sh
```

### 10.4 `scripts/pmos-build-package.sh`

```sh
cat > scripts/pmos-build-package.sh <<'EOF'
#!/bin/sh
set -eu

PACKAGE="${1:-device-dell-venue8pro-custom}"

docker compose run --rm pmbootstrap sh -lc "
  pmbootstrap build \"$PACKAGE\"
"
EOF

chmod +x scripts/pmos-build-package.sh
```

Usage :

```sh
./scripts/pmos-build-package.sh
```

Ou :

```sh
./scripts/pmos-build-package.sh device-dell-venue8pro-custom
```

### 10.5 `scripts/pmos-build-image.sh`

```sh
cat > scripts/pmos-build-image.sh <<'EOF'
#!/bin/sh
set -eu

EXTRA_PACKAGE="${1:-device-dell-venue8pro-custom}"

docker compose run --rm pmbootstrap sh -lc "
  pmbootstrap install --add \"$EXTRA_PACKAGE\"
"
EOF

chmod +x scripts/pmos-build-image.sh
```

Usage :

```sh
./scripts/pmos-build-image.sh
```

### 10.6 `scripts/pmos-export.sh`

```sh
cat > scripts/pmos-export.sh <<'EOF'
#!/bin/sh
set -eu

mkdir -p out

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap export

  echo
  echo "Available exports:"
  find /tmp/postmarketOS-export -maxdepth 2 \( -type f -o -type l \) -print || true

  echo
  echo "Copying export candidates to /work/out..."
  find /tmp/postmarketOS-export -maxdepth 2 \( -type f -o -type l \) \
    \( -name "*.img" -o -name "*.img.xz" -o -name "*.tar" -o -name "*.tar.xz" -o -name "*.boot.img" \) \
    -exec cp -L {} /work/out/ \; || true
'

echo
echo "Files in ./out:"
ls -lh out || true
EOF

chmod +x scripts/pmos-export.sh
```

### 10.7 `scripts/pmos-clean.sh`

```sh
cat > scripts/pmos-clean.sh <<'EOF'
#!/bin/sh
set -eu

docker compose run --rm pmbootstrap sh -lc '
  pmbootstrap zap
'
EOF

chmod +x scripts/pmos-clean.sh
```

Attention : `pmbootstrap zap` supprime l’état de build `pmbootstrap`. Utiliser seulement si nécessaire.

## 11. Construire l’image Docker

Depuis la racine du projet :

```sh
docker compose build
```

Tester :

```sh
./scripts/pmos-shell.sh
```

Dans le container :

```sh
pmbootstrap --version
exit
```

## 12. Initialiser pmbootstrap

Depuis macOS, à la racine du projet :

```sh
./scripts/pmos-init.sh
```

Choix recommandés :

```txt
Vendor: generic
Device codename: x86_64
User interface: phosh
```

Vérifier :

```sh
./scripts/pmos-status.sh
```

## 13. Créer le package custom

Créer le dossier :

```sh
mkdir -p pmaports/device/testing/device-dell-venue8pro-custom
mkdir -p pmaports/device/testing/device-dell-venue8pro-custom/files/etc/sysctl.d
mkdir -p pmaports/device/testing/device-dell-venue8pro-custom/files/etc/modprobe.d
mkdir -p pmaports/device/testing/device-dell-venue8pro-custom/files/usr/local/bin
mkdir -p pmaports/device/testing/device-dell-venue8pro-custom/files/usr/share/squeekboard/keyboards
```

Le package doit être créé selon les instructions de `AGENT.md`.

Fichiers minimum :

```txt
pmaports/device/testing/device-dell-venue8pro-custom/
├── APKBUILD
├── deviceinfo
├── post-install
└── files/
    ├── etc/
    │   └── sysctl.d/
    │       └── 99-venue8pro.conf
    └── usr/
        └── local/
            └── bin/
                ├── venue8-healthcheck
                └── venue8-collect-info
```

## 14. Fichier `APKBUILD` minimal

Créer :

```txt
pmaports/device/testing/device-dell-venue8pro-custom/APKBUILD
```

Contenu de départ :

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

Remarque : `SKIP` est acceptable pour un prototype local. Pour une contribution propre, générer de vrais checksums.

## 15. Créer les fichiers du package

### 15.1 `deviceinfo`

```sh
cat > pmaports/device/testing/device-dell-venue8pro-custom/deviceinfo <<'EOF'
deviceinfo_format_version="0"
deviceinfo_name="Dell Venue 8 Pro Custom"
deviceinfo_manufacturer="Dell"
deviceinfo_codename="dell-venue8pro-custom"
deviceinfo_arch="x86_64"
deviceinfo_keyboard="false"
deviceinfo_external_storage="false"
deviceinfo_screen_width="800"
deviceinfo_screen_height="1280"
EOF
```

Les valeurs devront être validées avec l’inventaire matériel réel.

### 15.2 `post-install`

```sh
cat > pmaports/device/testing/device-dell-venue8pro-custom/post-install <<'EOF'
#!/bin/sh
set -eu

echo "Dell Venue 8 Pro custom post-install hooks installed."
echo "Run venue8-healthcheck after first boot."
EOF

chmod +x pmaports/device/testing/device-dell-venue8pro-custom/post-install
```

### 15.3 `99-venue8pro.conf`

```sh
cat > pmaports/device/testing/device-dell-venue8pro-custom/99-venue8pro.conf <<'EOF'
vm.swappiness=100
vm.vfs_cache_pressure=50
kernel.nmi_watchdog=0
EOF
```

### 15.4 `venue8-healthcheck`

```sh
cat > pmaports/device/testing/device-dell-venue8pro-custom/venue8-healthcheck <<'EOF'
#!/bin/sh
set -eu

echo "=== CPU ==="
grep 'model name' /proc/cpuinfo | head -1 || true

echo
echo "=== RAM ==="
free -h || true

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
ip link || true
nmcli device 2>/dev/null || true

echo
echo "=== Audio ==="
wpctl status 2>/dev/null || true
aplay -l 2>/dev/null || true

echo
echo "=== zram ==="
zramctl 2>/dev/null || true
EOF

chmod +x pmaports/device/testing/device-dell-venue8pro-custom/venue8-healthcheck
```

### 15.5 `venue8-collect-info`

```sh
cat > pmaports/device/testing/device-dell-venue8pro-custom/venue8-collect-info <<'EOF'
#!/bin/sh
set -eu

OUT="${1:-venue8-hardware-info.txt}"

{
  echo "=== OS ==="
  cat /etc/os-release || true

  echo
  echo "=== Kernel ==="
  uname -a || true

  echo
  echo "=== CPU ==="
  grep 'model name' /proc/cpuinfo | head -1 || true

  echo
  echo "=== EFI ==="
  cat /sys/firmware/efi/fw_platform_size 2>/dev/null || echo "no EFI info"

  echo
  echo "=== Memory ==="
  free -h || true

  echo
  echo "=== Block devices ==="
  lsblk || true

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
EOF

chmod +x pmaports/device/testing/device-dell-venue8pro-custom/venue8-collect-info
```

## 16. Builder le package

Depuis la racine du projet :

```sh
./scripts/pmos-build-package.sh
```

Si le build échoue :

1. lire l’erreur complète ;
2. vérifier que `pmbootstrap init` a été fait ;
3. vérifier les noms de dépendances ;
4. vérifier les fichiers listés dans `source`;
5. vérifier les permissions des scripts ;
6. corriger proprement, sans contourner silencieusement.

## 17. Générer l’image

Depuis la racine du projet :

```sh
./scripts/pmos-build-image.sh
```

Puis exporter :

```sh
./scripts/pmos-export.sh
```

Vérifier :

```sh
ls -lh out
```

L’objectif est de voir une image ou archive exploitable dans `out/`.

## 18. Transfert vers Windows

Copier le contenu de `out/` vers le PC Windows.

Méthodes possibles :

- clé USB ;
- partage réseau ;
- Syncthing ;
- scp ;
- disque externe ;
- cloud personnel.

## 19. Flash depuis Windows

Outils recommandés :

```txt
balenaEtcher
Rufus
```

Recommandation initiale :

```txt
utiliser balenaEtcher
```

Raison : il évite de mauvais choix de mode d’écriture et gère bien les images brutes.

Avec Rufus, choisir un mode équivalent à une écriture brute / DD si proposé.

## 20. Premier boot sur Dell Venue 8 Pro

Après flash :

1. brancher la clé ou le support ;
2. ouvrir le menu boot de la tablette ;
3. sélectionner le support UEFI ;
4. démarrer postmarketOS ;
5. tester tactile, Wi-Fi, clavier virtuel, Phosh.

Après premier boot, exécuter :

```sh
venue8-healthcheck
```

Puis collecter l’inventaire :

```sh
venue8-collect-info
```

Sauvegarder le résultat dans :

```txt
docs/hardware-inventory.md
```

## 21. Plan B si Docker échoue

Docker Desktop sur macOS peut échouer lors de la génération d’image à cause de :

- loop devices ;
- mounts ;
- partitions d’image ;
- permissions ;
- limitations de Docker Desktop.

Si le build package fonctionne mais que la génération d’image échoue, ne pas perdre trop de temps.

Plan B recommandé :

```txt
Mac + éditeur
VM Linux légère avec UTM
repo pmaports synchronisé ou cloné dans la VM
pmbootstrap lancé dans la VM
image exportée puis copiée vers Windows
```

Docker reste utile pour le développement, même si l’image finale doit être générée en VM.

## 22. Checklist de validation bootstrap

Le projet est correctement initialisé si :

```txt
[ ] Docker Desktop fonctionne
[ ] pmaports est cloné dans ./pmaports
[ ] branche venue8-lite créée
[ ] AGENT.md copié dans ./pmaports
[ ] Dockerfile.pmbootstrap existe
[ ] docker-compose.yml existe
[ ] scripts/pmos-shell.sh fonctionne
[ ] pmbootstrap --version fonctionne dans le container
[ ] pmbootstrap init --aports /work/pmaports fonctionne
[ ] ./scripts/pmos-status.sh fonctionne
[ ] device-dell-venue8pro-custom existe
[ ] ./scripts/pmos-build-package.sh fonctionne
[ ] ./scripts/pmos-build-image.sh fonctionne ou documente clairement le blocage
[ ] ./scripts/pmos-export.sh copie des artefacts dans ./out
```

## 23. Ordre exact à suivre

Depuis un dossier vide contenant `AGENT.md` et `specs-pmos-venue8-lite.md` :

```sh
mkdir -p scripts out
touch out/.gitkeep

git clone https://gitlab.postmarketos.org/postmarketOS/pmaports.git pmaports

cd pmaports
git checkout -b venue8-lite
cd ..

cp AGENT.md pmaports/AGENT.md

# Créer Dockerfile.pmbootstrap
# Créer docker-compose.yml
# Créer scripts/*.sh

docker compose build

./scripts/pmos-shell.sh
./scripts/pmos-init.sh
./scripts/pmos-status.sh

# Créer pmaports/device/testing/device-dell-venue8pro-custom
# Créer APKBUILD, deviceinfo, post-install, scripts et configs

./scripts/pmos-build-package.sh
./scripts/pmos-build-image.sh
./scripts/pmos-export.sh
```

## 24. Principe directeur

Toujours garder cette logique :

```txt
Le projet racine orchestre.
pmaports contient les modifications postmarketOS.
Docker fournit Linux et pmbootstrap.
out contient ce qu’on transfère vers Windows.
La tablette sert à valider réellement.
```

Ne pas transformer la racine du projet en fork désordonné.

Ne pas modifier `pmaports` sans raison.

Ne pas ajouter de packages lourds sans justification.

Ne pas appliquer de paramètres kernel agressifs avant d’avoir des logs réels.

Priorité absolue :

```txt
fiabilité > performance > fluidité > confort > esthétique
```
