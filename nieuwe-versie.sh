#!/bin/bash
# Zet een nieuwe versie van Tilly klaar nadat je index.html aanpaste.
# Gebruik: bash nieuwe-versie.sh "Wat er nieuw is"
set -eu
cd "$(dirname "$0")"
[ $# -ge 1 ] || { echo 'Zeg erbij wat er nieuw is, bijvoorbeeld: bash nieuwe-versie.sh "Nieuwe kleuren"'; exit 1; }
if [ -e mijn-gegevens.json ]; then echo "GESTOPT: hier staan persoonlijke gegevens (mijn-gegevens.json)."; exit 1; fi
python3 - "$1" <<'E'
import hashlib, json, sys
v = json.load(open('versie.json'))
som = hashlib.sha256(open('index.html', 'rb').read()).hexdigest()
if som == v['sha256']:
    sys.exit('GESTOPT: index.html is niet veranderd.')
v.update(versie=v['versie'] + 1, sha256=som, tekst=sys.argv[1])
json.dump(v, open('versie.json', 'w'), ensure_ascii=False, indent=1)
print('Versie', v['versie'], 'staat klaar.')
E
echo "Zet nu index.html en versie.json op GitHub."
