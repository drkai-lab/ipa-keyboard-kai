// Copyright 2026 AppWizz Kai
// Licensed under the Apache License, Version 2.0.
import Foundation

/// One key: what it shows, what it inserts, and its long-press neighbours.
/// Same arrangement as the Android version (tools/gen_layouts.py):
/// Japanese phonemes first, grouped by articulation.
struct IPAKey {
    let label: String
    let output: String
    let neighbours: [String]
    init(_ label: String, _ neighbours: [String] = [], output: String? = nil) {
        self.label = label
        self.output = output ?? label
        self.neighbours = neighbours
    }
}

enum IPALayout {
    static let main: [[IPAKey]] = [
        [IPAKey("p", ["pʰ"]), IPAKey("b", ["ɓ","ʙ"]), IPAKey("t", ["tʰ"]),
         IPAKey("d", ["ɗ"]), IPAKey("k", ["kʰ","c","q"]), IPAKey("ɡ", ["ɢ","ɠ","ʛ","ɟ"]),
         IPAKey("ʔ", ["ʕ", "ʡ", "ʢ"]), IPAKey("m", ["ɱ"]), IPAKey("n", ["ɲ", "ŋ"]),
         IPAKey("ɴ", ["ŋ"])],
        [IPAKey("ɸ", ["β", "f", "v"]), IPAKey("s", ["ʃ", "ʒ", "θ"]),
         IPAKey("z", ["ʒ", "ð"]), IPAKey("ɕ", ["ʑ", "ʃ", "ɧ"]), IPAKey("ʑ", ["ʒ"]),
         IPAKey("tɕ", ["ʧ"]), IPAKey("dʑ", ["ʤ"]), IPAKey("ts", ["ʦ"]),
         IPAKey("dz", ["ʣ"]), IPAKey("h", ["ɦ", "ç", "x", "ʜ", "ħ"])],
        [IPAKey("a", ["ɐ", "ɑ", "æ", "ɒ"]), IPAKey("i", ["ɪ", "y", "ʏ"]),
         IPAKey("ɯ", ["u", "ʊ"]), IPAKey("e", ["ɛ", "ə", "ɜ", "œ"]), IPAKey("o", ["ɔ", "ø", "ɵ"]),
         IPAKey("ː", ["ˑ"]), IPAKey("ꜜ", ["ꜛ", "ˈ", "ˌ"])],
        [IPAKey(","), IPAKey("ɾ", ["r", "l", "ɹ", "ʀ", "ʁ", "ɺ", "ⱱ"]), IPAKey("w", ["ʍ", "ʋ"]),
         IPAKey("j", ["ʝ", "ʎ"]), IPAKey("ʲ", ["ʰ"]), IPAKey("ʷ", ["ˠ"]),
         IPAKey("ɰ", ["ɣ", "ʟ"]), IPAKey("ɥ", ["y"]), IPAKey(".")],
    ]

    static let symbols: [[IPAKey]] = [
        [IPAKey("/", ["‖"]), IPAKey("[", ["("]), IPAKey("]", [")"]),
         IPAKey("ˈ", ["ˌ"]), IPAKey("ˌ", ["ˈ"]), IPAKey("ː", ["ˑ"]),
         IPAKey("ꜜ", ["↘"]), IPAKey("ꜛ", ["↗"]), IPAKey(".", [","]),
         IPAKey("?", ["!"])],
        [IPAKey("◌̥", output: "\u{0325}"), IPAKey("◌̬", output: "\u{032C}"),
         IPAKey("◌̃", output: "\u{0303}"), IPAKey("◌̟", output: "\u{031F}"),
         IPAKey("◌̠", output: "\u{0320}"), IPAKey("◌̩", output: "\u{0329}"),
         IPAKey("◌̯", output: "\u{032F}"), IPAKey("ʰ"), IPAKey("ʲ"), IPAKey("ʷ")],
        [IPAKey("θ", ["ð"]), IPAKey("ð", ["θ"]), IPAKey("ʃ", ["ʒ"]),
         IPAKey("ʒ", ["ʃ"]), IPAKey("f", ["v"]), IPAKey("v", ["f"]),
         IPAKey("x", ["ɣ", "χ"])],
    ]

    /// Second symbols page: the rest of the IPA chart, so the keyboard
    /// covers the full chart (same as Android symbols page 2).
    static let symbols2: [[IPAKey]] = [
        ["ǀ","ǁ","ǂ","ǃ","ʘ","ɓ","ɗ","ʄ","ɠ"].map { IPAKey($0) }
            + [IPAKey("ʛ", ["ʼ"])],
        ["ʈ","ɖ","ʂ","ʐ","ɳ","ɽ","ɻ","ɭ","ɬ","ɮ"].map { IPAKey($0) },
        ["ɨ","ʉ","ɘ","ɵ","ɤ","ɒ","ʌ","ɜ","ɞ","ɶ"].map { IPAKey($0) },
        ["˥","˦","˧","˨","˩","‿","|"].map { IPAKey($0) },
        [IPAKey("◌̪", output: "\u{032A}"), IPAKey("◌̺", output: "\u{033A}"),
         IPAKey("◌̻", output: "\u{033B}"), IPAKey("◌̼", output: "\u{033C}"),
         IPAKey("◌ˠ", output: "\u{02E0}"), IPAKey("◌ˤ", output: "\u{02E4}"),
         IPAKey("◌ⁿ", output: "\u{207F}"), IPAKey("◌ˡ", output: "\u{02E1}"),
         IPAKey("◌̚", output: "\u{031A}"), IPAKey("◌˞", output: "\u{02DE}")],
    ]
}
