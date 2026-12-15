#!/usr/bin/env python3
"""
Erzeugt aus den beiden CMIF-Dateien in data/indices/ eine kleine Zuordnung
"genauer Ort -> übergeordneter Ort" für die Postweg-Stationen der Briefe.

- schnitzler-briefe-cmif_precise-location.xml: genaue Orte (wie in den
  correspAction/placeName der Briefe, z. B. "Sternwartestraße 71")
- schnitzler-briefe-cmif.xml: übergeordnete Orte (z. B. "Wien")

Beide Dateien enthalten dieselben Briefe mit denselben correspAction-Folgen;
nur placeName/@ref und Text unterscheiden sich. Die Stationen werden daher
positionsweise einander zugeordnet.

Ausgabe: data/indices/place-city-mapping.xml mit einem Eintrag je genauem
Ort, dessen übergeordneter Ort ein anderer ist:
    <place ref="pmb12345" city-ref="pmb50">Wien</place>
editions.xsl liest die Datei (falls vorhanden) und stellt im Überlieferungs-
Bereich den übergeordneten Ort voran ("Wien: Sternwartestraße 71").
"""

import os
import sys
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict

TEI = "{http://www.tei-c.org/ns/1.0}"
INDICES = os.path.join("data", "indices")
CITY_FILE = os.path.join(INDICES, "schnitzler-briefe-cmif.xml")
PRECISE_FILE = os.path.join(INDICES, "schnitzler-briefe-cmif_precise-location.xml")
OUT_FILE = os.path.join(INDICES, "place-city-mapping.xml")


def stations(path):
    """correspDesc/@key -> Liste der correspAction, je Liste der (ref, Name)"""
    result = {}
    for cd in ET.parse(path).iter(TEI + "correspDesc"):
        result[cd.get("key")] = [
            [
                ((pn.get("ref") or "").lstrip("#"), " ".join("".join(pn.itertext()).split()))
                for pn in ca.findall(TEI + "placeName")
            ]
            for ca in cd.findall(TEI + "correspAction")
        ]
    return result


def main():
    for path in (CITY_FILE, PRECISE_FILE):
        if not os.path.exists(path):
            print(f"{path} fehlt, keine Orts-Zuordnung erzeugt")
            if os.path.exists(OUT_FILE):
                os.remove(OUT_FILE)
            return 0

    city = stations(CITY_FILE)
    precise = stations(PRECISE_FILE)

    # genauer Ort -> Zähler der übergeordneten Orte (ref, Name)
    mapping = defaultdict(Counter)
    skipped = 0
    for key, precise_actions in precise.items():
        city_actions = city.get(key)
        if city_actions is None or len(city_actions) != len(precise_actions):
            skipped += 1
            continue
        for p_places, c_places in zip(precise_actions, city_actions):
            if len(p_places) != len(c_places):
                skipped += 1
                continue
            for (p_ref, _), (c_ref, c_name) in zip(p_places, c_places):
                if p_ref and c_ref and c_name:
                    mapping[p_ref][(c_ref, c_name)] += 1

    root = ET.Element("places")
    ambiguous = 0
    for p_ref in sorted(mapping):
        candidates = mapping[p_ref]
        if len({c_ref for c_ref, _ in candidates}) > 1:
            ambiguous += 1
        (c_ref, c_name), _ = candidates.most_common(1)[0]
        if c_ref == p_ref:
            continue
        el = ET.SubElement(root, "place", {"ref": p_ref, "city-ref": c_ref})
        el.text = c_name

    ET.indent(root)
    ET.ElementTree(root).write(OUT_FILE, encoding="utf-8", xml_declaration=True)
    print(
        f"{OUT_FILE}: {len(root)} Orte mit übergeordnetem Ort "
        f"({len(mapping)} Orte insgesamt, {ambiguous} mehrdeutig, "
        f"{skipped} nicht zuordenbare Briefe/Stationen)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
