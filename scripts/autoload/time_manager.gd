extends Node
## Day, season, and time-of-day cycle for cozy village life & NPC schedules.

signal time_tick(hour: int, minute: int)
signal day_changed(day: int, season: String, year: int)
signal period_changed(period_name: String)

const SEASONS := ["Tag-init (Summer)", "Tag-ulan (Rainy)", "Amihan (Cool)", "Ani (Harvest)"]
const MINUTES_PER_REAL_SECOND := 1.0 # 1 real second = 1 in-game minute (cozy pace)

var day: int = 1
var season_index: int = 0
var year: int = 1
var hour: int = 7
var minute: int = 0
var _accum: float = 0.0
var is_time_paused: bool = false
var _last_period: String = ""

func _ready() -> void:
	_last_period = get_period()

func _process(delta: float) -> void:
	if is_time_paused:
		return
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	_accum += delta * MINUTES_PER_REAL_SECOND
	if _accum >= 1.0:
		var steps := int(_accum)
		_accum -= steps
		advance_minutes(steps)

func advance_minutes(mins: int) -> void:
	minute += mins
	while minute >= 60:
		minute -= 60
		hour += 1
		if hour >= 24:
			hour = 0
			_advance_day()
	time_tick.emit(hour, minute)
	var p := get_period()
	if p != _last_period:
		_last_period = p
		period_changed.emit(p)

func sleep_to_next_morning() -> void:
	hour = 6
	minute = 30
	_advance_day()
	time_tick.emit(hour, minute)
	_last_period = get_period()
	period_changed.emit(_last_period)

func _advance_day() -> void:
	day += 1
	if day > 28:
		day = 1
		season_index = (season_index + 1) % SEASONS.size()
		if season_index == 0:
			year += 1
	day_changed.emit(day, get_season_name(), year)

func get_season_name() -> String:
	return SEASONS[season_index]

func get_formatted_time() -> String:
	var ampm := "AM" if hour < 12 else "PM"
	var h12 := hour % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, minute, ampm]

func get_period() -> String:
	if hour >= 5 and hour < 8:
		return "dawn"
	elif hour >= 8 and hour < 12:
		return "morning"
	elif hour >= 12 and hour < 16:
		return "afternoon"
	elif hour >= 16 and hour < 19:
		return "golden_hour"
	else:
		return "evening"

func get_sun_energy_and_color() -> Dictionary:
	# Smooth cozy lighting presets per time of day
	var t := float(hour) + float(minute) / 60.0
	if t < 6.0 or t >= 20.0:
		return {"energy": 0.35, "color": Color(0.55, 0.65, 0.95), "pitch": -35.0, "ambient": Color(0.22, 0.28, 0.45)}
	elif t < 8.5:
		return {"energy": 0.95, "color": Color(1.0, 0.88, 0.72), "pitch": -25.0, "ambient": Color(0.55, 0.58, 0.68)}
	elif t < 16.0:
		return {"energy": 1.25, "color": Color(1.0, 0.96, 0.86), "pitch": -55.0, "ambient": Color(0.65, 0.72, 0.80)}
	else:
		return {"energy": 1.05, "color": Color(1.0, 0.76, 0.52), "pitch": -22.0, "ambient": Color(0.58, 0.48, 0.52)}

func to_save_dict() -> Dictionary:
	return {"day": day, "season_index": season_index, "year": year, "hour": hour, "minute": minute}

func from_save_dict(data: Dictionary) -> void:
	day = int(data.get("day", 1))
	season_index = int(data.get("season_index", 0))
	year = int(data.get("year", 1))
	hour = int(data.get("hour", 7))
	minute = int(data.get("minute", 0))
	_last_period = get_period()
	time_tick.emit(hour, minute)
	day_changed.emit(day, get_season_name(), year)
