extends RefCounted
class_name GameStateFactory
## Dựng trạng thái ván. `demo()` là bố cục mẫu của mockup AG để duyệt giao diện trước khi có logic bắn.

const DEMO_BOARD: Array[int] = [
	0, 0, 4, 0, 0,
	0, 1, 3, 0, 8,
	5, 4, 1, 2, 0,
	0, 0, 0, 6, 0,
	0, 8, 2, 0, 0,
]
const DEMO_TOP: Array[int] = [7, 2, 4, 6, 0]
const DEMO_RIGHT: Array[int] = [0, 1, 0, 2, 0]
const DEMO_LEFT: Array[int] = [4, 0, 5, 0, 0]
const DEMO_DOCK: Array[int] = [1, 0, 3, 0, 2]
const NEW_RUN_CENTER: Array[int] = [6, 7, 11, 12]
const DEMO_SCORE: int = 2480
const DEMO_STREAK: int = 4
const DEMO_FIRE_TURN: int = 8

static func demo(config: GameConfig) -> GameState:
	var state: GameState = GameState.new(config)
	state.set_board(PackedInt32Array(DEMO_BOARD))
	state.set_slot(BoardSpec.TOP, PackedInt32Array(DEMO_TOP))
	state.set_slot(BoardSpec.RIGHT, PackedInt32Array(DEMO_RIGHT))
	state.set_slot(BoardSpec.LEFT, PackedInt32Array(DEMO_LEFT))
	state.set_dock(PackedInt32Array(DEMO_DOCK))
	state.set_progress(DEMO_SCORE, DEMO_STREAK, DEMO_FIRE_TURN)
	state.refill_time(0.0)
	state.select_slot(BoardSpec.TOP)
	state.start_clock()
	return state

## Ván mới (GDD 1.3 mục 3.1): cụm 2x2 ở giữa board, Slot trống, đồng hồ chưa chạy.
static func new_run(config: GameConfig, rng: RandomNumberGenerator) -> GameState:
	var state: GameState = GameState.new(config)
	var cells: PackedInt32Array = PackedInt32Array()
	cells.resize(BoardSpec.CELL_COUNT)
	for index in NEW_RUN_CENTER:
		cells[index] = BarGenerator.BASIC_COLORS[rng.randi_range(0, BarGenerator.BASIC_COLORS.size() - 1)]
	state.set_board(cells)
	state.set_dock(BarGenerator.generate(config, 1, 0, rng))
	state.refill_time(0.0)
	return state
