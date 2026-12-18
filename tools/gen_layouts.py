#!/usr/bin/env python3
"""Generate the IPA keyboard layout XML files for IPA Keyboard Kai.

The arrangement is original: Japanese phonemes on the main page, grouped by
place/manner of articulation; foreign sounds and diacritics on the symbols
page; related symbols on long-press (moreKeys).
"""
import pathlib
from xml.sax.saxutils import escape

ROOT = pathlib.Path(__file__).resolve().parent.parent
XML = ROOT / "app/src/main/res/xml"

HEADER = """<?xml version="1.0" encoding="utf-8"?>
<!-- Copyright 2026 AppWizz Kai
     Licensed under the Apache License, Version 2.0 (the "License");
     you may not use this file except in compliance with the License.
     You may obtain a copy of the License at
          http://www.apache.org/licenses/LICENSE-2.0
     Unless required by applicable law or agreed to in writing, software
     distributed under the License is distributed on an "AS IS" BASIS,
     WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
     See the License for the specific language governing permissions and
     limitations under the License.
-->
"""


def key(spec, more=None):
    # preserveCase: IPA symbols must never be upcased by shift/auto-cap
    # (ɸ would become a different symbol, hints turned into BFV etc.)
    attrs = f'latin:keySpec="{escape(spec, {chr(34): "&quot;"})}" latin:keyLabelFlags="preserveCase"'
    if more:
        # moreKeys is a comma-separated list of key specs; a bare "|"
        # would be read as the label/output separator and crash the
        # keyboard build (empty label). Digraphs like pʰ stay one key.
        digraphs = {"pʰ", "tʰ", "kʰ"}
        tokens = [more] if more in digraphs else list(more)
        esc = ",".join("\\" + t if t in ",\\|" else t for t in tokens)
        attrs += f' latin:moreKeys="{escape(esc, {chr(34): "&quot;"})}"'
        # Gboard-style hint: the long-press neighbours, small, at the
        # top-right of the key next to the main label.
        attrs += f' latin:keyHintLabel="{escape(more, {chr(34): "&quot;"})}"'
    return f"        <Key {attrs} />"


def rowkeys(name, keys):
    body = "\n".join(key(s, m) for s, m in keys)
    (XML / name).write_text(
        HEADER
        + '<merge xmlns:latin="http://schemas.android.com/apk/res-auto">\n'
        + body
        + "\n</merge>\n",
        encoding="utf-8",
    )


# Main page, row 1: plosives, glottal stop, nasals
rowkeys("rowkeys_ipa1.xml", [
    ("p", "pʰ"), ("b", "ɓʙ"), ("t", "tʰ"), ("d", "ɗ"), ("k", "kʰcq"),
    ("ɡ", "ɢɠʛɟ"), ("ʔ", "ʕʡʢ"), ("m", "ɱ"), ("n", "ɲŋ"), ("ɴ", "ŋ"),
])
# Row 2: fricatives, affricates, h
rowkeys("rowkeys_ipa2.xml", [
    ("ɸ", "βfv"), ("s", "ʃʒθ"), ("z", "ʒð"), ("ɕ", "ʑʃɧ"), ("ʑ", "ʒ"),
    ("tɕ|tɕ", "ʧ"), ("dʑ|dʑ", "ʤ"), ("ts|ts", "ʦ"), ("dz|dz", "ʣ"),
    ("h", "ɦçxʜħ"),
])
# Row 3 (7 keys between shift/delete slots): vowels and prosody
rowkeys("rowkeys_ipa3.xml", [
    ("a", "ɐɑæɒ"), ("i", "ɪyʏ"), ("ɯ", "uʊ"), ("e", "ɛəɜœ"),
    ("o", "ɔøɵ"), ("ː", "ˑ"), ("ꜜ", "ꜛˈˌ"),
])
# Row 3b extras used in the 10-key variant row: approximants + palatalisation
rowkeys("rowkeys_ipa3b.xml", [
    (",", None), ("ɾ", "rlɹʀʁɺⱱ"), ("w", "ʍʋ"), ("j", "ʝʎ"), ("ʲ", "ʰ"),
    ("ʷ", "ˠ"), ("ɰ", "ɣʟ"), ("ɥ", "y"), (".", None),
])

# Symbols page
rowkeys("rowkeys_ipa_symbols1.xml", [
    ("/", "‖"), ("[", "("), ("]", ")"), ("ˈ", "ˌ"), ("ˌ", "ˈ"),
    ("ː", "ˑ"), ("ꜜ", "↘"), ("ꜛ", "↗"), (".", ","), ("?", "!"),
])
combining = ["̥", "̬", "̃", "̟", "̠", "̩", "̯"]
combining_more = ["\u0324", "\u0330", "\u0334", "\u0318", "\u0319",
                  "\u0308", "\u033d"]
rowkeys("rowkeys_ipa_symbols2.xml",
        [(f"◌{c}|{c}", m) for c, m in zip(combining, combining_more)]
        + [("ʰ", None), ("ʲ", None), ("ʷ", None)])
rowkeys("rowkeys_ipa_symbols3.xml", [
    ("θ", "ð"), ("ð", "θ"), ("ʃ", "ʒ"), ("ʒ", "ʃ"), ("f", "v"),
    ("v", "f"), ("x", "ɣχ"),
])

(XML / "rows_ipa.xml").write_text(HEADER + """<merge xmlns:latin="http://schemas.android.com/apk/res-auto">
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa1" />
    </Row>
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa2" />
    </Row>
    <Row latin:keyWidth="10%p">
        <Key latin:keyStyle="shiftKeyStyle" latin:keyWidth="14%p" />
        <include latin:keyXPos="15%p" latin:keyboardLayout="@xml/rowkeys_ipa3" />
        <Key latin:keyStyle="deleteKeyStyle" latin:keyXPos="86%p" latin:keyWidth="14%p" />
    </Row>
    <Row latin:keyWidth="10%p">
        <include latin:keyXPos="5%p" latin:keyboardLayout="@xml/rowkeys_ipa3b" />
    </Row>
</merge>
""", encoding="utf-8")

(XML / "kbd_ipa.xml").write_text(HEADER + """<Keyboard xmlns:latin="http://schemas.android.com/apk/res-auto">
    <include latin:keyboardLayout="@xml/key_styles_common" />
    <include latin:keyboardLayout="@xml/rows_ipa" />
    <include latin:keyboardLayout="@xml/row_ipa4" />
</Keyboard>
""", encoding="utf-8")

(XML / "rows_ipa_symbols.xml").write_text(HEADER + """<merge xmlns:latin="http://schemas.android.com/apk/res-auto">
    <include latin:keyboardLayout="@xml/key_styles_common" />
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa_symbols1" />
    </Row>
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa_symbols2" />
    </Row>
    <Row latin:keyWidth="10%p">
        <Key latin:keyStyle="toMoreSymbolKeyStyle" latin:keyWidth="14%p" />
        <include latin:keyXPos="15%p" latin:keyboardLayout="@xml/rowkeys_ipa_symbols3" />
        <Key latin:keyStyle="deleteKeyStyle" latin:keyXPos="86%p" latin:keyWidth="14%p" />
    </Row>
    <Row latin:keyWidth="10%p" latin:backgroundType="functional">
        <Key latin:keyStyle="toAlphaKeyStyle" latin:keyWidth="15%p" />
        <include latin:keyboardLayout="@xml/row_symbols4" />
        <Key latin:keyStyle="enterKeyStyle" latin:keyWidth="fillRight" />
    </Row>
</merge>
""", encoding="utf-8")

(XML / "kbd_ipa_symbols.xml").write_text(HEADER + """<Keyboard xmlns:latin="http://schemas.android.com/apk/res-auto">
    <include latin:keyboardLayout="@xml/rows_ipa_symbols" />
</Keyboard>
""", encoding="utf-8")


# Symbols page 2: the rest of the IPA chart (clicks, implosives,
# retroflexes, remaining vowels, tones, remaining diacritics), so the
# keyboard covers the full chart between the two symbol pages and
# long-press neighbours.
rowkeys("rowkeys_ipa_symbols2_1.xml", [
    ("ǀ", None), ("ǁ", None), ("ǂ", None), ("ǃ", None), ("ʘ", None),
    ("ɓ", None), ("ɗ", None), ("ʄ", None), ("ɠ", None), ("ʛ", "ʼ"),
])
rowkeys("rowkeys_ipa_symbols2_2.xml", [
    ("ʈ", None), ("ɖ", None), ("ʂ", None), ("ʐ", None), ("ɳ", None),
    ("ɽ", None), ("ɻ", None), ("ɭ", None), ("ɬ", None), ("ɮ", None),
])
rowkeys("rowkeys_ipa_symbols2_3.xml", [
    ("ɨ", None), ("ʉ", None), ("ɘ", None), ("ɵ", None), ("ɤ", None),
    ("ɒ", None), ("ʌ", None), ("ɜ", None), ("ɞ", None), ("ɶ", None),
])
rowkeys("rowkeys_ipa_symbols2_4.xml", [
    ("˥", None), ("˦", None), ("˧", None), ("˨", None), ("˩", None),
    ("‿", None), ("|", None),
])
diacritics2 = ["\u032a", "\u033a", "\u033b", "\u033c", "\u02e0",
               "\u02e4", "\u207f", "\u02e1", "\u031a", "\u02de"]
rowkeys("rowkeys_ipa_symbols2_5.xml",
        [(f"◌{c}|{c}", None) for c in diacritics2])

(XML / "rows_ipa_symbols2.xml").write_text(HEADER + """<merge xmlns:latin="http://schemas.android.com/apk/res-auto">
    <include latin:keyboardLayout="@xml/key_styles_common" />
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa_symbols2_1" />
    </Row>
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa_symbols2_2" />
    </Row>
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa_symbols2_3" />
    </Row>
    <Row latin:keyWidth="10%p">
        <Key latin:keyStyle="toSymbolKeyStyle" latin:keyWidth="14%p" />
        <include latin:keyXPos="15%p" latin:keyboardLayout="@xml/rowkeys_ipa_symbols2_4" />
        <Key latin:keyStyle="deleteKeyStyle" latin:keyXPos="86%p" latin:keyWidth="14%p" />
    </Row>
    <Row latin:keyWidth="10%p">
        <include latin:keyboardLayout="@xml/rowkeys_ipa_symbols2_5" />
    </Row>
    <Row latin:keyWidth="10%p" latin:backgroundType="functional">
        <Key latin:keyStyle="toAlphaKeyStyle" latin:keyWidth="15%p" />
        <include latin:keyboardLayout="@xml/row_symbols4" />
        <Key latin:keyStyle="enterKeyStyle" latin:keyWidth="fillRight" />
    </Row>
</merge>
""", encoding="utf-8")

(XML / "kbd_ipa_symbols2.xml").write_text(HEADER + """<Keyboard xmlns:latin="http://schemas.android.com/apk/res-auto">
    <include latin:keyboardLayout="@xml/rows_ipa_symbols2" />
</Keyboard>
""", encoding="utf-8")

(XML / "keyboard_layout_set_ipa.xml").write_text(HEADER + """<KeyboardLayoutSet xmlns:latin="http://schemas.android.com/apk/res-auto">
    <Element latin:elementName="alphabet" latin:elementKeyboard="@xml/kbd_ipa" />
    <Element latin:elementName="symbols" latin:elementKeyboard="@xml/kbd_ipa_symbols" />
    <Element latin:elementName="symbolsShifted" latin:elementKeyboard="@xml/kbd_ipa_symbols2" />
    <Element latin:elementName="phone" latin:elementKeyboard="@xml/kbd_phone" />
    <Element latin:elementName="phoneSymbols" latin:elementKeyboard="@xml/kbd_phone_symbols" />
    <Element latin:elementName="number" latin:elementKeyboard="@xml/kbd_number" />
</KeyboardLayoutSet>
""", encoding="utf-8")

print("layouts written")


# Bottom row: wide comma/period keys, clear of the Android nav area
(XML / "row_ipa4.xml").write_text(HEADER + """<merge xmlns:latin="http://schemas.android.com/apk/res-auto">
    <Row latin:keyWidth="10%p">
        <Key latin:keyStyle="toSymbolKeyStyle" latin:keyWidth="18%p" />
        <include latin:keyboardLayout="@xml/key_space_5kw" />
        <Key latin:keyStyle="enterKeyStyle" latin:keyWidth="fillRight" />
    </Row>
    <!-- spacer: keeps the bottom row clear of the Android nav/gesture area -->
    <Row latin:rowHeight="6%p">
        <Key latin:keySpec=" " latin:keyWidth="100%p" latin:backgroundType="functional" />
    </Row>
</merge>
""", encoding="utf-8")
