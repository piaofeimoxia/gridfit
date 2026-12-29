# Gridfit

A small, pure MoonBit library for deterministic **discrete grid placement**:
irregular occupied-cell shapes, blocked board cells, immutable layout updates,
cross-board transfers, exact edge contacts, and bounded feasibility search.

Gridfit is a reusable geometry and state-management foundation, not a complete
game or graphics/physics engine. A shape occupies only its declared cells;
the holes inside its bounding box remain available.

## Getting started

Install the [official MoonBit toolchain](https://www.moonbitlang.com/download/).
Clone this repository, then run the following from its root:

```sh
moon check --deny-warn
moon build
moon test
moon test --target js
moon test --target native
moon run cmd/main
```

The demo packs two irregular pieces around an unavailable cell, moves a piece
to a second board while rotating it, then reloads a JSON snapshot. The expected
output starts with:

```text
1. Exact packing: 3 search nodes
1 2 2
1 1 #
```

Numbers are piece IDs, dots are empty cells, and # marks unavailable cells.

## API

| Type / function | Purpose |
| --- | --- |
| `Shape::from_cells`, `Shape::rotate` | Checked, canonical occupied-cell shapes with quarter-turn rotation |
| `Board::new`, `Board::footprint` | Bounded board masks and exact footprint validation |
| `Layout::empty/add/remove/relocate/rotate/move_rotate` | Immutable snapshots; no state change on failed placement |
| `Layout::apply_batch`, `transfer` | Atomic ordered edits and transfers between two independent boards |
| `Layout::legal_placements` | Deterministic orientation/row/column traversal and symmetry deduplication |
| `solve` | Bounded exact feasibility search; found, impossible, or budget exhausted |
| `Layout::contacts` | Orthogonal shared-edge counts, excluding diagonals and self contacts |
| `Layout::to_json`, `layout_from_json` | Versioned data export and reconstruction through checked constructors |

Install [Gridfit 0.1.0 from Mooncakes](https://mooncakes.io/docs/piaofeimoxia/gridfit@0.1.0) in the consuming module.

```sh
moon add piaofeimoxia/gridfit@0.1.0
```

Import `piaofeimoxia/gridfit` in the consuming package's `moon.pkg`.

Example (error handling intentionally retained):

```moonbit
let board = match @gridfit.Board::new(3, 2, [{ x: 2, y: 1 }]) {
  Ok(board) => board
  Err(_) => panic()
}
let shape = match @gridfit.Shape::from_cells([
  { x: 0, y: 0 }, { x: 0, y: 1 }, { x: 1, y: 1 },
]) {
  Ok(shape) => shape
  Err(_) => panic()
}
let empty = @gridfit.Layout::empty(board)
let placed = empty.add({ id: 1, shape, origin: { x: 0, y: 0 }, turns: 0 })
```

See `cmd/main/main.mbt` for the complete executable demo and the blackbox
tests for examples of each API.

## Design and tradeoffs

- Integer coordinates with a top-left origin (x right, y down); clockwise
  turns use multiples of 90 degrees.
- Shape cells are sorted in row-major order, normalized to their origin and
  validated for duplicates. Disconnected shapes are supported.
- Board masks and layout owner arrays are not returned by reference. Layout
  changes yield new snapshots; mutations of caller-provided arrays cannot alter
  existing shapes or boards. The caller owns synchronization between threads
  or clients; this library is not a database.
- Board size is 1..64 cells per dimension, with up to 4096 cells. Shapes have
  1..256 cells and input coordinates in [-1000000, 1000000]. Exceeding board
  bounds returns an error before addition can overflow. IDs are positive Int.
- The search implementation uses exact enumeration of anchors and unique
  rotations and chooses the remaining piece with fewest legal placements.
  It is limited to 256 board cells, 12 new pieces and 1..50000 search nodes.
  It answers feasibility, **not** minimum-area packing or optimal score.
  Budget exhaustion is distinct from proven impossibility.
- State persistence uses a version-1 JSON schema containing width, height,
  blocked cells and placed shapes. The internal owner array is never trusted
  from serialized input. Duplicate JSON keys, malformed coordinates, unknown
  schema versions, blocked cells, conflicting IDs and overlaps are rejected.
  Input text is capped at 1,048,576 code units. Additional unknown JSON fields
  are not an authentication mechanism; this is an offline data format.
- Existing MoonBit packages such as ELK graph compaction, rectangle bin
  packing and polygon nesting address different problem domains. Gridfit
  focuses on bounded discrete occupied-cell state and transactional game/tool
  interactions. No source was copied from those libraries.

## Verification

The test suite includes unit and integration tests and an independent
bit-mask oracle that enumerates **all 512 obstacle masks** on a 3×3 board for
an L-triomino and a domino. The oracle generates orientation bit masks
independently, then compares feasibility, occupancy conservation and solver
status against the public API. It never calls the production enumerator.
There are also tests for invalid coordinates, failure atomicity, rotation
symmetry, transfers, contact counting, JSON rejection and reload.

## 中文说明

Gridfit 是一个纯 MoonBit 的离散格子布局与事务库，不绑定游戏引擎。
物品可以是 L 形、长条形或任意离散占格集合；空洞不是占格。
放置、旋转、移动、删除与批处理返回新状态，失败不消耗或移动原物品；
两个网格之间的转移也返回一对经过验证的状态。提供可枚举摆放、预算受限
的求解、邻接边统计和可校验的存档恢复。运行 `moon run cmd/main` 可看
三个演示场景。

算法、测试和文档使用 AI 辅助开发，源代码和验证结果供维护者逐项 review。
本项目独立实现，未包含任何私有游戏代码、商业素材、账号或玩家数据。

License: Apache-2.0.
