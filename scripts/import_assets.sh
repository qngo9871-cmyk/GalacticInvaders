#!/bin/bash
set -euo pipefail
SRC=/Users/user/VoidBlitz/assets/SpaceShooterRedux
XCASSETS=/Users/user/GalacticInvaders/GalacticInvaders/Assets.xcassets

make_imageset() {
  local name="$1" src_png="$2"
  local dir="$XCASSETS/${name}.imageset"
  mkdir -p "$dir"
  cp "$src_png" "$dir/${name}.png"
  cat > "$dir/Contents.json" <<JSON
{
  "images" : [
    {
      "idiom" : "universal",
      "filename" : "${name}.png",
      "scale" : "1x"
    },
    {
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON
  echo "imageset: $name"
}

make_imageset playerShip        "$SRC/PNG/playerShip2_blue.png"
make_imageset invaderCommander  "$SRC/PNG/ufoYellow.png"
make_imageset invaderElite      "$SRC/PNG/Enemies/enemyRed5.png"
make_imageset invaderTrooper    "$SRC/PNG/Enemies/enemyBlue5.png"
make_imageset invaderGrunt      "$SRC/PNG/Enemies/enemyGreen5.png"
make_imageset laserPlayer       "$SRC/PNG/Lasers/laserBlue05.png"
make_imageset laserEnemy        "$SRC/PNG/Lasers/laserRed08.png"
make_imageset nebulaBackground  "$SRC/Backgrounds/darkPurple.png"
make_imageset shieldBubble      "$SRC/PNG/Effects/shield2.png"
make_imageset starSmall         "$SRC/PNG/Effects/star1.png"
make_imageset starMedium        "$SRC/PNG/Effects/star2.png"
make_imageset starLarge         "$SRC/PNG/Effects/star3.png"

# Explosion texture atlas (SpriteKit auto-loads all pngs in a *.atlas folder as one atlas)
ATLAS=/Users/user/GalacticInvaders/GalacticInvaders/Explosion.atlas
mkdir -p "$ATLAS"
i=0
for f in "$SRC"/PNG/Effects/fire*.png; do
  n=$(printf "%02d" "$i")
  cp "$f" "$ATLAS/explosion_${n}.png"
  i=$((i+1))
done
echo "explosion atlas frames: $i"
