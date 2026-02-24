# Candidate Go Concepts for TESUJI

This document lists Go concepts that could be formalized next in TESUJI, organized by implementation difficulty and dependencies on existing concepts.

## Legend
- ✅ Already implemented
- 🟢 Easy to implement (building on existing predicates)
- 🟡 Medium difficulty (requires some new logic)
- 🔴 Hard (requires game tree search or complex analysis)

---

## Life and Death Concepts

### Easy (Building on eye/3 and false_eye/3)
- 🟢 **two_eyes(Color, Group, Eye1, Eye2)** - Group has two true eyes and is alive
  - Dependencies: eye/3 with Type=true_eye
  - Logic: Find two separate true eyes within the same group's territory

- 🟢 **one_eye(Color, Group, Eye)** - Group has only one eye (vulnerable)
  - Dependencies: eye/3
  - Logic: Count true eyes for a group

- 🟢 **nakade(Color, Point, Group)** - Vital point that kills eye space
  - Dependencies: eye/3, empty space detection
  - Logic: Find the key point in a 3-4-5-6 point eye space that prevents two eyes

### Medium
- 🟡 **seki(Group1, Group2)** - Mutual life situation where neither can capture
  - Dependencies: liberty counting, shared liberties
  - Logic: Detect groups sharing liberties where playing would be self-atari

- 🟡 **bent_four(Color, Group)** - Dead shape in the corner
  - Dependencies: eye/3, corner detection
  - Logic: Specific pattern matching in corners

### Hard
- 🔴 **alive(Color, Group)** - Group is unconditionally alive
  - Requires: Reading to verify two eyes or seki
  
- 🔴 **dead(Color, Group)** - Group is unconditionally dead
  - Requires: Reading to verify no way to make two eyes

---

## Connection and Cutting Concepts

### Easy (Building on cutting_point/3 and connection_point/3)
- 🟢 **knight_move(X1, Y1, X2, Y2, Color)** - Two stones in knight's move relationship
  - Dependencies: Basic stone detection
  - Logic: Check for (±1, ±2) or (±2, ±1) relationship

- 🟢 **one_point_jump(X1, Y1, X2, Y2, Color)** - Two stones one point apart
  - Dependencies: Basic stone detection
  - Logic: Check for (±1, 0) or (0, ±1) with empty between

- 🟢 **diagonal_connection(X1, Y1, X2, Y2, Color)** - Diagonal stones
  - Dependencies: diagonal_points/3
  - Logic: Already have diagonal detection

- 🟢 **solid_connection(X1, Y1, X2, Y2, Color)** - Directly adjacent stones
  - Dependencies: adjacent_points/3
  - Logic: Check if two stones are adjacent

### Medium
- 🟡 **weak_connection(Point, Group1, Group2)** - Connection that can be cut
  - Dependencies: cutting_point/3, connection strength analysis
  - Logic: Connection point with multiple cutting points

- 🟡 **crosscut(X, Y, Color)** - Four stones in crosscut pattern
  - Dependencies: Pattern matching
  - Logic: Check for specific 2x2 pattern with alternating colors

- 🟡 **hane(X, Y, Color, TargetStone)** - Diagonal move around opponent stone
  - Dependencies: diagonal_points/3, opponent detection
  - Logic: Stone diagonally adjacent to opponent with specific liberty pattern

### Hard
- 🔴 **ladder_breaker(Point, LadderGroup)** - Stone that breaks a ladder
  - Requires: Full ladder reading
  - Logic: Check if stone in ladder path helps escaping group

---

## Shape Concepts

### Easy (Building on existing shape concepts)
- 🟢 **ponnuki(X, Y, Color)** - Four stones in diamond shape
  - Dependencies: Pattern matching
  - Logic: Check for specific diamond pattern

- 🟢 **wall(Group, Direction)** - Line of stones facing a direction
  - Dependencies: Group analysis
  - Logic: Check if group forms a line with liberties on one side

- 🟢 **dumpling_shape(Group)** - Clumped stones (bad shape)
  - Dependencies: Group analysis, liberty counting
  - Logic: Many stones with few liberties

### Medium
- 🟡 **good_shape(Group)** - Efficient stone placement
  - Dependencies: Multiple shape concepts
  - Logic: Inverse of bad shapes, good liberty-to-stone ratio

- 🟡 **bad_shape(Group)** - Inefficient stone placement
  - Dependencies: empty_triangle/4, dumpling detection
  - Logic: Combine multiple bad shape indicators

- 🟡 **sabaki(Color, Group)** - Light, flexible shape
  - Dependencies: Liberty counting, connection analysis
  - Logic: Group with many liberties and connection options

---

## Tactical Sequences

### Easy (Building on atari/3 and capture concepts)
- 🟢 **capture_race(Group1, Group2)** - Two groups racing to capture each other
  - Dependencies: liberty_count/2
  - Logic: Compare liberty counts of adjacent groups

- 🟢 **approach_move(Color, Point, OpponentGroup)** - Move that approaches opponent
  - Dependencies: Distance calculation
  - Logic: Move within 2-3 points of opponent group

### Medium
- 🟡 **squeeze(Color, Point, Group1, Group2)** - Move that pressures two groups
  - Dependencies: Liberty reduction analysis
  - Logic: Move that reduces liberties of multiple groups

- 🟡 **sacrifice(Color, Point, Purpose)** - Intentional stone sacrifice
  - Dependencies: throw_in/4, reading ahead
  - Logic: Move that gets captured but achieves a goal

- 🟡 **forcing_move(Color, Point, Response)** - Move with only one good response
  - Dependencies: sente_move/3, response analysis
  - Logic: Sente move where all but one response are bad

### Hard
- 🔴 **tesuji(Color, Point, Effect)** - Brilliant tactical move
  - Requires: Deep reading, multiple concept recognition
  - Logic: Move that achieves unexpected tactical advantage

- 🔴 **combination(Color, Sequence, Goal)** - Multi-move tactical sequence
  - Requires: Game tree search
  - Logic: Sequence of moves achieving a goal

---

## Territorial Concepts

### Easy (Building on territory_point/3 and influence_point/3)
- 🟢 **corner_enclosure(Color, Stones)** - Shimari pattern
  - Dependencies: Corner detection, pattern matching
  - Logic: Specific 2-3 stone patterns in corners

- 🟢 **side_territory(Color, Group)** - Territory along the side
  - Dependencies: territory_point/3, edge detection
  - Logic: Connected territory points along board edge

### Medium
- 🟡 **moyo(Color, Region)** - Large framework of potential territory
  - Dependencies: influence_point/3, region analysis
  - Logic: Large area with influence but not secure territory

- 🟡 **invasion_point(Color, Point, OpponentTerritory)** - Point to invade territory
  - Dependencies: territory_point/3, life and death
  - Logic: Point where invading stone can live

- 🟡 **reduction_move(Color, Point, OpponentMoyo)** - Move that reduces opponent framework
  - Dependencies: influence_point/3, moyo detection
  - Logic: Move that reduces opponent's potential territory

---

## Strategic Concepts

### Medium
- 🟡 **thickness(Color, Group)** - Strong, influential position
  - Dependencies: influence_point/3, liberty counting
  - Logic: Strong group with outward-facing liberties

- 🟡 **aji(Color, Point, Potential)** - Latent tactical potential
  - Dependencies: Multiple tactical concepts
  - Logic: Unresolved tactical possibilities

- 🟡 **kikashi(Color, Move, Response)** - Forcing exchange
  - Dependencies: sente_move/3
  - Logic: Sente move that improves position before opponent responds

### Hard
- 🔴 **joseki(Sequence, Corner)** - Standard corner sequence
  - Requires: Pattern database, sequence matching
  - Logic: Match against known joseki patterns

- 🔴 **fuseki_pattern(Stones, Style)** - Opening pattern
  - Requires: Pattern database, whole-board analysis
  - Logic: Recognize opening strategies

---

## Implementation Priority Recommendations

### Phase 1: Life and Death Basics
1. two_eyes/3 - Critical for determining group safety
2. one_eye/3 - Identifies vulnerable groups
3. nakade/3 - Key killing technique

### Phase 2: Connection Refinement
1. knight_move/5 - Common connection pattern
2. one_point_jump/5 - Another common pattern
3. weak_connection/3 - Identifies cutting opportunities

### Phase 3: Shape Recognition
1. ponnuki/3 - Strong shape indicator
2. wall/2 - Strategic shape
3. good_shape/1 and bad_shape/1 - Shape evaluation

### Phase 4: Tactical Depth
1. capture_race/2 - Common tactical situation
2. squeeze/4 - Advanced tactic
3. forcing_move/3 - Strategic reading

### Phase 5: Territory and Strategy
1. corner_enclosure/2 - Opening theory
2. moyo/2 - Strategic framework
3. thickness/2 - Positional evaluation

---

## Notes on Implementation

### Concepts That Synergize Well
- **Life and Death** concepts work together: two_eyes → alive, one_eye → vulnerable → nakade
- **Connection** concepts build on each other: solid → one_point_jump → knight_move → weak_connection
- **Shape** concepts can be combined: good_shape = NOT(empty_triangle OR dumpling) AND (bamboo_joint OR ponnuki)

### Concepts Requiring New Infrastructure
- **Pattern matching system** - Would enable joseki, fuseki, and many shape concepts
- **Game tree search** - Required for deep reading (alive/dead, tesuji, combinations)
- **Region analysis** - Needed for moyo, territory, and influence concepts
- **Distance metrics** - Useful for approach moves, invasion points, etc.

### Quick Wins (High Value, Low Effort)
1. two_eyes/3 - Immediately useful for life/death
2. knight_move/5 - Common pattern, easy to detect
3. capture_race/2 - Uses existing liberty_count/2
4. ponnuki/3 - Simple pattern, strong indicator
5. corner_enclosure/2 - Pattern matching in corners

---

## Testing Recommendations

For each new concept, create test positions that:
1. Clearly demonstrate the concept
2. Include edge cases
3. Show related concepts (e.g., test two_eyes with false_eye nearby)
4. Use real game positions when possible

Consider adding SGF files to `tests/positions/` for:
- Life and death problems (tsumego)
- Tesuji problems
- Joseki sequences
- Famous game positions
