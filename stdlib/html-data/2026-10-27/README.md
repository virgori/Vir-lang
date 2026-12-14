# WHATWG HTML named character references — snapshot 2026-10-27

`entities.json` is downloaded verbatim from
[WHATWG's official table](https://html.spec.whatwg.org/entities.json).
Attribution: WHATWG HTML Living Standard contributors; HTML Standard content is
available under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with
the [WHATWG copyright notice](https://html.spec.whatwg.org/#abstract).
`SHA256.json` pins the exact input; there are 2,231 names including historical
semicolon-less aliases and one/two-scalar mappings.

Algorithm sources: [named character references](https://html.spec.whatwg.org/multipage/named-characters.html),
[character-reference tokenization](https://html.spec.whatwg.org/multipage/parsing.html#character-reference-state),
and [HTML syntax](https://html.spec.whatwg.org/multipage/syntax.html).

Regenerate using `python3 tools/generate_html_entities.py`. This Python workflow
only generates data/table/vector sources; native Vir runs verification.
Outputs: `stdlib/vir/html/entities.vri` and
`tests/strict_v2/html_entities_corpus_e2e.vri`, using
`tools/html_entities_runner.vri.in`. Table capacity/name-width values derive from
the pinned dataset and do not truncate names. Native verification executes all
2,231 entries. Update source/hash/attribution and re-run O0–O3 when changing pin.
