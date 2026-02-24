# TESUJI

**Theorem-Encoded Strategic Understanding via Judicious Inference**

A Prolog-based engine for recognizing, formalizing, and annotating positional concepts in the game of Go (Wei Qi / Baduk).

---

## Motivation

In *The Protracted Game* (1969), Scott Boorman analyzed Maoist revolutionary strategy through the lens of Wei Qi, arguing that the West was playing Chess while its adversaries were playing Go. Written while Boorman was still a teenager, the book systematically explores how Go provides a more sophisticated strategic framework than Western game theory — one concerned not with decisive battles and material capture, but with territorial encirclement, fluid frontiers, patient accumulation of advantage, and the management of multiple simultaneous engagements.

The book's core insight remains striking: the strategic vocabulary of Go maps onto real-world conflict, negotiation, and long-term planning in ways that Chess vocabulary does not. Vietnamese generals are said to have communicated strategy using Go terminology during the Vietnam War. Chinese leadership has long used Go as a framework for thinking about geopolitical positioning. The game encodes a fundamentally different epistemology of conflict than the Western tradition.

TESUJI is named after the Japanese term for a skillful, often non-obvious move — correct not because it wins material, but because it changes the shape of the position in a deep and lasting way. The backronym captures the project's core commitments: **Theorem-Encoded** (Prolog rules derived from textbooks), **Strategic Understanding** (positional concept recognition, not strong play), **Judicious Inference** (Prolog's resolution mechanism as the reasoning engine). The whole thing spells a word that itself means "the right move."

---

## Lineage: CHAP2

TESUJI is the spiritual successor to **CHAP2** (CHess Analysis Program v2), a Prolog-based chess analysis system developed within FRDCSA. CHAP2's goal was to encode chess strategies from textbooks — zugzwang, overprotection, pins, forks — into executable predicate logic, so that concepts which remain informal in natural language descriptions become precise and queryable.

CHAP2 encountered fundamental representational challenges: some chess concepts resist clean logical decomposition. TESUJI inherits CHAP2's ambitions while applying them to Go, whose strategic vocabulary is in many ways more amenable to logical formalization — concepts like atari, ladder, and liberty have crisp structural definitions that reduce to connectivity and liberty counting. The higher-order concepts (aji, thickness, influence) are harder to pin down, but have a rich community-maintained literature to draw from.

CHAP2 repositories:
- https://github.com/aindilis/chap
- https://github.com/aindilis/chap2

---

## Goals

TESUJI is explicitly **not** a strong Go player. It does not search game trees or optimize for win rate. Its goals are:

1. **Recognition** — given a board position loaded from SGF, identify which named positional concepts are present and where.
2. **Annotation** — represent those recognitions as structured Prolog facts, queryable and composable.
3. **Explanation** — use those annotations as input to natural language generation or LLM commentary, producing human-readable strategic analysis.
4. **Formalization** — translate the informal knowledge encoded in Go textbooks and Sensei's Library into precise, executable predicate logic.
5. **Teaching** — serve as a tool for studying Go by making implicit positional knowledge explicit and queryable.
6. **Real-world strategic vocabulary** — Go concepts like sente/gote, aji, sabaki, and thickness map cleanly onto decision-making in negotiation, planning, and resource allocation. A formalized Go ontology has application beyond the board.

---

## Strategic Vocabulary

The concepts TESUJI aims to formalize have real-world analogues, following Boorman's framework:

| Go Concept | Meaning | Real-World Parallel |
|---|---|---|
| **Sente** (先手) | Having the initiative; opponent must respond | Controlling the tempo of negotiations |
| **Gote** (後手) | Being forced to respond | Reactive rather than proactive positioning |
| **Reverse sente** | Playing opponent's sente point to deny them initiative | Preemptive action; worth roughly double a normal gote move |
| **Aji** (味) | Latent potential; unresolved possibilities | Keeping options open; "the threat is stronger than the execution" |
| **Sabaki** (捌き) | Light, flexible play in enemy territory | Operating in hostile environments without overcommitting |
| **Thickness** (厚み) | Solid, influential position radiating potential | Strategic depth that doesn't immediately claim resources |
| **Tenuki** (手抜き) | Ignoring a local situation to play elsewhere | Accepting local losses to seize global initiative |
| **Kikashi** (利かし) | Forcing moves that improve your position | Compelling responses while advancing your own agenda |

---

## Module Architecture

TESUJI is structured as a direct port and extension of CHAP2's module philosophy, with one significant addition: since nearly every Go concept is group-based rather than piece-based, a dedicated `groups.pl` layer is required that has no Chess analogue.

| CHAP2 module | Chess concept | TESUJI equivalent |
|---|---|---|
| `board.pl` | 8×8, piece placement | 19×19 (or 9×9/13×13), stone placement |
| `position.pl` | FEN parsing, position state | SGF parsing, board state + ko point + captures |
| `groups.pl` | *(not needed)* | Connected components, liberty counting — **new layer** |
| `concepts.pl` | Pin, fork, skewer, etc. | Atari, ladder, net, ko, seki, cutting points, etc. |
| `analysis.pl` | Identifies concepts in position | Identifies Go positional terms |
| `display.pl` | ASCII board render | ASCII goban render |
| `game.pl` | Move making, game tree | Move making with capture/ko rules |

### Board Representation

```prolog
stone(black, 3, 4).      % black stone at column 3, row 4
stone(white, 4, 4).
empty(5, 4).
board_size(19).
```

### Groups Layer (new in TESUJI)

Almost every Go concept requires computing connected components first. This layer has no CHAP2 analogue:

```prolog
% Connected group containing stone at (X,Y)
group(X, Y, Color, Group) :-
    flood_fill([(X,Y)], Color, [], Group).

% Liberties of a group
liberties(Group, Liberties) :-
    findall(L, (member(S, Group), adjacent(S, L), empty(L)), Ls),
    list_to_set(Ls, Liberties).

% Atari: group with exactly one liberty
atari(Group, Liberty) :-
    liberties(Group, [Liberty]).
```

### Concept Annotations

```prolog
atari(black, group([3-4, 3-5, 4-5])).
ladder(black, 3-4, direction(northeast)).
cutting_point(white, 5-6).
sente(black, move(6-7)).
tigers_mouth(4, 7, black).
```

### Query Interface

The intended query style mirrors CHAP2's `analyze_position/1`:

```prolog
?- analyze_position(sgf('my_game.sgf'), move(47)).

Analysis:
    ladder(group([3,4],[3,5],[3,6]), escape_point(10,10))
    cutting_point(black, (5,5))
    atari(white_group_at(7,3))
```

Natural language queries map to Prolog goals: "find all groups in atari" becomes `findall(G, atari(_, G), Groups)`.

---

## Concept Hierarchy

Ordered by logical dependency, from primitives upward:

**Primitive concepts** (depend only on board state):
- Liberty, capture, atari
- Connected group, chain
- Eye, false eye
- Cutting point, connection point

**Derived tactical concepts** (depend on primitives):
- Ladder (*shicho*)
- Net (*geta*)
- Tiger's mouth (*tobi*)
- Bamboo joint
- Snapback, squeeze
- Ko, double atari

**Shape concepts** (depend on tactical concepts):
- Nakade shapes
- Table shape, bent-four
- Life and death status

**Positional and strategic concepts**:
- Sente / gote / reverse sente
- Thickness (*atsumi*)
- Aji (latent potential)
- Influence, territory, moyo
- Joseki recognition
- Weak group identification

---

## LLM Integration and the Bootstrapping Loop

A central architectural idea is bidirectional integration with LLMs, enabling a bootstrapping loop between learning and formalization:

**Prolog → LLM**: Annotation facts produced by the recognition engine are passed to an LLM for natural language commentary. Structured output like `atari(white_group_at(5,5))`, `ladder_works(black, ...)`, `cutting_point(black, (4,4))` gives an LLM something to reason over symbolically rather than spatially — which is where LLM reasoning is strongest.

**LLM → Prolog**: LLMs assist in the formalization pipeline itself, translating Sensei's Library concept descriptions into Prolog rule stubs via aidermacs + Claude API, which are then refined and tested against SGF examples.

**The bootstrapping loop**: As positions are studied and concepts discussed with an LLM, those discussions clarify which predicates GAP needs to implement next. Playing and learning informs formalization; formalization sharpens understanding. The system does not need to be complete to be useful — even partial concept recognition produces annotations rich enough for meaningful LLM-assisted analysis.

**Subsymbolic augmentation**: The architecture does not preclude hybrid approaches. A neural layer could complement the symbolic layer, with Prolog providing ground-truth annotations that a neural component learns from or validates against.

---

## Knowledge Base: Sensei's Library

The primary knowledge source is **Sensei's Library** (senseis.xmp.net), the community-maintained Go wiki with over 26,000 pages and 49,000 diagrams — essentially a crowd-sourced formal ontology of Go knowledge waiting to be translated into Prolog rules.

A local mirror is maintained via the monthly `wiki-dump.sql` snapshot, which loads directly into MySQL:

```bash
# Update the local SL mirror (run monthly)
wget https://senseis.xmp.net/files/wiki-dump.sql.gz
gunzip wiki-dump.sql.gz
mysql -u root sensei_library < wiki-dump.sql
```

This provides structured access to all concept pages, embedded SGF diagrams (usable as test cases), and avoids any scraping. The SQL schema makes it straightforward to query pages by concept category and pipe definitions into the formalization pipeline.

The translation from SL page to Prolog rule is the core intellectual work: read the informal definition, extract its logical structure, encode as a Prolog predicate, validate against embedded SGF positions. Each SL concept page becomes a work unit: **definition → predicate → test cases**.

---

## SGF Support

Positions are loaded from SGF (Smart Game Format), the standard format for Go game records. The SGF parser reads a file and asserts board state facts into the Prolog database, optionally advancing to a specific move number for mid-game analysis.

SGF sources:
- Sensei's Library embedded diagrams (bundled in the snapshot)
- Online game archives (KGS, OGS, GoGoD)
- Hand-crafted problem collections

---

## Relationship to FRDCSA

TESUJI is developed within the **FRDCSA** (Formalized Research Database: Cluster, Study and Apply) infrastructure. It integrates with:

- **FRDCSA's Prolog infrastructure** for knowledge representation and reasoning
- **MySQL** for the Sensei's Library knowledge base
- **aider/aidermacs** for LLM-assisted formalization and development
- **IAEC** (suppositional reasoning) for hypothetical position analysis
- **Free Life Planner** — the strategic vocabulary formalized in TESUJI (sente, aji, thickness, tenuki) maps directly onto life planning and decision support, FRDCSA's ultimate purpose

Development environment: `aidermacs12` on `coding.frdcsa.org`.

---

## Inspirations and Prior Art

- Scott Boorman, *The Protracted Game: A Wei-Ch'i Interpretation of Maoist Revolutionary Strategy* (1969)
- CHAP2 — predecessor chess analysis system (Andrew Dougherty, FRDCSA)
- Sensei's Library — https://senseis.xmp.net
- *Tesuji* by James Davies (Kiseido)
- *Life and Death* by James Davies (Kiseido)
- *Attack and Defense* by Ishida Akira & James Davies (Kiseido)
- *Strategic Concepts of Go* by Yoshiaki Nagahara
- *Lessons in the Fundamentals of Go* by Kageyama Toshiro
- GNU Go source — pattern matching infrastructure useful as reference for concept encoding

---

## Status

Early development. Current focus:

- [ ] SGF parser in Prolog
- [ ] Board state representation (`board.pl`)
- [ ] Connected group and liberty computation (`groups.pl`)
- [ ] Primitive concept recognition: liberty, atari, chain (`concepts.pl`)
- [ ] MySQL import of Sensei's Library wiki dump
- [ ] Concept ontology sketch from SL pages
- [ ] LLM-assisted formalization pipeline via aidermacs

---

## Author

Andrew Dougherty  
FRDCSA Project — https://frdcsa.org  
Development environment: `aidermacs12` on `coding.frdcsa.org`
