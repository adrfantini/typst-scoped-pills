// PDF bookmark tests. Typst can't read bookmarks back, so these are checked by
// tests/bookmarks.py, which compiles this file and compares every bookmark with
// the expected text stored next to its heading. Run from the repo root:
//
//   python3 tests/bookmarks.py

#import "../lib.typ": pill

// A heading whose bookmark should read `expected` (whitespace is normalised).
#let case(expected, body) = {
  heading(body)
  [#metadata(expected) <bookmark-expect>]
}

#case("Plain heading", [Plain heading])
#case("A k v B", [A #pill("k", "v") B])
#case("CM P(V) limit", pill("CM", "P(V) limit"))
#case("x CM P(V) limit y", [x #pill("CM", "P(V) limit") y])
#case("Key value", pill(smallcaps[Key], "value"))
#case("key value", pill(raw("key"), "value"))
#case("some-text some-other-text", pill([*#raw("some-text")*], "some-other-text"))
#case("key value", pill(text(font: "DejaVu Sans Mono")[key], "value"))
#case("KEY value", pill(strong[KEY], emph[value]))
#case("key big value", pill([key #text(size: 1.3em)[big]], "value"))
#case("env prod", pill("env")[prod])
#case("→ ✓", pill(sym.arrow.r, sym.checkmark))
#case("k v", pill("k", "v", radius: 100%, outline: false, secondary: rgb("#ffd166")))
#case("a b c d", [a #pill("b", "c") d])
#case("one two three four", [#pill("one", "two") #pill("three", "four")])
#case("Nested key value", [Nested #box[#pill("key", "value")]])
