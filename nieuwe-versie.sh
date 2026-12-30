#!/bin/bash
# Zet een nieuwe versie van Teljo klaar nadat je index.html aanpaste.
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
oud = v['naam']
groot, klein = oud.split('.')
naam = f'{groot}.{int(klein) + 1}'
html = open('index.html', encoding='utf-8').read()
if html.count(f"nr='{oud}'") != 1:
    sys.exit('GESTOPT: het versienummer staat niet meer in index.html.')
html = html.replace(f"nr='{oud}'", f"nr='{naam}'").encode()
open('index.html', 'wb').write(html)
v.update(versie=v['versie'] + 1, naam=naam, sha256=hashlib.sha256(html).hexdigest(), tekst=f'Versie {naam}\n{sys.argv[1]}')
json.dump(v, open('versie.json', 'w'), ensure_ascii=False, indent=1)
print('Versie', naam, 'staat klaar.')
E
echo "Zet nu index.html en versie.json op GitHub."
