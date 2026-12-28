set -e
serif='/System/Library/Fonts/Supplemental/Georgia.ttf'
sans='/System/Library/Fonts/Optima.ttc'
gold='#ffce78'
magick -size 2560x1600 xc:none -gravity center -fill "$gold" \
 -draw 'polygon 1204,550 1249,581 1280,515 1311,581 1356,550 1332,619 1228,619 polygon 1230,629 1330,629 1326,637 1234,637 polygon 660,596 1164,593 1172,596 1164,599 polygon 1900,596 1396,593 1388,596 1396,599' \
 -font "$serif" -pointsize 195 -kerning 10 -fill '#fff3d5' -annotate +0-10 'OLD ERA ATTACK' \
 -font "$sans" -pointsize 48 -kerning 15 -fill "$gold" -annotate +0+207 '4v4   •   ACTION & STRATEGY' -resize 50% PNG32:title.png
magick -size 2560x1600 xc:none -gravity center -font "$sans" -pointsize 41 -kerning 13 -fill "$gold" -annotate +0+307 'TIDE   •   EMBER' -font "$serif" -pointsize 104 -kerning 5 -fill '#fff3d5' -annotate +0+427 'THE SUNDERED VALE' -resize 50% PNG32:vale.png
