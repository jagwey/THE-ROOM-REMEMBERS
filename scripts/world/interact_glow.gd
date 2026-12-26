extends Sprite2D
## Etkileşilebilir nesnelerin arkasında nabız gibi atan hale. İki kademeli görsel öncelik:
## 1) Zorunlu bulmaca / yetenek / anahtar: sıcak altın-bronz (#E8C690) veya tehlike (#D95B6E);
##    hafıza mührü: sakin taş tonu (#B8B2BA).
## 2) İsteğe bağlı hikâye / kayıt / ses izi: küçük, sakin, düşük opaklıklı lila-gümüş parıltı.
## RoomManager tüm `on_interact` düğümlerine otomatik ekler. Tek ortak sistem: nesneler isterse
## `get_glow_kind()` / `get_interact_label()` / `can_interact()` sağlar; yoksa betik adından çıkarılır.

const NODE_NAME := "InteractGlow"
const LABEL_NAME := "InteractNameLabel"
const HINT_LABEL_GAP := 4.0
const BOTTOM_HUD_MARGIN := 56.0
const TOUCH_AVOID_PAD := 6.0
const OPTIONAL_SCALE_MULT := 0.42
const OPTIONAL_MAX_ALPHA := 0.35
const COLORS := {
	&"normal": Color("#E8C690"), # zorunlu bulmaca / yetenek / anahtar: sıcak altın-bronz
	&"memory": Color("#9EB0C9"), # isteğe bağlı hikâye / kayıt / ses izi: sakin lila-gümüş
	&"cursed": Color("#D95B6E"), # YALNIZCA tehlikeli blood_thorn / core_crystal / kilitli kapı
	&"seal": Color("#B8B2BA"), # hafıza mührü: sakin taş tonu
}
const OPTIONAL_LORE_SCRIPTS := [
	"lore_point.gd", "nook_record.gd", "evidence_card.gd", "story_beat.gd",
	"trace_marker.gd", "pocket_watch_inspect.gd",
	"flower_inspect.gd", "decay_flower_evidence.gd", "awakening_seal_echo_recall.gd",
]
const PUZZLE_CLUE_RELICS := ["clock_1927", "clock_1995", "intake_file", "ascent_echo"]
const MANDATORY_PUZZLE_SCRIPTS := [
	"flower_source.gd", "s_room_shrine.gd", "cracked_mirror.gd", "echo_point.gd", "echo_interactable.gd",
	"echo_altar.gd", "echo_switch.gd", "ability_pickup.gd", "code_seal_base.gd",
	"core_crystal.gd", "blood_thorn.gd", "sequence_step.gd", "weight_stone.gd",
	"dial_puzzle.gd", "reset_lever.gd", "vine_puzzle_lever.gd", "vine_interact.gd",
]
const KIND_BY_SCRIPT := {
	"echo_altar.gd": &"normal", "echo_switch.gd": &"normal", "ability_pickup.gd": &"normal",
	"code_seal_base.gd": &"normal", "weight_stone.gd": &"normal", "dial_puzzle.gd": &"normal",
	"reset_lever.gd": &"normal", "vine_puzzle_lever.gd": &"normal", "vine_interact.gd": &"normal",
	"memory_seal_point.gd": &"seal",
	"trace_marker.gd": &"memory", "awakening_seal_echo_recall.gd": &"memory",
	"lore_point.gd": &"memory", "nook_record.gd": &"memory", "evidence_card.gd": &"memory",
	"story_beat.gd": &"memory", "pocket_watch_inspect.gd": &"memory",
	"flower_inspect.gd": &"memory", "decay_flower_evidence.gd": &"memory",
	"blood_thorn.gd": &"cursed", "core_crystal.gd": &"cursed",
}
const LABEL_BY_SCRIPT := {
	"decay_flower_evidence.gd": "Kırmızı Çiçek", "flower_inspect.gd": "Kırmızı Çiçek",
	"pocket_watch_inspect.gd": "Cep Saati", "trace_marker.gd": "Anı İzi",
	"echo_point.gd": "Ses İzi", "echo_interactable.gd": "Ses İzi", "awakening_seal_echo_recall.gd": "Ses İzi",
	"echo_altar.gd": "Yankı Sunağı", "echo_switch.gd": "Yankı Kolu", "code_seal_base.gd": "Mühür",
	"blood_thorn.gd": "Kan Dikeni", "core_crystal.gd": "Çekirdek Kristali",
	"reset_lever.gd": "Taşı yerine çek",
	"vine_puzzle_lever.gd": "Kol", "vine_interact.gd": "Sarmaşık",
	"story_beat.gd": "Anı", "keeper_controller.gd": "Shilda", "cracked_mirror.gd": "Çatlak Ayna",
	"shilda_garden_trust.gd": "Shilda", "evidence_card.gd": "Kayıt", "ability_pickup.gd": "Sunak",
}
const LORE_LABEL_BY_TEXTURE := {
	"photograph": "Eski Fotoğraf", "memory_echo": "Anı Kaydı", "red_flower": "Kırmızı Çiçek", "flowers": "Kırmızı Çiçek",
	"books": "Eski Günlük", "bookshelf": "Eski Günlük", "mirror": "Ayna", "mirror_shards": "Ayna Kırığı",
	"candles": "Mumlar", "candlestick": "Şamdan", "key": "Anahtar", "seal": "Mühür", "curse": "Lanet İzi",
	"body_echo": "Anı İzi", "core_crystal": "Çekirdek Kristali",
}

var _phase: float = 0.0
var _boost: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _color: Color = COLORS[&"normal"]
var _label: Label
var _label_style: StyleBoxFlat
var _hint_label: Label
var _label_local := Vector2(-60, -36)
var _tick: float = 0.0
var _is_target: bool = false
var _in_range: bool = false
var _near: float = 0.0
var _subtle_prop: bool = false
var _optional_lore: bool = false
var _mandatory_puzzle: bool = false
var _emph: float = 0.0
var _emph_sprite: CanvasItem = null
var _emph_base: Color = Color.WHITE
var _emph_mat: ShaderMaterial = null

const OUTLINE_COLOR := Color(0.882, 0.827, 0.82, 0.75)
const EMPH_MODULATE := Color(1.22, 1.18, 1.22, 1.0)
const LABEL_SCRIM_BG := Color("#19141F", 0.84)
const OUTLINE_SHADER := "shader_type canvas_item;
uniform vec4 outline_color : source_color = vec4(1.0, 0.94, 0.82, 0.75);
uniform vec2 px_scale = vec2(1.0, 1.0);
uniform float strength = 0.0;
void fragment() {
	vec4 c = COLOR; // COLOR zaten doku x renk; dokuyla yeniden çarpmak nesneyi karartır
	vec2 o = TEXTURE_PIXEL_SIZE * px_scale;
	float a = texture(TEXTURE, UV + vec2(o.x, 0.0)).a;
	a = max(a, texture(TEXTURE, UV - vec2(o.x, 0.0)).a);
	a = max(a, texture(TEXTURE, UV + vec2(0.0, o.y)).a);
	a = max(a, texture(TEXTURE, UV - vec2(0.0, o.y)).a);
	float edge = a * (1.0 - texture(TEXTURE, UV).a) * strength * outline_color.a;
	COLOR = vec4(mix(c.rgb, outline_color.rgb, edge), max(c.a, edge));
}
"


## Glow eklenmeli mi? Ceset, taş ve Shilda dahil tüm on_interact hedefleri; oyuncu/NPC/ikiz hariç.
static func wants_glow(n: Node) -> bool:
	if not (n is Node2D) or not n.has_method("on_interact"):
		return false
	if n is RigidBody2D or n.is_in_group("player"):
		return false
	if n.is_in_group("room_door") and n.get("wall_recessed") == true:
		return false
	var scr: Script = n.get_script()
	if scr and String(scr.resource_path).get_file() in ["npc_actor.gd", "echo_twin.gd"]:
		return false
	return not n.has_node(NODE_NAME)


static func attach_to(n: Node2D) -> void:
	if not is_instance_valid(n) or not wants_glow(n):
		return
	var g := Sprite2D.new()
	g.set_script(load("res://scripts/world/interact_glow.gd"))
	g.name = NODE_NAME
	n.add_child(g)


static func _script_file(n: Node) -> String:
	var scr: Script = n.get_script() if n else null
	# Sahneye gömülü sinematik sarmalayıcılar (Palto, 1927) asıl nesnenin kademesini alır.
	if scr and scr.is_built_in() and scr.get_base_script():
		scr = scr.get_base_script()
	var f := String(scr.resource_path).get_file() if scr else ""
	return "ordered_relic.gd" if f == "cinematic_relic.gd" else f


## Etkileşim türü: &"normal" | &"memory" | &"cursed" | &"seal".
static func kind_for(n: Node) -> StringName:
	if n == null:
		return &"normal"
	var f := _script_file(n)
	if f == "sequence_step.gd":
		var par := n.get_parent()
		if par != null and _script_file(par) == "memory_shrine.gd":
			return &"memory"
		return &"normal"
	if f in ["echo_point.gd", "echo_interactable.gd", "ordered_relic.gd"] and is_mandatory_puzzle(n):
		return &"normal"
	if n.has_method("get_glow_kind"):
		return n.get_glow_kind()
	return KIND_BY_SCRIPT.get(f, &"normal")


static func is_optional_lore(n: Node) -> bool:
	if n == null:
		return false
	var f := _script_file(n)
	if f in OPTIONAL_LORE_SCRIPTS:
		if f == "lore_point.gd":
			var sp: Variant = n.get("solve_puzzle")
			if sp is StringName and sp != &"":
				return false
		return true
	if f == "sequence_step.gd":
		var par := n.get_parent()
		return par != null and _script_file(par) == "memory_shrine.gd"
	if f == "ordered_relic.gd":
		var sp: Variant = n.get("solve_puzzle")
		return n.get("relic_id") not in PUZZLE_CLUE_RELICS and sp == &""
	return false


static func is_mandatory_puzzle(n: Node) -> bool:
	if n == null or is_optional_lore(n):
		return false
	var f := _script_file(n)
	if f in MANDATORY_PUZZLE_SCRIPTS:
		return true
	return f in ["ordered_relic.gd", "lore_point.gd"] # Yukarıda isteğe bağlı olanlar elendi.


## Shilda hücum/müdahale (COMBAT/INTERVENE) sırasında bastırılacak savaş-dışı kayıt/not hedefleri.
static func is_combat_suppressed_target(n: Node) -> bool:
	if n == null:
		return false
	## Bulmacayı ilerleten kayıt savaşta da açılır; elenirse oda kilitlenebilir.
	var solve: Variant = n.get("solve_puzzle")
	if solve is StringName and solve != &"":
		return false
	return is_optional_lore(n) or _script_file(n) in ["lore_point.gd", "nook_record.gd", "evidence_card.gd", "story_beat.gd"]


## Kısa isim etiketi ("Eski Günlük", "Kırmızı Çiçek", "Anı İzi", "Mühürlü Kapı"...).
static func label_for(n: Node) -> String:
	if n == null:
		return ""
	if n.has_method("get_interact_label"):
		var il := String(n.get_interact_label())
		return GameState.keeper_speaker_name() if il == "???" or il == "Shilda" else il
	var f := _script_file(n)
	if f == "lore_point.gd" or f == "nook_record.gd":
		var et := String(n.get("evidence_title")).strip_edges()
		if not et.is_empty():
			return et if et.length() <= 24 else et.substr(0, 23).strip_edges() + "…"
		var tp := String(n.get("texture_path")).get_file().get_basename()
		if LORE_LABEL_BY_TEXTURE.has(tp):
			return LORE_LABEL_BY_TEXTURE[tp]
		return "Eski Kayıt"
	if f in ["evidence_card.gd", "ability_pickup.gd"]:
		var t := String(n.get("title"))
		if not t.is_empty():
			return t
	if LABEL_BY_SCRIPT.has(f):
		return LABEL_BY_SCRIPT[f]
	return _friendly_label(String(n.name))


static func _friendly_label(node_name: String) -> String:
	var n := node_name.to_lower()
	if "keeper" in n or "shilda" in n:
		return GameState.keeper_speaker_name() + " ile konuş"
	if "exit" in n or "transition" in n or "portal" in n or "door" in n:
		return "Geçidi kullan"
	if "seal" in n:
		return "Mührü incele"
	if "altar" in n:
		return "Yankı Sunağı"
	if "echo" in n:
		return "Ses İzi"
	if "stone" in n:
		return "Ağırlığı it"
	if "reset" in n:
		return "Taşı yerine çek"
	if "lever" in n:
		return "Kolu çek"
	if "plate" in n:
		return "Plakaya bas"
	if "dial" in n:
		return "Kadranı çevir"
	if "clock" in n or "watch" in n:
		return "Saati incele"
	if "mirror" in n:
		return "Aynaya bak"
	if "shrine" in n:
		return "Anıya dokun"
	if "record" in n or "nook" in n:
		return "Anı Kaydı"
	if "thorn" in n:
		return "Kan Dikeni"
	if "corpse" in n or "body" in n:
		return "Bedeni incele"
	if "scroll" in n or "page" in n or "book" in n:
		return "Sayfayı oku"
	if "flower" in n:
		return "Kırmızı Çiçek"
	return "İncele"


func _ready() -> void:
	## HUD dokunuş isabet testi tüm parlayan nesneleri bu gruptan bulur.
	add_to_group(&"interact_glow")
	var par := get_parent()
	var suppress_halo := par != null and (
		bool(par.get_meta(&"suppress_halo", false))
		or str(par.get("texture_path")).contains("ring_pedestal_")
	)
	texture = null if suppress_halo else load("res://assets/props/halo.png")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_subtle_prop = _script_file(par) in ["valve.gd", "page_pickup.gd", "reset_lever.gd"]
	_optional_lore = is_optional_lore(par)
	_mandatory_puzzle = is_mandatory_puzzle(par)
	if not _optional_lore:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat
	## Nesnenin ARKASINDA ama arka planın ÖNÜNDE (z -1 ParallaxFar'ın arkasına düşüp görünmüyordu).
	show_behind_parent = true
	z_index = 0
	_phase = randf() * TAU
	## Görselin (varsa ilk Sprite2D) merkezine otur; yoksa nesnenin hafif üstüne.
	var anchor := Vector2(0, -16)
	var big := 1.0
	var top := -40.0
	var label_gap := 20.0
	var anim: AnimatedSprite2D = null
	for c in par.get_children():
		if c is AnimatedSprite2D and (c as AnimatedSprite2D).sprite_frames:
			anim = c
			break
	if anim != null:
		## Animasyonlu hedef (Shilda): görsel merkez/tepe geçerli karenin boyutundan hesaplanır.
		var ftex: Texture2D = anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
		if ftex == null:
			ftex = anim.sprite_frames.get_frame_texture(anim.sprite_frames.get_animation_names()[0], 0)
		if ftex != null:
			var fsz := ftex.get_size() * anim.scale.abs()
			var center_off := Vector2.ZERO if anim.centered else fsz * 0.5
			anchor = anim.position + anim.offset * anim.scale + center_off
			big = clampf(maxf(fsz.x, fsz.y) / 48.0, 0.7, 1.8)
			top = anchor.y - fsz.y * 0.5
			## Hale başın üstüne taşar; ipucu yokken etiket için de boşluk bırak.
			label_gap = 32.0
	for c in par.get_children():
		if anim != null:
			break
		if c != self and c is Sprite2D and (c as Sprite2D).texture:
			var sp := c as Sprite2D
			anchor = sp.position + sp.offset * sp.scale
			var sz := sp.texture.get_size() * sp.scale.abs()
			big = clampf(maxf(sz.x, sz.y) / 48.0, 0.7, 1.8)
			top = anchor.y - sz.y * 0.5
			break
	if par.has_node("DialValue"):
		label_gap = 46.0
	position = anchor
	_base_scale = Vector2.ONE * 1.1 * big
	if _optional_lore:
		_base_scale *= OPTIONAL_SCALE_MULT
	elif _subtle_prop:
		_base_scale *= 0.66
	scale = _base_scale
	_color = COLORS.get(kind_for(get_parent()), COLORS[&"normal"])
	self_modulate = Color(_color, 0.0)
	## Kendi dünya etiketi olan hedeflerde hale ve HUD bilgisi yeterli.
	_hint_label = par.get_node_or_null("HintLabel") as Label
	if par.get_node_or_null("DoorLabel") == null and not par.get_meta(&"hide_interact_name", false) and not par.is_in_group("echo_altar") and not par.is_in_group("echo_trial"):
		_label = Label.new()
		_label.name = LABEL_NAME
		_label.text = label_for(par)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		_label.clip_text = true
		_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UiTheme.apply_outlined(_label, UiTheme.HINT, false, Palette.IVORY)
		UiTheme.track(_label, UiTheme.HINT)
		_label_style = StyleBoxFlat.new()
		_label_style.bg_color = LABEL_SCRIM_BG
		_label_style.border_width_left = 1
		_label_style.border_width_top = 1
		_label_style.border_width_right = 1
		_label_style.border_width_bottom = 1
		_label_style.border_color = Color(_color, 0.88)
		_label_style.content_margin_left = 5.0
		_label_style.content_margin_right = 5.0
		_label_style.content_margin_top = 1.0
		_label_style.content_margin_bottom = 1.0
		_label_style.anti_aliasing = false
		_label.add_theme_stylebox_override("normal", _label_style)
		var um := CanvasItemMaterial.new()
		um.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_label.material = um
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_label.z_index = 20
		_label.visible = false
		_label.modulate.a = 0.0
		_label_local = Vector2(0, top - label_gap)
		par.add_child.call_deferred(_label)
		UiTheme.compensate_dark_room.call_deferred(_label)


func is_current_target() -> bool:
	return _is_target


## Vurgulanacak ana görsel: ilk AnimatedSprite2D, yoksa dokulu ilk Sprite2D (ceset/taş/eşya).
func _find_main_sprite() -> CanvasItem:
	var par := get_parent()
	for c in par.get_children():
		if c != self and c is AnimatedSprite2D:
			return c
	for c in par.get_children():
		if c != self and c is Sprite2D and (c as Sprite2D).texture and (c as Sprite2D).visible and c.name != "Flower":
			return c
	return null


func _update_emphasis(delta: float, want: bool) -> void:
	## Kapılar kendi büyük etiket/ışığını kullanır; kontrast vurgusu yalnız diğer nesnelere.
	if get_parent().get_node_or_null("DoorLabel") != null:
		return
	_emph = move_toward(_emph, 1.0 if want else 0.0, delta * 4.0)
	if _emph > 0.01 and not is_instance_valid(_emph_sprite):
		_emph_sprite = _find_main_sprite()
		if _emph_sprite == null:
			_emph = 0.0
			return
		_emph_base = _emph_sprite.self_modulate
		if _emph_sprite.material == null:
			if _emph_mat == null:
				var sh := Shader.new()
				sh.code = OUTLINE_SHADER
				_emph_mat = ShaderMaterial.new()
				_emph_mat.shader = sh
				_emph_mat.set_shader_parameter("outline_color", OUTLINE_COLOR)
			_emph_sprite.material = _emph_mat
	if not is_instance_valid(_emph_sprite):
		return
	if _emph_mat != null and _emph_sprite.material == _emph_mat:
		var gs: Vector2 = (_emph_sprite as Node2D).global_scale.abs()
		_emph_mat.set_shader_parameter("px_scale", Vector2(1.0 / maxf(gs.x, 0.05), 1.0 / maxf(gs.y, 0.05)))
		_emph_mat.set_shader_parameter("strength", _emph)
	var pulse := 0.5 + 0.5 * sin(_phase * 0.8)
	var tint := Color.WHITE.lerp(EMPH_MODULATE, _emph * (0.55 + 0.45 * pulse))
	_emph_sprite.self_modulate = Color(_emph_base.r * tint.r, _emph_base.g * tint.g, _emph_base.b * tint.b, _emph_base.a)
	if _emph <= 0.01:
		_emph_sprite.self_modulate = _emph_base
		if _emph_sprite.material == _emph_mat:
			_emph_sprite.material = null
		_emph_sprite = null


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_phase += delta * 2.6
	var p := get_parent() as Node2D
	var spent := false
	if "puzzle_id" in p:
		var pid = p.get("puzzle_id")
		if pid is StringName and pid != &"" and PuzzleManager.is_solved(pid):
			spent = true
	var dlg_open := DialogueManager.is_open
	var keeper := get_tree().get_first_node_in_group("keeper")
	var keeper_combat := keeper != null and "mode" in keeper and int(keeper.mode) in [keeper.Mode.COMBAT, keeper.Mode.INTERVENE]
	var suppress_combat_lore := keeper_combat and (_optional_lore or _script_file(p) in ["lore_point.gd", "nook_record.gd", "evidence_card.gd", "story_beat.gd"])
	if dlg_open or suppress_combat_lore:
		_is_target = false
		_in_range = false
		_boost = 0.0
		_near = 0.0
		_update_emphasis(delta, false)
		self_modulate = Color(_color, 0.0)
		if _label:
			_label.visible = false
			_label.modulate.a = 0.0
		return
	## Hedef sorgusu her karede değil (mobil): 0.1 sn'de bir.
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.1
		_is_target = false
		_in_range = false
		var player := get_tree().get_first_node_in_group("player")
		if player and player.has_method("get_interaction_target") and not UiGate.blocks_movement():
			_is_target = player.get_interaction_target() == p
			## v1.20.6: dokunarak etkileşim — menzildeki her nesne hafifçe daha parlak (dokunulabilir).
			if not _is_target and player.has_method("is_in_interact_range"):
				_in_range = player.is_in_interact_range(p)
		## Sırttaki beden: alt HUD "E · Bırak" yeter, bedenin üstünde ikinci etiket olmasın.
		if p.has_method("is_carried") and bool(p.call("is_carried")):
			_is_target = false
		## Tür değişebilir (kilitli kapı açılınca kırmızı → gül-bronz).
		var c: Color = COLORS.get(kind_for(p), COLORS[&"normal"])
		if c != _color:
			_color = c
			if _label_style:
				_label_style.border_color = Color(_color, 0.88)
		if _label and _is_target:
			_label.text = label_for(p)
	_boost = move_toward(_boost, 1.0 if _is_target else 0.0, delta * 5.0)
	_update_emphasis(delta, (_is_target or _in_range) and not spent)
	var pulse := 0.5 + 0.5 * sin(_phase)
	_near = move_toward(_near, 1.0 if _in_range else 0.0, delta * 4.0)
	var final_a := 0.0
	if _optional_lore:
		## İsteğe bağlı hikâye/notlar: kör edici hale yok; yakına gelince sakin lila-gümüş (alpha <= 0.35).
		var base_opt := (0.06 + 0.04 * pulse) if not spent else 0.0
		var prox_opt := _near * 0.14 + _boost * (0.20 + 0.06 * pulse)
		final_a = clampf(base_opt + prox_opt, 0.0, OPTIONAL_MAX_ALPHA)
		if not _is_target and not _in_range and spent:
			final_a = 0.0
	else:
		var a := (0.26 + 0.18 * pulse) * (0.35 if spent else 1.0)
		if _subtle_prop:
			a *= 0.22
		if _is_target or _in_range:
			final_a = clampf(a + _boost * 0.4 + _near * 0.16, 0.0, 0.9)
		elif _subtle_prop and not spent:
			final_a = a
		elif _mandatory_puzzle and not spent:
			## Zorunlu bulmaca / yetenek / tehlike: odaya girince tek bakışta seçilir.
			final_a = clampf(0.22 + 0.12 * pulse, 0.0, 0.38)
		elif not spent:
			final_a = 0.14 + 0.08 * pulse
	self_modulate = Color(_color, final_a)
	scale = _base_scale * (1.0 + 0.06 * pulse + (0.10 if _optional_lore else 0.18) * _boost)
	if _label:
		_label.visible = _boost > 0.01
		_label.modulate.a = _boost
		if _label.visible:
			_fit_name_label()


func _fit_name_label() -> void:
	if not _label.is_inside_tree():
		return
	var font: Font = _label.get_theme_font("font")
	if font == null:
		font = ThemeDB.fallback_font
	var fsize := _label.get_theme_font_size("font_size")
	var tw := ceilf(font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x) + 18.0
	var parent := get_parent() as Node2D
	var view := _camera_view().intersection(RoomManager.get_active_room_bounds())
	if not view.has_area():
		_label.hide()
		return
	var area := view.grow(-6.0)
	area.end.y = view.end.y - BOTTOM_HUD_MARGIN
	var w := minf(clampf(tw, 40.0, 268.0), area.size.x)
	var h := maxf(22.0, ceilf(font.get_height(fsize)) + 8.0)
	_label.size = Vector2(w, h)
	var size_world := _label.get_global_rect().size
	var desired := parent.to_global(Vector2(_label_local.x - w * 0.5, _label_local.y))
	if is_instance_valid(_hint_label) and _hint_label.is_visible_in_tree():
		desired.y = minf(desired.y, _hint_label.get_global_rect().position.y - size_world.y - HINT_LABEL_GAP)
	var limit := (area.end - size_world).max(area.position)
	desired = desired.clamp(area.position, limit)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		# Noroi'nin çizimi (96×96, offset.y = -44) fizik gövdesinden daha uzun.
		var upper := Rect2(player.global_position + Vector2(-24, -92), Vector2(48, 80)).grow(4.0)
		if Rect2(desired, size_world).intersects(upper):
			var above := upper.position.y - size_world.y
			## Üstünde yansıma gibi örtülmemesi gereken bir şey olan nesnede etiket yana kayar.
			if above >= area.position.y and not parent.has_meta(&"label_beside"):
				desired.y = above
			else:
				var left := upper.position.x - size_world.x
				var right := upper.end.x
				var prefer_left := parent.global_position.x < player.global_position.x
				if left >= area.position.x and (prefer_left or right > limit.x):
					desired.x = left
				elif right <= limit.x:
					desired.x = right
				else:
					desired.y = minf(upper.end.y, limit.y)
	desired = _avoid_touch_buttons(desired, size_world, area, view)
	_label.global_position = desired


func _avoid_touch_buttons(desired: Vector2, size_world: Vector2, area: Rect2, view: Rect2) -> Vector2:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud == null or not hud.has_method("get_touch_button_screen_rects"):
		return desired
	var rects: Array = hud.get_touch_button_screen_rects()
	if rects.is_empty():
		return desired
	var vp := get_viewport()
	if vp == null:
		return desired
	var inv := vp.get_canvas_transform().affine_inverse()
	var world_rects: Array[Rect2] = []
	for r in rects:
		world_rects.append(inv * (r as Rect2).grow(TOUCH_AVOID_PAD))
	var limit := (area.end - size_world).max(area.position)
	var pos := desired
	for _i in 4:
		var lr := Rect2(pos, size_world)
		var hit_top := INF
		for wr in world_rects:
			if lr.intersects(wr):
				hit_top = minf(hit_top, wr.position.y)
		if hit_top == INF:
			return pos.clamp(area.position, limit)
		var next_y := hit_top - size_world.y
		if next_y < area.position.y:
			break
		pos.y = next_y
	pos = desired
	var push_right := pos.x + size_world.x * 0.5 < view.get_center().x
	for _i in 4:
		var lr2 := Rect2(pos, size_world)
		if push_right:
			var hit_right := -INF
			for wr in world_rects:
				if lr2.intersects(wr):
					hit_right = maxf(hit_right, wr.end.x)
			if hit_right == -INF:
				break
			pos.x = hit_right
		else:
			var hit_left := INF
			for wr in world_rects:
				if lr2.intersects(wr):
					hit_left = minf(hit_left, wr.position.x)
			if hit_left == INF:
				break
			pos.x = hit_left - size_world.x
	return pos.clamp(area.position, limit)


func _camera_view() -> Rect2:
	var vp := get_viewport()
	return vp.get_canvas_transform().affine_inverse() * vp.get_visible_rect()
