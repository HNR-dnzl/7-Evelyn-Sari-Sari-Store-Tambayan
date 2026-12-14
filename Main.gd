extends Node3D

var startup_active := true
var startup_layer: CanvasLayer
var startup_progress: ProgressBar
var startup_status: Label

# Sari-Sari Store Simulator - Godot 4.7.2
# Controls: WASD move | Shift sprint | Mouse look | Mouse wheel zoom | E serve first customer | Esc release mouse

const WALK_SPEED: float = 4.2
const RUN_SPEED: float = 6.5
const MOUSE_SENSITIVITY: float = 0.0025
const MIN_ZOOM: float = 0.12
const MAX_ZOOM: float = 5.5
const WINDOW_Z: float = -6.35
const CUSTOMER_STOP_Z: float = -7.65
const QUEUE_GAP: float = 1.65
const MAX_CUSTOMERS: int = 5

var barangay_lamps: Array[OmniLight3D] = []
var seats: Array[Node3D] = []
var seated: bool = false
var stand_position: Vector3
var seated_customers: Array[Dictionary] = []
var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var player_visual: MeshInstance3D
var player_head: MeshInstance3D
var ui_money: Label
var ui_inventory: Label
var ui_message: Label
var ui_customer: Label
var ui_order: Label
var customer_timer: Timer
var reputation := 50
var business_level := 1
var lifetime_sales := 0
var service_wait := 0.0
var regular_loyalty: Dictionary = {}
var daily_walkouts := 0
var customers: Array[Node3D] = []
var customer_ready: bool = false
var lebron_spawned: bool = false
var uncle_rene_spawned: bool = false
var buseng_spawned: bool = false
var cash: float = 500.0
var gcash: float = 0.0
var daily_gcash: int = 0
var current_gcash: bool = false
var current_credit := false
var current_fake := false
var current_delay := false
var current_verified := false
var current_name := ""
var debts: Dictionary = {}
var wallet_history: Array = []
var daily_credit := 0
var daily_repaid := 0
var daily_fraud := 0
const REGULAR_NAMES = ["Aling Nena", "Mang Jun", "Aling Tess", "Kuya Mark", "Ate Joy", "Mang Ben"]
var total_sales: float = 0.0
var zoom_distance: float = 4.0
var camera_pitch: float = -0.12
var message_time: float = 0.0
var rng := RandomNumberGenerator.new()
var current_order: Array[Dictionary] = []
var current_total: int = 0
var current_cost: int = 0
var current_payment: int = 0
var materials: Dictionary = {}
var displays: Array[MeshInstance3D] = []
var shelf_stock_labels: Array[Label3D] = []
var starter_display_number := 0
var carried: Dictionary = {}
var held_mesh: MeshInstance3D
var aimed: MeshInstance3D
var ui_hand: Label
var ui_aim: Label
var checkout_open: bool = false
var change_history: Array[int] = []
var register_needed: Label
var register_given: Label
var register_confirm: Button
var report_pending: bool = false
var report_layer: CanvasLayer
var daily_customers: int = 0
var daily_units: int = 0
var daily_items: Dictionary = {}
var checkout_layer: CanvasLayer
var checkout_label: Label
var checkout_feedback: Label
var selected_change: int = 0
var total_profit: int = 0
var phone_open: bool = false
var notebook_open: bool = false
var phone_layer: CanvasLayer
var phone_total: Label
var phone_status: Label
var quantities: Array[SpinBox] = []
var pending: Dictionary = {}
var last_supplier_order: Dictionary = {}
var product_sales: Dictionary = {}
var product_requests: Dictionary = {}
var truck: Node3D
var truck_phase: int = 0
var boxes: Array[Node3D] = []
var cargo: Dictionary = {}
var cargo_mesh: MeshInstance3D
const DROP_POS := Vector3(9.4, 0.0, 9.0)
const TRUCK_STOP := Vector3(13.0, 0.0, 9.0)
const TRUCK_SPAWN := Vector3(13.0, 0.0, -27.0)

# Selling prices are fixed by the product catalog.
const EVENT_NAMES = ["Normal day", "Barangay fiesta", "Payday rush", "Summer heat", "Back-to-school", "Christmas rush"]
const EVENT_FACTORS = [1.0, 0.65, 0.7, 0.85, 0.85, 0.6]

var products: Array[Dictionary] = [
	{"name": "Coca-Cola", "price": 15, "stock": 20, "cost": 10},
	{"name": "Piattos", "price": 18, "stock": 18, "cost": 13},
	{"name": "Pancit Canton", "price": 15, "stock": 25, "cost": 10},
	{"name": "Bottled Water", "price": 12, "stock": 24, "cost": 7},
	{"name": "Sardines", "price": 29, "stock": 14, "cost": 22},
	{"name": "Coffee Sachet", "price": 8, "stock": 30, "cost": 5},
	{"name": "Nilo", "price": 10, "stock": 16, "cost": 6},
	{"name": "Chocnut", "price": 5, "stock": 28, "cost": 3}
]

var stock_door: Node3D
var door_open := false
var door_target: float = 0.0
var stock_light: OmniLight3D
var store_open := false
var day := 1
var minute_of_day := 480.0
var day_duration_minutes := 12.0
var weather := 0
var weather_names := ["Sunny", "Cloudy", "Rainy", "Stormy"]
var weather_clock := 0.0
var daily_sales := 0
var daily_cost := 0
var daily_purchases := 0
var daily_power := 0.0
var power_due := 0.0
var report_history := "No completed days yet."
var store_sign: Label3D
var business_label: Label
var business_phone: Label
var sun: DirectionalLight3D
var world_env: Environment
var shop_light: OmniLight3D

var reserve: Dictionary = {}
var restock_load: Dictionary = {}
var moving_rack: Node3D
var sale_dialog: ConfirmationDialog
var racks: Array[Node3D] = []
var furniture: Array[Node3D] = []
var furniture_orders: Array[Dictionary] = []
var tricycle: Node3D
var furniture_phase := 0
var furniture_wait := 0.0
const FURNITURE_STOP := Vector3(13.0,0,9.0)
const FURNITURE_SPAWN := Vector3(13.0,0,-27.0)
var placement: Node3D
var placement_kind := 0
var expanded := false
var stockroom_stage_two := false
var selling_expanded := false
var right_starter_shelf: Array[Node3D] = []
var furniture_cart: Array[int] = []
var furniture_expense := 0
var appliance_doors: Array[Node3D] = []
const FURNITURE_PRICES := [750,1200,15000,2500,5000,4500,1500,350,850,600,2500,1500,1800,800,1200,5500,2500,450,5000]

var billed := 0.0
var bill_deadline := 0
var power_cut := false
var autosave_clock := 0.0
var menu_open := false
var menu_layer: CanvasLayer
var bill_notice := false
var stocker_count := 0
var stocker_paid_day := 0
var daily_wages := 0
var stocker_nodes: Array[Node3D] = []
var stocker_status := "Off duty"
var stocker_ui: Label
const SAVE_PATH := "user://sari_sari_v9.save"

var decor_fan: Node3D
var decor_tubes: Array[MeshInstance3D] = []
var imported_clock: Node3D

func _ready() -> void:
	get_window().title = "7-EVELYN: Sari-Sari Store Simulator"
	_load_display_settings()
	_audio_setup()
	_create_startup_screen()
	await _startup_step(5, "Preparing store assets...")
	rng.randomize()
	_make_materials()
	_build_store()
	await _startup_step(25, "Building Barangay Kawing...")
	_build_neighborhood()
	_build_stockroom()
	await _startup_step(50, "Preparing stockroom and home...")
	_build_home()
	_refresh_store_roof()
	_build_window_displays()
	_make_rack(_fridge_position(),3,-PI/2)
	for rack in furniture:
		rack.set_meta("starter", true)
	for x in [-5.0, 5.0]:
		_make_rack(Vector3(x,-0.13,-9.1),9,-PI/2 if x < 0 else PI/2)
		furniture.back().set_meta("starter",true)
	await _startup_step(75, "Preparing player and interface...")
	_build_player()
	_build_ui()
	_build_business()
	_build_store_decor()
	await _startup_step(95, "Finishing store setup...")
	_start_customer_timer()
	_update_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_show_menu(true)
	await _startup_step(100, "Ready!")
	startup_layer.queue_free()
	startup_active = false
	_show_message("Press E repeatedly to collect products. Deliver all requested items at the counter.")

func _process(delta: float) -> void:
	_audio_tick(delta)
	if startup_active:
		return
	if is_instance_valid(player_visual) and is_instance_valid(player):
		var movement_speed := Vector2(player.velocity.x, player.velocity.z).length()
		_character_animation(player_visual, "idle" if seated or movement_speed < 0.1 else ("run" if movement_speed > WALK_SPEED + 0.1 else "walk"))
	if phone_open and is_instance_valid(phone_frame):
		if phone_viewport_size != get_viewport().get_visible_rect().size:
			_resize_phone()
		if is_instance_valid(phone_balance):
			phone_balance.text = "Business balance\n₱%.2f\nCash ₱%.2f | GCash ₱%.2f" % [cash + gcash, cash, gcash]
	if is_instance_valid(phone_clock):
		phone_clock.text = "%02d:%02d   |   Day %d" % [floori(minute_of_day / 60.0), int(minute_of_day) % 60, day]
	if admin_unlimited_stock:
		for i in range(products.size()):
			products[i]["stock"] = _shelf_capacity(i)
		_update_hud()
	if is_instance_valid(report_layer):
		return
	if menu_open or admin_open:
		return
	if report_pending and not phone_open and not checkout_open and not notebook_open and not is_instance_valid(sale_dialog) and not is_instance_valid(placement):
		_show_daily_report()
		return
	_check_business_level()
	autosave_clock += delta
	if autosave_clock >= 60.0:
		autosave_clock = 0.0
		_save_game()
	if bill_notice and not phone_open and not checkout_open and not notebook_open:
		bill_notice = false
		_show_bill()
		return
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0 and ui_message:
			ui_message.text = ""
	_update_customer_queue(delta)
	_update_seated_customers(delta)
	_update_aim()
	_update_delivery(delta)
	_update_garage_shutter(delta)
	if not checkout_open:
		_update_business(delta)
	_update_furniture_delivery(delta)
	_update_appliances(delta)
	_update_stockers(delta)
	_update_living_barangay(delta)
	_update_landmarks(delta)
	_update_store_decor(delta)
	var extension_light := get_node_or_null("SellingExtensionLight") as OmniLight3D
	if extension_light:
		extension_light.visible = not power_cut
	if is_instance_valid(stock_light):
		stock_light.visible = not power_cut
	var canopy_lights := get_node_or_null("CustomerAwningLights") as Node3D
	if canopy_lights:
		canopy_lights.visible = not power_cut
		for fixture in canopy_lights.get_children():
			if fixture is OmniLight3D:
				fixture.light_energy = 0.0 if power_cut else 0.85
		# Keep the physical fixtures visible during outages.
		canopy_lights.visible = true

func _physics_process(delta: float) -> void:
	if startup_active:
		return
	if not player:
		return
	_update_dining_door(delta)
	if is_instance_valid(report_layer) or checkout_open or menu_open or admin_open or notebook_open or is_instance_valid(sale_dialog) or (phone_open and get_viewport().gui_get_focus_owner() is LineEdit):
		player.velocity.x = 0.0
		player.velocity.z = 0.0
		if seated:
			player.velocity.y = 0.0
			return
		if not player.is_on_floor():
			player.velocity.y -= 22.0 * delta
		else:
			player.velocity.y = 0.0
		player.move_and_slide()
		_keep_player_inside()
		return
	if seated:
		player.velocity = Vector3.ZERO
		return
	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		input_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		input_dir.y += 1.0
	if Input.is_key_pressed(KEY_A):
		input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1.0
	input_dir = input_dir.normalized()
	var basis := camera_pivot.global_transform.basis
	var forward := -basis.z
	var right := basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var direction := (right * input_dir.x + forward * -input_dir.y).normalized()
	var speed := RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	elif not phone_open and Input.is_key_pressed(KEY_SPACE):
		player.velocity.y = 6.0
	_update_push_door(delta)
	player.move_and_slide()
	_keep_player_inside()
	for i in range(player.get_slide_collision_count()):
		var hit := player.get_slide_collision(i)
		if is_instance_valid(stock_door) and hit.get_collider() == stock_door.get_node("Wooden door"):
			if absf(direction.z) > 0.1 and absf(door_target) < 0.1:
				door_target = -signf(direction.z) * PI / 2.0
	if direction.length() > 0.1:
		player_visual.rotation.y = lerp_angle(player_visual.rotation.y, atan2(direction.x, direction.z), 0.18)

func _input(event: InputEvent) -> void:
	if startup_active:
		return
	if is_instance_valid(report_layer):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		display_mode = 0 if display_mode != 0 else 2
		_apply_display_settings()
		_save_display_settings()
		get_viewport().set_input_as_handled()
		return
	if notebook_open:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
		if admin_open:
			_admin_close()
		elif not menu_open and not phone_open and not checkout_open and not is_instance_valid(placement):
			_admin_show()
		get_viewport().set_input_as_handled()
		return
	if menu_open or admin_open or is_instance_valid(sale_dialog):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and phone_open and not checkout_open:
		_close_phone()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and not checkout_open and not phone_open:
		_show_menu(false)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB and not checkout_open:
		if phone_open:
			_close_phone()
		else:
			_open_phone()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if startup_active:
		return
	if is_instance_valid(report_layer) or checkout_open or phone_open or menu_open or admin_open or notebook_open or is_instance_valid(sale_dialog):
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * MOUSE_SENSITIVITY
		camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, -1.05, 0.65)
		camera_pivot.rotation.x = camera_pitch
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_distance = maxf(MIN_ZOOM, zoom_distance - 0.45)
			_update_camera_zoom()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_distance = minf(MAX_ZOOM, zoom_distance + 0.45)
			_update_camera_zoom()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_SPACE and seated:
			_stand_up()
		elif event.keycode == KEY_F:
			_toggle_store()
		elif event.keycode == KEY_G:
			_return_item()
		elif event.keycode == KEY_X:
			_request_rack_sale()
		elif event.keycode == KEY_ENTER and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _make_materials() -> void:
	materials["floor"] = _tile_material()
	materials["wall"] = _surface_texture(Color("#f2e5cf"), 0)
	materials["sage"] = _surface_texture(Color("#527c65"), 0)
	materials["roof"] = _mat(Color("#5a4638"))
	materials["wood"] = _surface_texture(Color("#94623e"), 1)
	materials["darkwood"] = _surface_texture(Color("#60412e"), 1)
	materials["red"] = _mat(Color("#c83e35"))
	materials["blue"] = _mat(Color("#347eae"))
	materials["green"] = _mat(Color("#4c9b58"))
	materials["yellow"] = _mat(Color("#e7bd45"))
	materials["white"] = _mat(Color("#f5f1e8"))
	materials["black"] = _mat(Color("#25282c"))
	materials["skin"] = _mat(Color("#d6a078"))
	materials["shirt"] = _mat(Color("#397b9c"))
	materials["glass"] = _mat(Color("#d5eee9", 0.13))
	materials["glass"].roughness = 0.18
	materials["cooler"] = _mat(Color("#28684d"))
	materials["outside"] = _mat(Color("#77766d"))
	materials["trim"] = _mat(Color("#6d422b"))

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return material

func _build_store() -> void:
	# Interior floor and walls.
	_add_box(self, "Surrounding ground", Vector3(0,-0.55,0), Vector3(400,0.4,400), materials.outside)
	_add_box(self, "Store Floor", Vector3(0, -0.15, 0), Vector3(10, 0.3, 13), materials.floor)
	_add_box(self, "Left Wall front", Vector3(-4.85,1.8,-1.75), Vector3(0.3,3.6,9.5), materials.wall)
	_add_box(self, "Left Wall rear", Vector3(-4.85,1.8,5.75), Vector3(0.3,3.6,1.5), materials.wall)
	_add_box(self, "Home doorway lintel", Vector3(-4.85,3.0,4), Vector3(0.3,1.2,2), materials.wall)
	_add_box(self, "Right Wall", Vector3(4.85, 1.8, 0), Vector3(0.3, 3.6, 13), materials.wall)
	_add_box(self, "Roof", Vector3(0, 3.75, 0), Vector3(10, 0.25, 13), materials.roof, false)
	_add_box(self, "Front Awning", Vector3(0, 3.0, 5.9), Vector3(10, 0.25, 1.8), materials.red, false)
	# Wide storefront opening: 7.6 m wide, from 0.9 to 3.15 m high.
	_add_box(self, "Back Wall Left", Vector3(-4.4, 1.8, WINDOW_Z), Vector3(1.2, 3.6, 0.3), materials.wall)
	_add_box(self, "Back Wall Right", Vector3(4.4, 1.8, WINDOW_Z), Vector3(1.2, 3.6, 0.3), materials.wall)
	_add_box(self, "Window Lower Wall", Vector3(0, 0.45, WINDOW_Z), Vector3(7.6, 0.9, 0.3), materials.wall)
	_add_box(self, "Window Upper Wall", Vector3(0, 3.375, WINDOW_Z), Vector3(7.6, 0.45, 0.3), materials.wall)
	_add_box(self, "Window Frame Left", Vector3(-3.8, 2.025, WINDOW_Z), Vector3(0.14, 2.25, 0.35), materials.trim, false)
	_add_box(self, "Window Frame Right", Vector3(3.8, 2.025, WINDOW_Z), Vector3(0.14, 2.25, 0.35), materials.trim, false)
	_add_box(self, "Window Frame Top", Vector3(0, 3.12, WINDOW_Z), Vector3(7.7, 0.14, 0.35), materials.trim, false)
	_add_box(self, "Window Sill", Vector3(0, 0.91, -6.12), Vector3(7.7, 0.12, 0.65), materials.darkwood, false)
	_add_box(self, "Service Counter", Vector3(0, 0.395, -5.65), Vector3(7.45, 0.79, 1.0), materials.wood)
	_add_box(self, "Service Counter Top", Vector3(0, 0.85, -5.6), Vector3(7.6, 0.12, 1.1), materials.darkwood, false)
	_add_box(self, "Cash Register", Vector3(-2.15, 1.10, -5.55), Vector3(0.62, 0.38, 0.48), materials.black, false)
	_add_box(self, "Register Screen", Vector3(-2.15, 1.33, -5.32), Vector3(0.42, 0.22, 0.05), materials.green, false)
	_add_box(self, "GCash sign", Vector3(1.15,1.13,-5.35), Vector3(0.48,0.44,0.08), _mat(Color(0.05,0.35,0.95)), false)
	var gcash_sign := Label3D.new()
	gcash_sign.text = "GCash\nPAY HERE"
	gcash_sign.font_size = 48
	gcash_sign.pixel_size = 0.003
	gcash_sign.position = Vector3(1.15,1.13,-5.30)
	add_child(gcash_sign)
	_add_box(self, "Utang paper pages", Vector3(-1.25,0.94,-5.4), Vector3(0.36,0.055,0.48), _mat(Color("e9dfc8")), false)
	_add_box(self, "Utang bottom cover", Vector3(-1.25,0.911,-5.4), Vector3(0.38,0.012,0.50), _mat(Color("234638")), false)
	_add_box(self, "Utang cream cover", Vector3(-1.25,0.974,-5.4), Vector3(0.38,0.014,0.50), _mat(Color("fff0ce")), false)
	_add_box(self, "Utang green spine", Vector3(-1.425,0.947,-5.4), Vector3(0.045,0.075,0.50), _mat(Color("234638")), false)
	for edge in [-1.0, 1.0]:
		_add_box(self, "Notebook red border", Vector3(-1.23,0.982,-5.4 + edge * 0.22), Vector3(0.29,0.002,0.008), _mat(Color("a63b32")), false)
		_add_box(self, "Notebook red border side", Vector3(-1.23 + edge * 0.145,0.982,-5.4), Vector3(0.008,0.002,0.44), _mat(Color("a63b32")), false)
	var book_label := Label3D.new()
	book_label.text = "LISTA NG\\nUTANG"
	book_label.font_size = 64
	book_label.pixel_size = 0.00048
	book_label.modulate = Color("234638")
	book_label.outline_size = 0
	book_label.position = Vector3(-1.23,0.985,-5.43)
	book_label.rotation.x = -PI/2
	add_child(book_label)
	var book_brand := Label3D.new()
	book_brand.text = "7-EVELYN"
	book_brand.font_size = 48
	book_brand.pixel_size = 0.00045
	book_brand.modulate = Color("a63b32")
	book_brand.outline_size = 0
	book_brand.position = Vector3(-1.23,0.985,-5.25)
	book_brand.rotation.x = -PI/2
	add_child(book_brand)
	# Starter shelves near counter; leave rear slot for purchased shelf.
	for side in [-1, 1]:
		var x := 4.15 if side == 1 else -4.15
		var center_z := -2.2 if side == 1 else -3.85
		var base_size := Vector3(0.55,0.44,2.4)
		var board_size := Vector3(0.65,0.07,2.4)
		var shelf_start := get_child_count()
		_add_box(self,"Shelf backing",Vector3(x+float(side)*0.29,1.12,center_z),Vector3(0.06,2.24,2.4),materials.wood,false)
		_add_box(self,"Side Shelf Base",Vector3(x,0.22,center_z),base_size,materials.wood)
		for level in range(3):
			var y := 0.45 + float(level)*0.43
			_add_box(self,"Side Shelf Board",Vector3(x,y,center_z),board_size,materials.darkwood,false)
			for offset in [-0.9,-0.3,0.3,0.9]:
				var display_y := y + 0.185
				if ResourceLoader.exists("res://assets/furniture/wooden_shelf.glb"):
					display_y = [0.065,0.665,1.275][level] + 0.15
				var pos := Vector3(x,display_y,center_z+offset)
				_add_product_display(pos,side)
		var shelf_visual := Node3D.new()
		add_child(shelf_visual)
		shelf_visual.position = Vector3(x,0.9,center_z)
		if _fit_building_asset(shelf_visual, "res://assets/furniture/wooden_shelf.glb", Vector3(-0.022073,0.550411,-0.009217), Vector3(1.821602,1.121740,0.430607), Vector3(2.4,1.8,0.65), Vector3.ZERO, PI / 2.0):
			for child_index in range(shelf_start, get_child_count() - 1):
				var part := get_child(child_index)
				if child_index - shelf_start < 2 or (child_index - shelf_start - 2) % 5 == 0:
					_hide_furniture_meshes(part)
		if side == 1:
			for child_index in range(shelf_start, get_child_count()):
				right_starter_shelf.append(get_child(child_index) as Node3D)
	# Thin steel security grille with a central transaction opening.
	var steel := _mat(Color(0.23, 0.25, 0.27))
	for i in range(31):
		var bar_x := -3.6 + float(i) * 0.24
		var bottom := 1.55 if absf(bar_x) < 0.85 else 0.97
		_add_box(self, "Window grille", Vector3(bar_x, (bottom + 3.05) * 0.5, WINDOW_Z), Vector3(0.035, 3.05 - bottom, 0.045), steel, true)
	for y in [1.55, 2.30, 3.05]:
		_add_box(self, "Grille crossbar", Vector3(0, y, WINDOW_Z), Vector3(7.55, 0.045, 0.045), steel, true)
	_add_box(self,"Service window awning",Vector3(0,3.0,-9.1),Vector3(14,0.18,5.5),materials.roof,false)
	# Warm ceiling fixtures beneath the customer awning.
	var canopy_lights := Node3D.new()
	canopy_lights.name = "CustomerAwningLights"
	add_child(canopy_lights)
	var fixture_mat := StandardMaterial3D.new()
	fixture_mat.albedo_color = Color(0.96, 0.93, 0.85)
	for x in [-4.5, 0.0, 4.5]:
		_add_box(canopy_lights, "Ceiling light fixture", Vector3(x, 2.84, -8.8), Vector3(1.1, 0.12, 0.24), fixture_mat, false)
		var canopy_light := OmniLight3D.new()
		canopy_light.position = Vector3(x, 2.68, -8.8)
		canopy_light.light_color = Color(1.0, 0.94, 0.84)
		canopy_light.light_energy = 0.85
		canopy_light.omni_range = 5.5
		canopy_light.omni_attenuation = 1.2
		canopy_lights.add_child(canopy_light)

	_add_box(self,"Counter return",Vector3(3.35,0.395,-4.65),Vector3(0.65,0.79,1.0),materials.wood)
	_add_box(self,"Counter return top",Vector3(3.35,0.85,-4.65),Vector3(0.75,0.12,1.05),materials.darkwood,false)
	# Outside pavement and a short path for the customer queue.
	_add_box(self, "Outside Pavement", Vector3(-1, -0.24, -14.0), Vector3(22, 0.22, 16.0), materials.outside, true)
	_add_box(self, "Outside Step", Vector3(0, -0.05, -6.75), Vector3(1.7, 0.12, 0.6), materials.outside, false)
	# Attached garage, connected through the stockroom side opening.
	_add_box(self, "Garage floor", Vector3(12,-0.15,10), Vector3(8,0.3,7), materials.outside)
	_add_box(self, "Garage outer wall", Vector3(15.85,1.8,10), Vector3(0.3,3.6,7), materials.wall)
	_add_box(self, "Garage back wall", Vector3(12,1.8,13.5), Vector3(8,3.6,0.3), materials.wall)
	_add_box(self, "Garage front left", Vector3(9.5,1.8,6.5), Vector3(3,3.6,0.3), materials.wall)
	_add_box(self, "Garage front right", Vector3(15.5,1.8,6.5), Vector3(1,3.6,0.3), materials.wall)
	_add_box(self, "Garage lintel", Vector3(13,3.35,6.5), Vector3(4,0.5,0.3), materials.wall)
	_add_box(self, "Garage shutter", Vector3(13,1.55,6.5), Vector3(4,3.1,0.16), materials.black, true)
	var shutter := get_node("Garage shutter") as Node3D
	for face in [-1.0, 1.0]:
		_add_box(shutter, "Warning board", Vector3(0,0.1,face * 0.10), Vector3(2.8,0.85,0.04), materials.yellow, false)
		var warning := Label3D.new()
		warning.text = "CAUTION: DELIVERY AREA\nWATCH FOR MOVING VEHICLES"
		warning.font_size = 64
		warning.pixel_size = 0.0032
		warning.modulate = Color.BLACK
		warning.outline_size = 0
		warning.position = Vector3(0,0.1,face * 0.13)
		warning.rotation.y = PI if face < 0.0 else 0.0
		shutter.add_child(warning)
	_add_box(self, "Fixed delivery warning", Vector3(13.0,3.35,6.30), Vector3(3.5,0.42,0.08), materials.yellow, false)
	var fixed_warning := Label3D.new()
	fixed_warning.text = "CAUTION: DELIVERY AREA\nWATCH FOR MOVING VEHICLES"
	fixed_warning.font_size = 32
	fixed_warning.pixel_size = 0.003
	fixed_warning.modulate = Color.BLACK
	fixed_warning.outline_size = 0
	fixed_warning.position = Vector3(13.0,3.35,6.24)
	fixed_warning.rotation.y = PI
	add_child(fixed_warning)
	_add_decor_asset("worn_garage_shelf decoaration.glb", Vector3(10.00000,0.00000,12.35000), Vector3(-0.00000,1.80684,1.46842), Vector3(5.08303,3.66819,4.37899), Vector3(1.91528,1.38217,1.65000), 0, true)
	_add_decor_asset("garage_shelf_decoaration.glb", Vector3(15.05000,0.00000,10.70000), Vector3(0.00023,0.18088,-0.00000), Vector3(2.14717,4.50714,2.61860), Vector3(1.09570,2.30000,1.33628), 0, true)
	_add_box(self, "Garage roof", Vector3(12,3.75,10), Vector3(8,0.25,7), materials.roof,false)
	_add_box(self, "Delivery driveway", Vector3(13,-0.24,-7.75), Vector3(4,0.22,28.5), materials.outside)
	_add_box(self, "Delivery Mark", DROP_POS + Vector3(0,0.02,0), Vector3(2.5,0.04,2), materials.yellow,false)
	var garage_light := OmniLight3D.new()
	garage_light.position = Vector3(12,3.3,10)
	garage_light.omni_range = 8.0
	add_child(garage_light)
	# Lighting and sky.
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -25, 0)
	light.light_energy = 1.1
	add_child(light)
	sun = light
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.75, 0.78, 0.84)
	environment.ambient_light_energy = 0.65
	world_env = environment
	environment.background_mode = Environment.BG_COLOR
	environment_node.environment = environment
	add_child(environment_node)
	_apply_graphics_quality()

func _add_product_display(pos: Vector3, variant: int) -> void:
	var names: Array[String] = [
		"Piattos","Piattos","Biscuits","Biscuits",
		"Crackers","Crackers","Chocnut","Chocnut",
		"Bread Roll","Bread Roll","Piattos","Chocnut",
		"Pancit Canton","Pancit Canton","Pancit Canton","Pancit Canton",
		"Coffee Sachet","Coffee Sachet","Nilo","Nilo",
		"Milk","Milk","Milk","Milk"
	]
	var name_key := names[starter_display_number % names.size()]
	starter_display_number += 1
	var index := _display_catalog_index(name_key)
	var facing := -PI/2.0 if variant == 1 else PI/2.0
	_stack_display(self, pos, index, facing, 2, 2, Vector3(0.22,0.30,0.16))

func _display_catalog_index(name_key: String) -> int:
	for i in range(products.size()):
		if str(products[i]["name"]) == name_key:
			return i
	var prices: Dictionary = {"Biscuits":[12,8],"Crackers":[12,8],"Bread Roll":[10,6],"Milk":[28,20]}
	var pair: Array = prices.get(name_key,[15,10])
	return _ensure_product({"name":name_key,"price":pair[0],"cost":pair[1],"stock":0})

func _stack_display(parent: Node3D, pos: Vector3, index: int, facing: float, columns: int, rows: int, size: Vector3) -> void:
	var group := Node3D.new()
	parent.add_child(group)
	group.position = pos
	group.rotation.y = facing
	var floor_y := -size.y * 0.5
	var dims := size
	var n := str(products[index]["name"]).to_lower()
	if n == "egg":
		dims = Vector3(0.055,0.075,0.055)
	elif "rice" in n:
		dims = Vector3(0.43,0.64,0.30)
	elif n == "egg tray (30)":
		dims = Vector3(0.29,0.10,0.29)
	elif n in ["sardines","corned beef","tuna","meatloaf"]:
		dims = Vector3(minf(size.x,0.13),minf(size.y,0.18),minf(size.z,0.13))
	elif n == "toothpaste":
		dims = Vector3(minf(size.x,0.20),0.055,0.055)
	for row in range(rows):
		for column in range(columns):
			var piece := _packaged_product(index,dims)
			piece.position = Vector3((float(column)-float(columns-1)*0.5)*(size.x+0.025),0,(float(rows-1)*0.5-float(row))*(size.z+0.025))
			piece.set_meta("stack_unit",row*columns+column)
			group.add_child(piece)
			var bounds := _stack_mesh_bounds(piece)
			if bounds.size.y > 0.0:
				piece.position.y = floor_y - bounds.position.y * piece.scale.y + 0.004
			displays.append(piece)
	var label := Label3D.new()
	label.position = Vector3(0,floor_y+0.015,float(rows-1)*0.5*(size.z+0.025)+size.z*0.5+0.035)
	label.font_size = 28
	label.pixel_size = 0.0012
	label.outline_size = 4
	label.set_meta("stock_group",true)
	group.add_child(label)
	shelf_stock_labels.append(label)

func _add_box(parent: Node, node_name: String, pos: Vector3, size: Vector3, material: Material, collision: bool = true) -> void:
	var body: Node3D
	if collision:
		if node_name == "Wooden door" or node_name == "Garage shutter" or node_name == "Dining sliding door":
			var moving_body := AnimatableBody3D.new()
			moving_body.sync_to_physics = false
			body = moving_body
		else:
			body = StaticBody3D.new()
	else:
		body = Node3D.new()
	body.name = node_name
	body.position = pos
	parent.add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
		# GLB floor with smaller wooden planks.
		# GLB floor with smaller and darker wooden planks.
	if parent == self and node_name in ["Store Floor", "Stockroom floor", "Selling extension floor", "Expansion floor", "Stage two floor"]:
		var tiles: int = 2
		var tile_x: float = size.x / tiles
		var tile_z: float = size.z / tiles
		for x in range(tiles):
			for z in range(tiles):
				var offset := Vector3(
					-size.x / 2.0 + tile_x * (x + 0.5),
					size.y * 0.5 - 0.01,
					-size.z / 2.0 + tile_z * (z + 0.5)
				)
				if _fit_building_asset(body, "res://assets/environment/wood_floor.glb", Vector3(-0.00296,0.000000475,0.00000149), Vector3(4.025,0.02001953,3.630025), Vector3(tile_x,0.02,tile_z), offset, 0.0):
					mesh_instance.hide()
					var floor_model := body.get_child(body.get_child_count() - 1)
					for part in floor_model.find_children("*", "MeshInstance3D", true, false):
						var floor_mesh := part as MeshInstance3D
						if floor_mesh.mesh == null:
							continue
						for i in range(floor_mesh.mesh.get_surface_count()):
							var mat := floor_mesh.get_active_material(i) as StandardMaterial3D
							if mat != null:
								var darker := mat.duplicate() as StandardMaterial3D
								darker.albedo_color *= Color(0.60, 0.60, 0.60)
								floor_mesh.set_surface_override_material(i, darker)
					
	# Imported visuals fit the original collision footprint.
	if parent == self:
		if node_name in ["Left Wall front", "Left Wall rear", "Home doorway lintel", "Right Wall", "Back Wall Left", "Back Wall Right", "Window Lower Wall", "Window Upper Wall", "Home outer wall", "Home front wall", "Home rear wall"]:
			var wall_yaw := PI / 2.0 if size.x > size.z else 0.0
			var wall_size := Vector3(size.z, size.y, size.x) if size.x > size.z else size
			if _fit_building_asset(body, "res://assets/environment/kenney_wall.glb", Vector3(0,1.2,0), Vector3(0.1,2.4,2.0), wall_size, Vector3.ZERO, wall_yaw):
				mesh_instance.hide()
		elif node_name == "Service Counter":
			if _fit_building_asset(body, "res://assets/furniture/desk_counter.glb", Vector3(0.320264,0.21648,0.0063), Vector3(1.250116,0.43296,0.62259), Vector3(7.45,0.91,1.0), Vector3(0,0.06,0), 0.0):
				mesh_instance.hide()
				body.set_meta("imported_counter", true)
		elif node_name == "Service Counter Top":
			var counter := get_node_or_null("Service Counter")
			if counter != null and counter.has_meta("imported_counter"):
				mesh_instance.hide()
	if parent == self and node_name in ["Roof", "Stockroom roof", "Home roof", "Selling extension roof", "Expansion roof", "Stage two roof"]:
		_fit_building_asset(body, "res://assets/environment/ceiling.glb", Vector3(0,-0.1974265,0), Vector3(4,0.605147,4), Vector3(size.x,0.12,size.z), Vector3(0,-size.y/2.0-0.06,0), 0.0)
	if node_name in ["Wooden door", "Dining sliding door"]:
		var sliding := node_name == "Dining sliding door"
		var target := Vector3(size.z,size.y,size.x) if sliding else size
		if _fit_building_asset(body, "res://assets/environment/doors.glb", Vector3(-0.003533,1.50421,0.00531), Vector3(1.331713,2.978054,0.319932), target, Vector3.ZERO, PI/2.0 if sliding else 0.0):
			mesh_instance.hide()
			var holder := body.get_child(body.get_child_count()-1)
			for part in holder.find_children("*", "MeshInstance3D", true, false):
				if String(part.name).to_lower().contains("frame"):
					(part as MeshInstance3D).hide()
			body.set_meta("imported_door", true)
	if node_name == "Handle" and parent == stock_door:
		var door_body := parent.get_node_or_null("Wooden door")
		if door_body != null and door_body.has_meta("imported_door"):
			mesh_instance.hide()
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.15, -15.0)
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	player.add_child(collision)
	player_visual = MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.65
	player_visual.mesh = body_mesh
	player_visual.material_override = materials.blue
	player_visual.position.y = 0.85
	player.add_child(player_visual)
	player_head = MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	player_head.mesh = head_mesh
	player_head.material_override = materials.skin
	player_head.position = Vector3(0, 1.72, 0)
	player.add_child(player_head)
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	camera_pivot.rotation = Vector3(camera_pitch, PI, 0)
	player.rotation.y = 0.0
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, zoom_distance)
	camera.far = 650.0
	camera.current = true
	camera_pivot.add_child(camera)
	if _install_character_model(player_visual, "Casual3_Male", 1.8, -0.85):
		player_visual.mesh = null
		player_head.mesh = null
	_update_camera_zoom()

func _update_camera_zoom() -> void:
	if camera:
		camera.position = Vector3(0, 0, zoom_distance)
		player_visual.visible = zoom_distance > 0.65
		player_head.visible = zoom_distance > 0.65

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.theme = _mart_theme()
	panel.position = Vector2(18, 18)
	panel.size.x = 250
	panel.custom_minimum_size = Vector2(250, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	ui_money = Label.new()
	ui_money.add_theme_font_size_override("font_size", 15)
	ui_money.add_theme_color_override("font_color", Color("9ce6b2"))
	vbox.add_child(ui_money)
	ui_inventory = Label.new()
	vbox.add_child(ui_inventory)
	ui_inventory.hide()
	ui_customer = Label.new()
	ui_customer.text = "Store open — waiting for customers outside." if store_open else "Store CLOSED"
	ui_customer.custom_minimum_size = Vector2(0, 0)
	ui_customer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui_customer.add_theme_font_size_override("font_size", 15)
	ui_customer.add_theme_color_override("font_color", Color("ffad55"))
	vbox.add_child(ui_customer)
	ui_customer.hide()
	ui_order = Label.new()
	ui_order.custom_minimum_size = Vector2(290, 72)
	ui_order.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(ui_order)
	ui_order.hide()
	ui_hand = Label.new()
	layer.add_child(ui_hand)
	ui_hand.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ui_hand.offset_left = -260
	ui_hand.offset_right = -18
	ui_hand.offset_top = -220
	ui_hand.offset_bottom = -90
	ui_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_aim = Label.new()
	ui_aim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(ui_aim)
	ui_aim.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	ui_aim.offset_left = -260
	ui_aim.offset_right = 260
	ui_aim.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui_aim.offset_top = -12
	ui_aim.offset_bottom = 60
	ui_aim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_message = Label.new()
	ui_message.position = Vector2(250, 520)
	ui_message.size = Vector2(780, 90)
	ui_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui_message.add_theme_font_size_override("font_size", 19)
	layer.add_child(ui_message)
	ui_message.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	ui_message.offset_left = 180
	ui_message.offset_right = -180
	ui_message.offset_top = -185
	ui_message.offset_bottom = -95

func _start_customer_timer() -> void:
	customer_timer = Timer.new()
	customer_timer.wait_time = 4.0 * _reputation_interval() * float(EVENT_FACTORS[_event_for_day(day)])
	customer_timer.one_shot = false
	add_child(customer_timer)
	customer_timer.timeout.connect(_spawn_customer)
	customer_timer.start()
	await get_tree().create_timer(2.5).timeout
	_spawn_customer()

func _spawn_customer() -> void:
	if menu_open or admin_open or not store_open or customers.size() >= MAX_CUSTOMERS:
		return
	var customer_node := Node3D.new()
	customer_node.name = "Customer_%d" % (customers.size() + 1)
	customer_node.position = Vector3(rng.randf_range(-0.45, 0.45), 0.0, -18.0 - float(customers.size()) * 0.5)
	add_child(customer_node)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.55
	body.mesh = capsule
	body.material_override = _mat(Color.from_hsv(rng.randf(), 0.48, 0.82))
	body.position.y = 0.78
	customer_node.add_child(body)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.23
	sphere.height = 0.46
	head.mesh = sphere
	head.material_override = materials.skin
	head.position.y = 1.65
	customer_node.add_child(head)
	var feet := MeshInstance3D.new()
	var foot_mesh := BoxMesh.new()
	foot_mesh.size = Vector3(0.58, 0.12, 0.36)
	feet.mesh = foot_mesh
	feet.material_override = materials.black
	feet.position = Vector3(0, 0.08, 0.02)
	customer_node.add_child(feet)
	var character_name: String = CHARACTER_CUSTOMERS[rng.randi_range(0, CHARACTER_CUSTOMERS.size() - 1)]
	var is_lebron := not lebron_spawned
	if is_lebron:
		character_name = "lebron_james"
		lebron_spawned = true
	customer_node.set_meta("is_lebron", is_lebron)
	var customer_voice: String = ""
	if is_lebron:
		customer_voice = "lebron"
	elif not uncle_rene_spawned:
		customer_voice = "uncle_ni_rene"
		uncle_rene_spawned = true
	elif not buseng_spawned:
		customer_voice = "hoy-walang-kanen-buseng"
		buseng_spawned = true
	customer_node.set_meta("customer_voice", customer_voice)
	if _install_character_model(customer_node, character_name, 2.15 if is_lebron else 1.8):
		body.hide()
		head.hide()
		feet.hide()
	if str(customer_node.get_meta("customer_voice", "")) == "uncle_ni_rene":
		var companion := Node3D.new()
		companion.name = "UncleReneCompanion"
		customer_node.add_child(companion)
		companion.position = Vector3(0.85, 0.0, -0.35)
		var companion_name: String = "Casual2_Male" if character_name != "Casual2_Male" else "Casual_Male"
		if not _install_character_model(companion, companion_name, 1.8):
			companion.queue_free()
	customers.append(customer_node)
	_audio_play("notification")
	if customers.size() == 1:
		ui_customer.text = "Customer approaching the service window..."
	else:
		ui_customer.text = "%d customers are waiting outside." % customers.size()
	_update_order_display()

func _update_customer_queue(delta: float) -> void:
	for index in range(customers.size()):
		var target_z := CUSTOMER_STOP_Z - float(index) * QUEUE_GAP
		var target := Vector3(0.0, 0.0, target_z)
		var npc := customers[index] as Node3D
		var movement := target - npc.position
		if movement.length() > 0.04:
			npc.rotation.y = atan2(movement.x, movement.z)
		else:
			npc.rotation.y = 0.0
		_character_animation(npc, "walk" if movement.length() > 0.04 else "idle")
		var companion := npc.get_node_or_null("UncleReneCompanion") as Node3D
		if is_instance_valid(companion):
			_character_animation(companion, "walk" if movement.length() > 0.04 else "idle")
		npc.position = npc.position.move_toward(target, delta * 2.4)
	if customers.size() > 0:
		customer_ready = customers[0].position.distance_to(Vector3(0.0, 0.0, CUSTOMER_STOP_Z)) < 0.12
		if customer_ready:
			var front := customers[0]
			if not front.has_meta("voice_played"):
				front.set_meta("voice_played", true)
				for voice in ["lebron", "uncle_ni_rene", "hoy-walang-kanen-buseng"]:
					var previous := audio_players.get(voice) as AudioStreamPlayer
					if is_instance_valid(previous):
						previous.stop()
				_audio_play(str(front.get_meta("customer_voice", "")))
			ui_customer.text = "CUSTOMER AT WINDOW — Deliver requested items | Queue: %d" % customers.size()
		else:
			ui_customer.text = "Customers approaching / lining up outside — Queue: %d" % customers.size()
	else:
		customer_ready = false
		ui_customer.text = "Store open — waiting for customers outside." if store_open else "Store CLOSED"
	if customer_ready and not checkout_open and not phone_open:
		service_wait += delta
		if service_wait >= 90.0:
			for item in current_order:
				var idx := int(item["index"])
				products[idx]["stock"] = int(products[idx]["stock"]) + int(item["delivered"])
			var leaving := customers.pop_front() as Node3D
			leaving.queue_free()
			current_order.clear()
			current_total = 0
			current_cost = 0
			current_payment = 0
			customer_ready = false
			service_wait = 0.0
			daily_walkouts += 1
			_change_reputation(-2)
			_show_message("Customer left after waiting too long.")
	_update_order_display()

func _update_order_display() -> void:
	if not ui_order:
		return
	if customers.is_empty():
		ui_order.text = "CUSTOMER ORDER\nNo customer at the window yet."
	elif not customer_ready:
		ui_order.text = "CUSTOMER ORDER\nThe first customer is moving to the service window."
	else:
		if current_order.is_empty():
			_create_customer_order()
		var lines := "CUSTOMER ORDER\n"
		for item in current_order:
			lines += "%s (%d/%d) — ₱%d\n" % [item["name"], item["delivered"], item["qty"], item["subtotal"]]
		lines += "TOTAL: ₱%d | %s" % [current_total, "Utang: " + current_name if current_credit else ("GCash" if current_gcash else "Cash")]
		ui_order.text = lines
		_update_customer_bubble()

func _create_customer_order() -> void:
	current_order.clear()
	current_total = 0
	current_cost = 0
	if not customers.is_empty() and not customers[0].has_meta("request_checked"):
		customers[0].set_meta("request_checked", true)
		if rng.randf() < 0.25:
			var missing: Array[int] = []
			for i in range(products.size()):
				if _product_available(i) and int(products[i]["stock"]) + int(carried.get(i, 0)) == 0:
					missing.append(i)
			if not missing.is_empty():
				var idx := missing[rng.randi_range(0, missing.size()-1)]
				product_requests[idx] = int(product_requests.get(idx, 0)) + 1
				_show_message("Customer request: %s is out of stock." % products[idx]["name"])
	var available_indices: Array[int] = []
	for i in range(products.size()):
		if int(products[i]["stock"]) + int(carried.get(i, 0)) > 0 and _product_available(i):
			available_indices.append(i)
	if available_indices.is_empty():
		if not customers.is_empty() and not customers[0].has_meta("stock_penalty"):
			customers[0].set_meta("stock_penalty", true)
			_change_reputation(-1)
		return
	var item_count := mini(2, available_indices.size())
	for n in range(item_count):
		var selected_position := _demand_pick(available_indices)
		var product_index: int = available_indices[selected_position]
		available_indices.remove_at(selected_position)
		var product: Dictionary = products[product_index]
		var quantity := rng.randi_range(1, mini(5 if _event_for_day(day) in [1, 2, 5] else 3, int(product["stock"]) + int(carried.get(product_index, 0))))
		var subtotal := int(product["price"]) * quantity
		var item_cost := int(product["cost"]) * quantity
		current_order.append({"index": product_index, "name": product["name"], "qty": quantity, "delivered": 0, "subtotal": subtotal, "cost": item_cost})
		current_total += subtotal
		current_cost += item_cost
	var payment_options: Array[int] = [20, 50, 100, 200, 500, 1000]
	var valid_payments: Array[int] = [current_total]
	for amount in payment_options:
		if amount >= current_total and amount <= current_total + 200:
			valid_payments.append(amount)
	var name_pool: Array[String] = []
	for regular in REGULAR_NAMES:
		for n in range(1 + mini(4, floori(float(regular_loyalty.get(regular, 0)) / 3.0))):
			name_pool.append(str(regular))
	current_name = name_pool[rng.randi_range(0, name_pool.size()-1)]
	current_credit = rng.randf() < 0.15
	current_gcash = not current_credit and rng.randf() < 0.25
	var payment_roll := rng.randf()
	current_fake = current_gcash and payment_roll < 0.05
	current_delay = current_gcash and payment_roll >= 0.05 and payment_roll < 0.10
	current_verified = false
	current_payment = current_total if current_gcash else valid_payments[rng.randi_range(0, valid_payments.size() - 1)]

func _try_serve_customer() -> void:
	if customers.is_empty():
		_show_message("No customer yet. Wait for someone to join the queue outside!")
		return
	if not customer_ready:
		_show_message("The first customer is still walking to the service window.")
		return
	var counter_position := Vector3(0.0, 0.0, -3.85)
	if player.global_position.distance_to(counter_position) > 3.1:
		_show_message("Walk closer to the service counter inside the store to serve the customer.")
		return
	if current_order.is_empty():
		_show_message("You are out of stock! Restock your shelves before serving.")
		return
	for item in current_order:
		if int(item["delivered"]) < int(item["qty"]):
			_show_message("Collect the remaining requested products first.")
			return
	_open_checkout()

func _finish_sale() -> void:
	_change_reputation(2 + (1 if service_wait <= 25.0 else 0) + (1 if current_credit else 0))
	regular_loyalty[current_name] = int(regular_loyalty.get(current_name, 0)) + 1
	service_wait = 0.0
	var change := current_payment - current_total
	var recognized := current_total
	if current_credit:
		var debt: Dictionary = debts.get(current_name, {"amount":0,"since":day,"due":day+rng.randi_range(1,7)})
		debt["amount"] = int(debt["amount"]) + current_total
		var purchases: Array = debt.get("purchases", [])
		var descriptions: PackedStringArray = []
		for item in current_order:
			descriptions.append("%s x%d" % [item["name"], item["qty"]])
		purchases.append("Day %d | %s | ₱%d" % [day, ", ".join(descriptions), current_total])
		debt["purchases"] = purchases
		debts[current_name] = debt
		daily_credit += current_total
	elif current_gcash:
		if current_fake:
			daily_fraud += current_total
			recognized = 0
		else:
			gcash += float(current_total)
			daily_gcash += current_total
			wallet_history.append("Day %d | Incoming ₱%d" % [day,current_total])
	else:
		_audio_play("cash_register")
		cash += float(current_total)
	total_sales += float(recognized)
	var profit := recognized - current_cost
	total_profit += profit
	daily_customers += 1
	for sold in current_order:
		var sold_name := str(sold["name"])
		var sold_qty := int(sold["qty"])
		daily_units += sold_qty
		daily_items[sold_name] = int(daily_items.get(sold_name, 0)) + sold_qty
	if recognized > 0:
		lifetime_sales += 1
		for item in current_order:
			var idx := int(item["index"])
			product_sales[idx] = int(product_sales.get(idx, 0)) + int(item["qty"])
	daily_sales += recognized
	daily_cost += current_cost
	var sale_message := "ORDER COMPLETE!\n"
	for item in current_order:
		sale_message += "%s x%d\n" % [item["name"], item["qty"]]
	sale_message += ("Utang recorded\n" if current_credit else ("Unpaid payment claim\n" if current_fake else ("GCash (no fee)\n" if current_gcash else "Cash\n")))
	sale_message += "Total: ₱%d  |  Paid: ₱%d  |  Change: ₱%d\nProfit: ₱%d" % [current_total, current_payment, change, profit]
	_show_message(sale_message)
	var departing := customers[0]
	var order_bubble := departing.get_node_or_null("OrderBubble")
	if order_bubble != null:
		order_bubble.queue_free()
	customers.remove_at(0)
	if not bool(departing.get_meta("is_lebron", false)) and rng.randf() < 0.45 and _assign_customer_seat(departing):
		pass
	else:
		departing.queue_free()
	current_order.clear()
	current_total = 0
	current_cost = 0
	current_payment = 0
	customer_ready = false
	_update_hud()
	_update_order_display()
	if customers.is_empty():
		ui_customer.text = "Sale complete! Waiting for the next customer."
	else:
		ui_customer.text = "Sale complete! The next customer is moving to the window."

func _shelf_capacity(index: int) -> int:
	var count: int = 0
	for display in displays:
		if is_instance_valid(display) and int(display.get_meta("product_index", -1)) == index:
			count += 1
	return count

func _update_hud() -> void:
	var used: Dictionary = {}
	for index in range(products.size()):
		var capacity: int = _shelf_capacity(index)
		var excess: int = maxi(0, int(products[index]["stock"]) - capacity)
		if excess > 0:
			products[index]["stock"] -= excess
			reserve[index] = int(reserve.get(index, 0)) + excess
	for display in displays:
		if not is_instance_valid(display):
			continue
		var index := int(display.get_meta("product_index", -1))
		if index < 0 or index >= products.size():
			display.visible = false
			continue
		var slot: int = int(used.get(index, 0))
		display.visible = slot < int(products[index]["stock"])
		used[index] = slot + 1
	for label in shelf_stock_labels:
		if not is_instance_valid(label):
			continue
		var group := label.get_parent()
		var first := group.get_child(0)
		var index := int(first.get_meta("product_index"))
		var visible_count: int = 0
		for child in group.get_children():
			if child is MeshInstance3D and child.visible:
				visible_count += 1
		if index >= 0 and index < products.size():
			label.text = "%s | %d" % [products[index]["name"], visible_count]
	_refresh_reserve_visuals()
	if ui_money:
		ui_money.text = "7-EVELYN\nCash: ₱%.0f | GCash: ₱%.0f" % [cash, gcash]
	if ui_inventory:
		var total_stock := 0
		for item in products:
			total_stock += int(item["stock"])
		ui_inventory.text = "Products: %d    Total stock: %d | Reserve: %d/%d" % [products.size(), total_stock, _reserve_count(), _storage_capacity()]

func _show_message(message: String) -> void:
	if message.begins_with("Wait") or message.begins_with("Customer did not") or message.begins_with("You already") or message.begins_with("Out of stock") or message.begins_with("Wrong") or message.begins_with("Cooling unavailable"):
		_audio_play("error")
	if ui_message:
		ui_message.text = message
		message_time = 6.0

func _update_aim() -> void:
	if not camera or not ui_aim:
		return
	if is_instance_valid(aimed):
		var old_mat := aimed.material_override as StandardMaterial3D
		if old_mat != null:
			old_mat.emission_enabled = false
	aimed = null
	var best := 0.045
	var center := get_viewport().get_visible_rect().size * 0.5
	var ray := camera.project_ray_normal(center)
	for display in displays:
		if not is_instance_valid(display) or (not display.visible and restock_load.is_empty() and cargo.is_empty()) or player.global_position.distance_to(display.global_position) > 3.0:
			continue
		var direction := display.global_position - camera.global_position
		if direction.dot(ray) <= 0.0:
			continue
		var error := 1.0 - direction.normalized().dot(ray)
		if error < best:
			best = error
			aimed = display
	ui_aim.text = "+"
	if is_instance_valid(aimed):
		var mat := aimed.material_override as StandardMaterial3D
		if mat != null:
			mat.emission_enabled = true
			mat.emission = Color(0.5, 0.45, 0.12)
		var index := int(aimed.get_meta("product_index"))
		ui_aim.text += "\n%s | Stock: %d" % [products[index]["name"], products[index]["stock"]]
	if _near_stock_door():
		ui_aim.text = "+\nPush door to enter or leave"
	if _at_counter() and not is_instance_valid(aimed):
		ui_aim.text = "+\nE: Deliver / Checkout"
	if _aiming_at_utang_book():
		ui_aim.text = "+\nE: Open Utang Notebook"
	if not cargo.is_empty():
		ui_aim.text += "\nE: Stock matching display or store on rack"
	else:
		for box in boxes:
			if player.global_position.distance_to(box.global_position) < 2.3:
				ui_aim.text = "+\nE: Pick up delivery box"
				break
	if seated:
		ui_aim.text = "+\nE / Space: Stand up"
	elif _nearest_seat() != null and cargo.is_empty() and restock_load.is_empty() and carried.is_empty():
		ui_aim.text = "+\nE: Sit down"
	var carried_lines: PackedStringArray = []
	for index in carried:
		carried_lines.append("%s x%d" % [products[index]["name"], carried[index]])
	for index in cargo:
		carried_lines.append("Delivery: %s x%d" % [products[index]["name"], cargo[index]])
	for index in restock_load:
		carried_lines.append("Restock: %s x%d" % [products[index]["name"], restock_load[index]])
	ui_hand.text = "Holding: " + ("Nothing" if carried_lines.is_empty() else "\n" + "\n".join(carried_lines))

func _at_counter() -> bool:
	return absf(player.position.x) < 3.0 and player.position.z < -2.8 and player.position.z > -5.0

func _aiming_at_utang_book() -> bool:
	return player.global_position.distance_to(Vector3(-1.25,0,-5.4)) < 2.0 and camera_pivot.global_transform.basis.z.dot((camera_pivot.global_position - Vector3(-1.25,0.94,-5.4)).normalized()) > 0.96

func _interact() -> void:
	if _aiming_at_utang_book():
		_show_debts()
		return
	if furniture_phase == 2 and is_instance_valid(tricycle) and not furniture_orders.is_empty():
		var rider := tricycle.get_node("Rider") as Node3D
		if player.global_position.distance_to(rider.global_position) < 3.0:
			var delivered_count := 0
			while not furniture_orders.is_empty():
				var order: Dictionary = furniture_orders.pop_front()
				if _furniture_count(int(order["kind"]),false) >= _furniture_limit(int(order["kind"])):
					cash += int(order.get("paid",0))
					continue
				_make_rack(order["pos"],int(order["kind"]),float(order["angle"]))
				furniture.back().set_meta("paid",order["paid"])
				delivered_count += 1
			tricycle.get_node("FurnitureCargo").queue_free()
			furniture_phase = 3
			_update_hud()
			_save_game()
			_show_message("Delivery claimed. %d furniture items installed!" % delivered_count)
			return
	if seated:
		_stand_up()
		return
	if not is_instance_valid(placement) and cargo.is_empty() and restock_load.is_empty() and carried.is_empty():
		var seat := _nearest_seat()
		if seat != null:
			_sit_down(seat)
			return
	if is_instance_valid(placement):
		return
	if not cargo.is_empty() or not restock_load.is_empty():
		var load_items: Dictionary = cargo if not cargo.is_empty() else restock_load
		if _near_rack():
			var space := maxi(0, _storage_capacity() - _reserve_count())
			var stored := 0
			for index in load_items.keys():
				var amount := mini(space, int(load_items[index]))
				if amount <= 0:
					continue
				reserve[index] = int(reserve.get(index, 0)) + amount
				load_items[index] = int(load_items[index]) - amount
				if int(load_items[index]) == 0:
					load_items.erase(index)
				space -= amount
				stored += amount
			_show_message("Stored %d products. Remaining items stay in your hands." % stored)
		elif is_instance_valid(aimed):
			var idx := int(aimed.get_meta("product_index"))
			var amount := mini(int(load_items.get(idx, 0)), maxi(0, _shelf_capacity(idx) - int(products[idx]["stock"])))
			if amount > 0:
				products[idx]["stock"] += amount
				load_items[idx] = int(load_items[idx]) - amount
				if int(load_items[idx]) == 0:
					load_items.erase(idx)
				_show_message("Stocked %d products. Store excess on a stockroom rack." % amount)
			else:
				_show_message("Wrong display or display full.")
		else:
			_show_message("Aim at a matching display or go to a stockroom rack.")
		if cargo.is_empty() and is_instance_valid(cargo_mesh):
			cargo_mesh.queue_free()
		_update_hud()
		return
	if _near_rack() and not reserve.is_empty():
		restock_load = reserve.duplicate()
		reserve.clear()
		_update_hud()
		_show_message("Products collected. Aim at matching displays and press E.")
		return
	for box in boxes:
		if player.global_position.distance_to(box.global_position) < 2.3:
			cargo = box.get_meta("contents")
			boxes.erase(box)
			box.queue_free()
			cargo_mesh = MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.55, 0.4, 0.45)
			cargo_mesh.mesh = mesh
			cargo_mesh.material_override = materials.wood
			camera_pivot.add_child(cargo_mesh)
			cargo_mesh.position = Vector3(0.35, -0.45, -0.65)
			_show_message("Box collected! Stock displays directly or store on a rack.")
			return
	if _at_counter() and not is_instance_valid(aimed):
		if not customer_ready:
			_show_message("Wait for the customer to reach the window.")
			return
		var delivered_now: int = 0
		for item in current_order:
			var index: int = int(item["index"])
			var needed: int = int(item["qty"]) - int(item["delivered"])
			var amount: int = mini(needed, int(carried.get(index, 0)))
			if amount > 0:
				item["delivered"] = int(item["delivered"]) + amount
				carried[index] = int(carried[index]) - amount
				if int(carried[index]) == 0:
					carried.erase(index)
				delivered_now += amount
		_refresh_hand()
		_update_order_display()
		for item in current_order:
			if int(item["delivered"]) < int(item["qty"]):
				_show_message("Delivered %d items. Collect the remaining requested products." % delivered_now)
				return
		_try_serve_customer()
		return
	if not is_instance_valid(aimed):
		_show_message("Move closer and aim at a shelf product.")
		return
	var index := int(aimed.get_meta("product_index"))
	if current_order.is_empty() or not customer_ready:
		_show_message("Wait for an active customer order.")
		return
	var remaining_requested: int = 0
	for item in current_order:
		if int(item["index"]) == index:
			remaining_requested += maxi(0, int(item["qty"]) - int(item["delivered"]))
	if remaining_requested <= 0:
		_show_message("Customer did not order this product or it is already delivered.")
		return
	if int(carried.get(index, 0)) >= remaining_requested:
		_show_message("You already collected the requested quantity.")
		return
	if not _product_available(index):
		_show_message("Cooling unavailable: pay electricity bill.")
		return
	if int(products[index]["stock"]) <= 0:
		_show_message("Out of stock.")
		return
	_audio_play("pickup")
	carried[index] = int(carried.get(index, 0)) + 1
	products[index]["stock"] = int(products[index]["stock"]) - 1
	_refresh_hand()
	_update_hud()

func _refresh_hand() -> void:
	if is_instance_valid(held_mesh):
		held_mesh.queue_free()
	held_mesh = null
	if carried.is_empty():
		return
	var index: int = int(carried.keys().back())
	for display in displays:
		if int(display.get_meta("product_index")) == index:
			held_mesh = _packaged_product(index, Vector3(0.26,0.32,0.24))
			held_mesh.scale *= 0.7
			camera_pivot.add_child(held_mesh)
			held_mesh.position = Vector3(0.45, -0.48, -0.55)
			break

func _return_item() -> void:
	if carried.is_empty():
		return
	for index in carried:
		products[index]["stock"] = int(products[index]["stock"]) + int(carried[index])
	_audio_play("return")
	carried.clear()
	_refresh_hand()
	_update_hud()
	_show_message("All carried items returned to stock.")


func _open_checkout() -> void:
	if checkout_open:
		return
	checkout_open = true
	selected_change = 0
	change_history.clear()
	register_needed = null
	register_given = null
	register_confirm = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	checkout_layer = CanvasLayer.new()
	checkout_layer.layer = 20
	add_child(checkout_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.04, 0.82)
	checkout_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.theme = _register_theme()
	panel.custom_minimum_size = Vector2(460, 0)
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	_add_brand_logo(column, 48.0)
	var heading := Label.new()
	heading.text = "LISTA NG UTANG" if current_credit else ("GCASH — VERIFY PAYMENT" if current_gcash else "CASHIER — GIVE CHANGE")
	heading.add_theme_font_size_override("font_size", 24)
	column.add_child(heading)
	checkout_label = Label.new()
	checkout_label.add_theme_font_size_override("font_size", 20)
	column.add_child(checkout_label)
	if current_gcash and not current_credit:
		var receipt := TextureRect.new()
		var receipt_image := Image.new()
		var encoded: String = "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" if current_fake else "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"
		if receipt_image.load_png_from_buffer(Marshalls.base64_to_raw(encoded)) == OK:
			receipt.texture = ImageTexture.create_from_image(receipt_image)
		receipt.custom_minimum_size = Vector2(220, 260)
		receipt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		receipt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		column.add_child(receipt)
		var receipt_text := Label.new()
		receipt_text.text = "FAKE — NOT A REAL RECEIPT\nAmount claimed: ₱%d" % (46000 if current_fake else current_total)
		receipt_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(receipt_text)
	var cash_mode := not current_gcash and not current_credit
	if cash_mode:
		var totals := HBoxContainer.new()
		column.add_child(totals)
		register_needed = _register_total(totals, "CHANGE NEEDED")
		register_given = _register_total(totals, "CHANGE GIVEN")
		var grid := GridContainer.new()
		grid.columns = 5
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		column.add_child(grid)
		for denomination in [1000, 500, 200, 100, 50, 20, 10, 5, 1]:
			var button := Button.new()
			button.text = "₱%d" % denomination
			button.icon = _register_money_icon(denomination)
			button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			button.expand_icon = true
			button.custom_minimum_size = Vector2(105, 105)
			button.pressed.connect(_add_change.bind(int(denomination)))
			grid.add_child(button)
	checkout_feedback = Label.new()
	column.add_child(checkout_feedback)
	var actions := HBoxContainer.new()
	column.add_child(actions)
	if cash_mode:
		_register_action(actions, "Undo", _undo_change)
		_register_action(actions, "Reset", _reset_change)
	var confirm := Button.new()
	confirm.text = "Accept utang" if current_credit else "Confirm payment"
	confirm.custom_minimum_size.y = 46
	confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm.pressed.connect(_confirm_change)
	actions.add_child(confirm)
	if cash_mode:
		register_confirm = confirm
		confirm.add_theme_stylebox_override("normal", _mart_style(Color("315c35"), Color("77934d"), 6))
		_register_action(actions, "Close", _cancel_register)
	if current_credit or current_gcash:
		_menu_button(column, "Decline / request cash", _request_cash)
	if current_gcash:
		_menu_button(column, "Check phone transaction history", _verify_wallet)
	_refresh_checkout()

func _add_change(amount: int) -> void:
	change_history.append(amount)
	selected_change += amount
	_refresh_checkout()

func _reset_change() -> void:
	change_history.clear()
	selected_change = 0
	_refresh_checkout()

func _refresh_checkout() -> void:
	if current_credit:
		checkout_label.text = "%s requests utang: ₱%d\nExisting debt: ₱%d / ₱300" % [current_name,current_total,int(debts.get(current_name, {}).get("amount",0))]
		checkout_feedback.text = "Accept credit or request cash."
		return
	if current_gcash:
		checkout_label.text = "GCash payment: ₱%d\nFee: ₱0\nYou receive: ₱%d" % [current_total, current_total]
		checkout_feedback.text = "Customer claims payment. Check your wallet before releasing goods."
		return
	checkout_label.text = "Order total: ₱%d\nCustomer paid: ₱%d\nChange required: ₱%d\nSelected change: ₱%d" % [current_total, current_payment, current_payment - current_total, selected_change]
	if is_instance_valid(register_needed):
		register_needed.text = "₱%d" % (current_payment - current_total)
		register_given.text = "₱%d" % selected_change
		register_confirm.disabled = selected_change != current_payment - current_total
	checkout_feedback.text = "Exact change — ready to confirm." if selected_change == current_payment - current_total else ("Too much change!" if selected_change > current_payment - current_total else "Remaining: ₱%d" % (current_payment - current_total - selected_change))

func _confirm_change() -> void:
	if current_credit and int(debts.get(current_name, {}).get("amount",0)) + current_total > 300:
		checkout_feedback.text = "Credit limit exceeded. Request cash instead."
		return
	if current_gcash and not current_verified and not current_delay:
		checkout_feedback.text = "Check wallet and verify payment before accepting."
		return
	if current_gcash and current_delay:
		checkout_feedback.text = "Payment pending. Check wallet again or request cash."
		return
	var required_change := 0 if current_credit else current_payment - current_total
	if selected_change != required_change:
		_change_reputation(-3)
		checkout_feedback.text = "Not enough change!" if selected_change < required_change else "Too much change! Reset and try again."
		return
	checkout_open = false
	checkout_layer.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_finish_sale()


func _open_phone() -> void:
	_mart_phone_home()

func _open_supplier() -> void:
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var column := _phone_screen()
	_add_brand_logo(column, 48.0)
	_phone_heading(column, "Supplier catalog")
	var heading := Label.new()
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.text = "SUPPLIER | Today: %d%% promotion | Bulk 20+: extra 5%%" % _supplier_discount()
	heading.add_theme_font_size_override("font_size", 18)
	column.add_child(heading)
	phone_total = null
	quantities.clear()
	var search := LineEdit.new()
	search.placeholder_text = "Search products..."
	column.add_child(search)
	var category := OptionButton.new()
	for name in ["All products", "Drinks", "Food and snacks", "Household"]:
		category.add_item(name)
	column.add_child(category)
	var product_rows := VBoxContainer.new()
	product_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(product_rows)
	for i in range(products.size()):
		var card := PanelContainer.new()
		var card_style := _mart_style(Color("22382f"), Color("527662"), 10)
		card_style.content_margin_left = 8
		card_style.content_margin_right = 8
		card_style.content_margin_top = 8
		card_style.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", card_style)
		product_rows.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var picture := TextureRect.new()
		picture.custom_minimum_size = Vector2(64, 76)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture = _product_thumbnail(i)
		row.add_child(picture)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = str(products[i]["name"])
		label.add_theme_font_size_override("font_size", 16)
		details.add_child(label)
		var price := Label.new()
		price.text = "₱%d / unit" % products[i]["cost"]
		price.add_theme_color_override("font_color", Color("ffcf83"))
		details.add_child(price)
		var stock_label := Label.new()
		stock_label.text = "Shelf %d | Reserve %d" % [products[i]["stock"], int(reserve.get(i, 0))]
		stock_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stock_label.add_theme_font_size_override("font_size", 12)
		details.add_child(stock_label)
		var qty := SpinBox.new()
		qty.min_value = 0
		qty.max_value = 99
		qty.step = 1
		qty.custom_minimum_size.x = 68
		qty.get_line_edit().add_theme_font_size_override("font_size", 15)
		details.add_child(qty)
		quantities.append(qty)
		qty.value_changed.connect(_phone_changed)
	var filter_rows := func():
		for i in range(product_rows.get_child_count()):
			var product_row := product_rows.get_child(i) as Control
			var name := str(products[i]["name"]).to_lower()
			var group := 2
			for word in ["coke", "water", "coffee", "cola", "juice", "sprite", "royal", "root beer", "mountain dew", "drink", "nilo"]:
				if name.contains(word): group = 1
			for word in ["soap", "shampoo", "detergent", "toothpaste", "dishwash"]:
				if name.contains(word): group = 3
			product_row.visible = name.contains(search.text.strip_edges().to_lower()) and (category.selected == 0 or category.selected == group)
	search.text_changed.connect(func(_query: String): filter_rows.call())
	category.item_selected.connect(func(_index: int): filter_rows.call())
	phone_total = Label.new()
	phone_total.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(phone_total)
	phone_status = Label.new()
	phone_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(phone_status)
	var order := Button.new()
	order.text = "Review order"
	column.add_child(order)
	order.pressed.connect(func():
		var count := 0
		for qty in quantities:
			count += int(qty.value)
		if count == 0:
			phone_status.text = "Select at least one product."
			return
		phone_status.text = "Review quantities and total above, then confirm."
		order.disabled = true
		var confirm := Button.new()
		confirm.text = "Confirm supplier order"
		column.add_child(confirm)
		column.move_child(confirm, order.get_index() + 1)
		confirm.pressed.connect(_place_order)
		var cancel := Button.new()
		cancel.text = "Cancel review"
		column.add_child(cancel)
		column.move_child(cancel, confirm.get_index() + 1)
		cancel.pressed.connect(func():
			confirm.queue_free()
			cancel.queue_free()
			order.disabled = false
			_phone_changed(0)))
	_menu_button(column, "Repeat last order (review quantities)", _repeat_supplier_order)
	_menu_button(column, "Demand and low stock report", _show_demand_report)
	if not store_open:
		_menu_button(column, "Skip to next morning", func():
			_close_phone()
			_admin_skip_day()
		)
	_menu_button(column, "Back to phone home", func():
		_close_phone(true)
		_open_phone()
	)
	_phone_changed(0)

func _spend_business_funds(amount: float) -> void:
	var wallet_used := minf(gcash, amount)
	gcash -= wallet_used
	cash -= amount - wallet_used

func _phone_changed(_value: float) -> void:
	if not is_instance_valid(phone_total) or not phone_open:
		return
	var cost: int = 0
	for i in range(quantities.size()):
		cost += _supplier_line_cost(i, int(quantities[i].value))
	phone_total.text = "Order: ₱%d | Cash: ₱%.2f | GCash: ₱%.2f" % [cost, cash, gcash]
	phone_status.text = "Delivery in progress" if truck_phase != 0 else "Select quantities to order."

func _close_phone(navigating: bool = false) -> void:
	if phone_slide != null and phone_slide.is_valid():
		phone_slide.kill()
	phone_open = false
	if is_instance_valid(phone_layer):
		var old_layer := phone_layer
		if navigating:
			old_layer.visible = false
			old_layer.queue_free()
		elif is_instance_valid(phone_frame):
			var tween := create_tween()
			tween.tween_property(phone_frame, "position:y", get_viewport().get_visible_rect().size.y + 20.0, 0.18)
			tween.tween_callback(old_layer.queue_free)
		else:
			old_layer.queue_free()
	phone_frame = null
	if not navigating:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _place_order() -> void:
	if truck_phase != 0 or furniture_phase != 0:
		phone_status.text = "Delivery garage occupied. Claim or wait for the current delivery."
		return
	var order: Dictionary = {}
	var cost: int = 0
	for i in range(quantities.size()):
		var qty := int(quantities[i].value)
		if qty > 0:
			order[i] = qty
			cost += _supplier_line_cost(i, qty)
	if order.is_empty() or cost > cash + gcash:
		phone_status.text = "Select products and make sure you have enough funds."
		return
	_spend_business_funds(float(cost))
	daily_purchases += cost
	pending = order
	last_supplier_order = order.duplicate()
	_update_hud()
	_close_phone()
	_spawn_truck()
	if admin_instant_delivery:
		truck.position = TRUCK_STOP
		_update_delivery(0.0)
	_show_message("Order placed! Delivery truck will enter the garage.")

func _spawn_truck() -> void:
	truck = Node3D.new()
	add_child(truck)
	truck.position = TRUCK_SPAWN
	_add_box(truck, "Cargo", Vector3(0, 1.45, 0.6), Vector3(2.0, 1.9, 3.0), materials.white, false)
	_add_box(truck, "Cab", Vector3(0, 1.05, 2.5), Vector3(1.9, 1.2, 1.4), materials.blue, false)
	_add_box(truck, "Windshield", Vector3(0, 1.4, 3.21), Vector3(1.6, 0.45, 0.04), materials.black, false)
	for x in [-1.0, 1.0]:
		for z in [-0.5, 2.5]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.4
			cylinder.bottom_radius = 0.4
			cylinder.height = 0.25
			wheel.mesh = cylinder
			wheel.material_override = materials.black
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.4, z)
			truck.add_child(wheel)
	truck_phase = 1

func _update_delivery(delta: float) -> void:
	if truck_phase == 1:
		truck.position = truck.position.move_toward(TRUCK_STOP, delta * 3.0)
		if truck.position.distance_to(TRUCK_STOP) < 0.05:
			var box := Node3D.new()
			add_child(box)
			box.position = DROP_POS + Vector3(float(boxes.size() % 3) * 0.65 - 0.65, 0.25, float(boxes.size() / 3) * 0.5)
			box.set_meta("contents", pending.duplicate())
			_add_box(box, "Delivery Box", Vector3.ZERO, Vector3(0.6, 0.5, 0.6), materials.wood, false)
			boxes.append(box)
			pending.clear()
			truck_phase = 2
			_audio_play("truck")
			_show_message("Delivery arrived inside the garage! Collect the box with E.")
	elif truck_phase == 2:
		truck.position = truck.position.move_toward(TRUCK_SPAWN, delta * 3.0)
		if truck.position.distance_to(TRUCK_SPAWN) < 0.05:
			truck.queue_free()
			truck_phase = 0


func _build_business() -> void:
	store_sign = Label3D.new()
	store_sign.position = Vector3(0, 2.65, -5.9)
	store_sign.font_size = 48
	store_sign.pixel_size = 0.008
	store_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(store_sign)
	shop_light = OmniLight3D.new()
	shop_light.position = Vector3(0, 3.3, 0)
	shop_light.omni_range = 14.0
	shop_light.light_color = Color(1.0,0.91,0.78)
	add_child(shop_light)
	business_label = Label.new()
	ui_money.get_parent().add_child(business_label)
	_refresh_business()

func _toggle_store() -> void:
	if not _at_counter():
		_show_message("Go to the service counter and press F to toggle the sign.")
		return
	store_open = not store_open
	if not store_open:
		# Return any unpaid delivered goods before dismissing the queue.
		for item in current_order:
			var index := int(item["index"])
			products[index]["stock"] = int(products[index]["stock"]) + int(item["delivered"])
		for customer in customers:
			customer.queue_free()
		customers.clear()
		current_order.clear()
		current_total = 0
		current_cost = 0
		current_payment = 0
		customer_ready = false
		service_wait = 0.0
		_update_hud()
	else:
		_spawn_customer()
	_refresh_business()
	_show_message("Store OPEN" if store_open else "Store CLOSED")

func _update_business(delta: float) -> void:
	# Scale business time and electricity together.
	var game_minutes := delta * 24.0 / day_duration_minutes
	minute_of_day += game_minutes
	var charge := 0.0 if power_cut else game_minutes * (150.0 + (25.0 if store_open else 0.0) + _appliance_power()) / 10080.0
	power_due += charge
	daily_power += charge
	weather_clock += game_minutes
	if weather_clock >= 90.0:
		weather_clock = 0.0
		weather = rng.randi_range(0, 3)
		_refresh_business()
	if minute_of_day >= 1440.0:
		report_history = _report_text()
		var best := "None"
		var best_qty := 0
		for item_name in daily_items:
			if int(daily_items[item_name]) > best_qty:
				best = str(item_name)
				best_qty = int(daily_items[item_name])
		report_history += "\nCustomers served: %d\nProducts sold: %d\nBest seller: %s (%d)" % [daily_customers, daily_units, best, best_qty]
		report_pending = true
		daily_customers = 0
		daily_units = 0
		daily_items.clear()
		day += 1
		if (day - 1) % 7 == 0:
			power_due = maxf(power_due, 150.0)
			billed = power_due
			bill_deadline = day + 2
			bill_notice = true
		if billed > 0.0 and day > bill_deadline:
			power_cut = true
		_refresh_business()
		minute_of_day -= 1440.0
		daily_sales = 0
		daily_walkouts = 0
		daily_gcash = 0
		daily_credit = 0
		daily_repaid = 0
		daily_fraud = 0
		_collect_due_debts()
		daily_wages = 0
		daily_cost = 0
		daily_purchases = 0
		daily_power = 0.0
	var daylight := clampf(sin((minute_of_day - 360.0) / 720.0 * PI), 0.0, 1.0)
	var weather_factor: float = [1.0, 0.7, 0.45, 0.25][weather]
	sun.light_energy = 0.04 + daylight * weather_factor * 1.25
	var warmth := clampf(1.0 - daylight * 1.7, 0.0, 1.0)
	sun.light_color = Color(1.0, 0.96, 0.88).lerp(Color(1.0, 0.64, 0.38), warmth)
	sun.rotation_degrees = Vector3(-18.0 - daylight * 54.0, -65.0 + (minute_of_day / 1440.0) * 160.0, 0.0)
	world_env.background_color = Color(0.05, 0.08, 0.15).lerp(Color(0.48, 0.65, 0.8), daylight * weather_factor)
	world_env.fog_light_color = world_env.background_color
	world_env.ambient_light_energy = 0.22 + daylight * 0.48 * weather_factor
	world_env.fog_density = 0.0015 + (1.0 - weather_factor) * 0.008
	for lamp in barangay_lamps:
		lamp.light_energy = 0.85 if daylight < 0.15 else 0.0
	shop_light.light_energy = (1.3 - daylight * 0.7) if store_open and not power_cut else 0.0
	business_label.text = "Day %d | %02d:%02d\n%s | Queue: %d" % [day, floori(minute_of_day / 60.0), int(minute_of_day) % 60, "OPEN" if store_open else "CLOSED", customers.size()]
	if phone_open and is_instance_valid(business_phone):
		business_phone.text = "Lifetime sales: ₱%.2f | Profit: ₱%d\n%s\n\n" % [total_sales, total_profit, ui_inventory.text] + _report_text() + "\n\nPrevious day:\n" + report_history + "\n" + _bill_text()

func _refresh_business() -> void:
	store_sign.text = "OPEN [F]" if store_open else "CLOSED [F]"
	store_sign.modulate = Color.GREEN if store_open else Color.SALMON
	shop_light.light_energy = 1.1 if store_open and not power_cut else 0.0
	if is_instance_valid(customer_timer):
		customer_timer.wait_time = float([4.0, 6.0, 10.0, 16.0][weather]) * _reputation_interval() * float(EVENT_FACTORS[_event_for_day(day)])

func _demand_pick(indices: Array[int]) -> int:
	var preferred: Array = [[0, 3], [1, 7], [2, 5], [2, 4]][weather]
	var weighted: Array[int] = []
	for pos in range(indices.size()):
		weighted.append(pos)
		if indices[pos] in preferred:
			for n in range(5):
				weighted.append(pos)
		var product: Dictionary = products[indices[pos]]
		var name_lower := str(product["name"]).to_lower()
		var event := _event_for_day(day)
		var keywords: Array = [[], ["cola", "coke", "soda", "rice", "juice"], [], ["water", "ice", "cola", "coke", "juice"], ["piattos", "chocnut", "biscuits", "crackers", "bread"], []][event]
		var affordable := float(product["price"]) <= float(product["cost"]) * 1.8
		if affordable:
			weighted.append(pos)
			for word in keywords:
				if name_lower.contains(str(word)):
					for n in range(5):
						weighted.append(pos)
					break
	return weighted[rng.randi_range(0, weighted.size() - 1)]

func _report_text() -> String:
	return "DAY %d REPORT\nSales: ₱%d\nCash sales: ₱%d\nGCash sales: ₱%d\nCost of goods sold: ₱%d\nStock purchases (cash out): ₱%d\nElectricity expense: ₱%.2f\nNet profit: ₱%.2f\nUnpaid electricity: ₱%.2f" % [day, daily_sales, daily_sales - daily_gcash - daily_credit, daily_gcash, daily_cost, daily_purchases, daily_power, daily_sales - daily_cost - daily_power - daily_wages, power_due] + "\nCredit sales: ₱%d\nDebt repayments: ₱%d\nUnpaid payment claims: ₱%d" % [daily_credit,daily_repaid,daily_fraud] + "\nReputation: %d/100 (%s)\nCustomer walkouts: %d" % [reputation,_reputation_title(),daily_walkouts] + "\nEmployee wages: ₱%d" % daily_wages

func _show_business_phone() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var column := _phone_screen()
	_phone_heading(column, "Business reports")
	_phone_card(column, "Today’s sales", "₱%d" % daily_sales)
	_phone_card(column, "Net profit", "₱%.2f" % (daily_sales - daily_cost - daily_power - daily_wages))
	business_phone = Label.new()
	business_phone.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(business_phone)
	business_phone.text = _report_text() + "\n\nPrevious day:\n" + report_history + "\n" + _bill_text()
	var pay := Button.new()
	pay.text = "Pay electricity bill"
	column.add_child(pay)
	var status := Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	pay.pressed.connect(func():
		var amount := ceilf(billed * 100.0) / 100.0
		if cash + gcash >= amount and amount > 0.0:
			_spend_business_funds(amount)
			power_due = maxf(0.0, power_due - billed)
			billed = 0.0
			power_cut = false
			_refresh_business()
			_update_hud()
			status.text = "Paid ₱%.2f" % amount
		else:
			status.text = "Insufficient funds or no bill due."
	)
	if not store_open:
		_menu_button(column, "Skip to next morning", func():
			_close_phone()
			_admin_skip_day()
		)
	var close := Button.new()
	close.text = "Close phone (Tab)"
	column.add_child(close)
	close.pressed.connect(_close_phone)

func _update_push_door(delta: float) -> void:
	if not is_instance_valid(stock_door):
		return
	# Only contact with the door sets the opening direction.
	# Keep it open until the player clears the swing area.
	var offset := Vector2(player.position.x - 2.5, player.position.z - 6.5)
	if offset.length() > 2.7:
		door_target = 0.0
	if absf(door_target - audio_door_target) > 0.1:
		audio_door_target = door_target
		_audio_play("door")
	stock_door.rotation.y = move_toward(stock_door.rotation.y, door_target, delta * (4.5 if absf(door_target) > 0.1 else 1.8))

func _near_stock_door() -> bool:
	return is_instance_valid(stock_door) and Vector2(player.position.x - 2.5, player.position.z - 6.5).length() < 3.0

func _build_stockroom() -> void:
	_add_box(self,"Stockroom left shoulder",Vector3(-6.5,1.8,6.5),Vector3(3,3.6,0.3),materials.wall)
	_add_box(self,"Stockroom right shoulder",Vector3(6.5,1.8,6.5),Vector3(3,3.6,0.3),materials.wall)
	_add_box(self,"Stockroom partition left",Vector3(-1.8,1.8,6.5),Vector3(6.4,3.6,0.22),materials.wall)
	_add_box(self,"Stockroom partition right",Vector3(4.3,1.8,6.5),Vector3(1.4,3.6,0.22),materials.wall)
	_add_box(self,"Door lintel",Vector3(2.5,3.0,6.5),Vector3(2.2,1.2,0.22),materials.wall)
	stock_door = Node3D.new()
	add_child(stock_door)
	stock_door.position = Vector3(1.45,0,6.5)
	_add_box(stock_door,"Wooden door",Vector3(1.05,1.18,0),Vector3(2.1,2.36,0.12),materials.wood)
	_add_box(stock_door,"Handle",Vector3(1.88,1.1,-0.12),Vector3(0.16,0.08,0.15),materials.yellow,false)
	stock_light = OmniLight3D.new()
	stock_light.position = Vector3(0,3.3,10)
	stock_light.omni_range = 10.0
	stock_light.light_energy = 1.3
	add_child(stock_light)
	_add_box(self, "Stockroom floor", Vector3(0,-0.15,10), Vector3(16,0.3,7), materials.floor)
	_add_box(self, "Stockroom back", Vector3(0,1.8,13.5), Vector3(16,3.6,0.3), materials.wall)
	_add_box(self, "Stockroom left", Vector3(-7.85,1.8,10), Vector3(0.3,3.6,7), materials.wall)
	_add_box(self, "Stockroom right", Vector3(7.85,1.8,11.5), Vector3(0.3,3.6,4), materials.wall)
	_add_box(self, "Stockroom roof", Vector3(0,3.75,10), Vector3(16,0.25,7), materials.roof,false)
	_make_rack(Vector3(-5,0,12.85),0,PI)
	_make_rack(Vector3(0,0,12.85),0,PI)
	_add_warehouse_display()
	_add_decor_asset("boxes_for_stockroom.glb", Vector3(6.65000,0.00000,12.35000), Vector3(0.04497,1.12745,-0.00000), Vector3(1.25524,2.25491,1.21410), Vector3(0.94634,1.70000,0.91532), 0, true)
	var label := Label3D.new()
	label.text = "STOCKROOM | E: Store / replenish"
	label.position = Vector3(0,2.8,10)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func _display_piece(pos: Vector3, index: int, size: Vector3, color: Color) -> void:
	var piece := _packaged_product(index, size, true)
	piece.position = pos
	var unit := 0
	for existing in displays:
		if int(existing.get_meta("product_index")) == index and existing.has_meta("unit"):
			unit += 1
	piece.set_meta("unit",unit)
	add_child(piece)
	displays.append(piece)

func _build_window_displays() -> void:
	_add_box(self,"Sachet rail",Vector3(0,3.0,-5.95),Vector3(7.1,0.05,0.05),materials.darkwood,false)
	for i in range(24):
		for j in range(4):
			var color: Color = [Color(0.55,0.22,0.08),Color(0.95,0.7,0.12),Color(0.2,0.5,0.28),Color(0.2,0.4,0.8)][i%4]
			_display_piece(Vector3(-3.45+i*0.30,2.86-j*0.20,-5.95),5 if i < 12 else 6,Vector3(0.22,0.18,0.06),color)
	_make_candy_jar(Vector3(1.9,0.91,-5.25))

func _make_candy_jar(pos: Vector3) -> void:
	var glass := _mat(Color(0.8,0.95,1.0,0.22))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var jar := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.22
	cylinder.bottom_radius = 0.22
	cylinder.height = 0.46
	jar.mesh = cylinder
	jar.material_override = glass
	jar.position = pos + Vector3(0,0.23,0)
	add_child(jar)
	_add_box(self,"Jar lid",pos+Vector3(0,0.48,0),Vector3(0.46,0.06,0.46),materials.red,false)
	for i in range(12):
		_display_piece(pos+Vector3(float(i%3-1)*0.11,0.09+float(i/3)*0.075,0),7,Vector3(0.1,0.06,0.1),Color(0.8,0.35+float(i%3)*0.15,0.12))

func _rack_capacity(rack: Node3D) -> int:
	return 400 if int(rack.get_meta("kind")) == 15 else 100

func _storage_capacity() -> int:
	var total := 0
	for rack in racks:
		total += _rack_capacity(rack)
	return total

func _reserve_count() -> int:
	var count := 0
	for value in reserve.values():
		count += int(value)
	return count

func _near_rack() -> bool:
	for rack in racks:
		if player.global_position.distance_to(rack.global_position) < 2.5:
			return true
	return false

func _make_rack(pos: Vector3, kind: int, angle: float) -> void:
	var rack := Node3D.new()
	add_child(rack)
	rack.position = pos
	rack.rotation.y = angle
	if kind in [16,17,18]:
		_build_outdoor_extra(rack,kind)
		rack.set_meta("kind",kind)
		furniture.append(rack)
		return
	if kind in [7,8,9]:
		_build_seating(rack,kind)
		rack.set_meta("kind",kind)
		furniture.append(rack)
		return
	if kind == 15:
		var metal := _mat(Color("#41474e"))
		_add_box(rack,"Center spine",Vector3(0,1.15,0),Vector3(0.12,2.3,5.4),metal)
		for side in [-1,1]:
			for level in range(4):
				_add_box(rack,"Long shelf",Vector3(side*0.43,0.2+level*0.58,0),Vector3(0.8,0.1,5.4),metal)
		rack.set_meta("kind",kind)
		furniture.append(rack)
		racks.append(rack)
		for side in [-1, 1]:
			for level in range(4):
				for slot in range(3):
					var z := -2.0 + float(slot) * 1.65 + float(level % 2) * 0.25
					_stock_decor_carton(rack, Vector3(float(side)*0.43, 0.25 + float(level)*0.58, z), 0.60, 0.35, 0.76)
		return
	if kind == 14:
		_build_umbrella(rack)
		rack.set_meta("kind",kind)
		furniture.append(rack)
		return
	if kind >= 10:
		_build_dedicated(rack, kind)
		rack.set_meta("kind", kind)
		furniture.append(rack)
		return
	if kind >= 3:
		_build_appliance(rack, kind)
		rack.set_meta("kind", kind)
		furniture.append(rack)
		return
	_add_box(rack,"Base",Vector3(0,0.25,0),Vector3(1.8,0.5,0.8),materials.wood)
	for level in range(1,4):
		_add_box(rack,"Board",Vector3(0,0.25+level*0.6,0),Vector3(1.8,0.1,0.8),materials.darkwood)
	var rack_boxes := rack.get_children()
	if _fit_building_asset(rack, "res://assets/furniture/wooden_shelf.glb", Vector3(-0.022073,0.550411,-0.009217), Vector3(1.821602,1.121740,0.430607), Vector3(1.8,1.8,0.8), Vector3(0,0.9,0), 0.0):
		for part in rack_boxes:
			_hide_furniture_meshes(part)
	rack.set_meta("kind", kind)
	furniture.append(rack)
	if kind == 0:
		racks.append(rack)
		for level in range(3):
			_stock_decor_carton(rack, Vector3(-0.43 if level % 2 == 0 else 0.43, [0.065, 0.665, 1.275][level], 0), 0.66, 0.34, 0.48)
	else:
		# Additional general shelves are dedicated to one category.
		var shelf_number: int = 0
		for existing in furniture:
			if existing != rack and int(existing.get_meta("kind", -1)) == kind:
				shelf_number += 1
		var category_items: Array[int] = [1, 7, _display_catalog_index("Biscuits")]
		match shelf_number % 4:
			1: category_items = [2, _display_catalog_index("Milk"), 2]
			2: category_items = [5, 6, 5]
			3: category_items = [_display_catalog_index("Crackers"), _display_catalog_index("Bread Roll"), 1]
		for n in range(3):
			for x in [-0.48,0.48]:
				_stack_display(rack, Vector3(x,[0.065,0.665,1.275][n]+0.15,0), category_items[n],0.0,2,2,Vector3(0.18,0.30,0.16))

func _furniture_shop() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var column := _phone_screen()
	_phone_heading(column, "Furniture & equipment")
	var status := Label.new()
	status.text = "FURNITURE SHOP"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	var catalog := VBoxContainer.new()
	column.add_child(catalog)
	_refresh_furniture_cart(status, catalog)

func _capacity_group(kind: int) -> int:
	return kind

func _furniture_limit(kind: int) -> int:
	match _capacity_group(kind):
		0: return 8 if expanded else 4
		1: return 4 if selling_expanded else 2
		3,4: return 1
		5: return 1
		10,11,12,13: return 2 if selling_expanded else 1
		6: return 2 if selling_expanded else 1
		14: return 2
		15,18: return 1 if stockroom_stage_two else 0
		16,17: return 2 if stockroom_stage_two else 0
	return 999

func _furniture_count(kind: int, include_cart: bool = true) -> int:
	var group := _capacity_group(kind)
	var count := 2 if group == 1 else 0
	for rack in furniture:
		if is_instance_valid(rack) and _capacity_group(int(rack.get_meta("kind"))) == group:
			count += 1
	for order in furniture_orders:
		if _capacity_group(int(order["kind"])) == group:
			count += 1
	if include_cart:
		for entry in furniture_cart:
			if _capacity_group(entry) == group:
				count += 1
	return count

func _installed_count(kind: int) -> int:
	var count := 2 if kind == 1 else 0
	for rack in furniture:
		if is_instance_valid(rack) and _capacity_group(int(rack.get_meta("kind"))) == kind:
			count += 1
	return count

func _expansion_missing(is_store: bool) -> String:
	var requirements := {1:2,3:1,5:1,6:1,10:1,11:1,12:1,13:1} if is_store else {0:8 if expanded else 4}
	var names := {0:"Storage racks",1:"Shelves",3:"Fridge",5:"Freezer",6:"Glass cabinet",10:"Rice display",11:"Canned goods",12:"Household shelf",13:"Egg display"}
	var missing := PackedStringArray()
	for kind in requirements:
		var count := _installed_count(kind)
		if count < int(requirements[kind]):
			missing.append("%s %d/%d" % [names[kind],count,requirements[kind]])
	return ", ".join(missing)

func _cart_has_space(kind: int) -> bool:
	var original_count := furniture_orders.size()
	for entry in furniture_cart:
		var slot := _free_furniture_slot(entry)
		if slot.is_empty():
			furniture_orders.resize(original_count)
			return false
		furniture_orders.append({"kind":entry,"pos":slot[0],"angle":slot[1]})
	var available := not _free_furniture_slot(kind).is_empty()
	furniture_orders.resize(original_count)
	return available

func _refresh_furniture_cart(window: Label, column: VBoxContainer) -> void:
	for child in column.get_children():
		column.remove_child(child)
		child.queue_free()
	var names := ["Storage rack", "Display shelf", "Stockroom expansion", "Single-door fridge", "Double-door fridge", "Ice cream freezer", "Glass cabinet", "Monoblock chair", "Plastic table", "Wooden bench", "Rice display", "Canned goods shelf", "Household shelf", "Egg display", "Outdoor umbrella", "Long double-sided storage rack", "Concrete picnic table", "Trash bin", "Mini bahay kubo"]
	var status := Label.new()
	status.text = "Pending deliveries: %d%s" % [furniture_orders.size(), " | Ready to claim (E)" if furniture_phase == 2 else ""]
	column.add_child(status)
	for kind in range(19):
		if kind in [2,3]:
			continue
		var button := Button.new()
		button.text = "%s - ₱%d" % [names[kind], FURNITURE_PRICES[kind]]
		if kind not in [7,8,9]:
			button.text += "\n%d/%d installed (%d reserved)" % [_installed_count(kind), _furniture_limit(kind), _furniture_count(kind) - _installed_count(kind)]
		button.disabled = (kind in [7,8,9] and not expanded) or _furniture_count(kind) >= _furniture_limit(kind) or not _cart_has_space(kind)
		if button.disabled:
			if kind in [16,17,18] and not stockroom_stage_two:
				button.tooltip_text = "Requires stockroom expansion 2."
			elif kind in [7,8,9] and not expanded:
				button.tooltip_text = "Requires stockroom expansion 1."
			elif _furniture_count(kind) >= _furniture_limit(kind):
				button.tooltip_text = "Installed: %d | Reserved in cart or delivery: %d | Limit: %d" % [_installed_count(kind), _furniture_count(kind) - _installed_count(kind), _furniture_limit(kind)]
			else:
				button.tooltip_text = "No free designated position. Check pending deliveries and cart."
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(button)
		button.pressed.connect(func():
			if _furniture_count(kind) < _furniture_limit(kind) and _cart_has_space(kind):
				furniture_cart.append(kind)
			_refresh_furniture_cart(window,column))
	var total := 0
	for kind in furniture_cart:
		total += 0 if admin_free_furniture else FURNITURE_PRICES[kind]
	var summary := Label.new()
	summary.text = "Cart: %d items | Total ₱%d" % [furniture_cart.size(),total]
	column.add_child(summary)
	for i in range(furniture_cart.size()):
		var remove := Button.new()
		remove.text = "Remove " + names[furniture_cart[i]]
		column.add_child(remove)
		remove.pressed.connect(func():
			furniture_cart.remove_at(i)
			_refresh_furniture_cart(window,column))
	var buy := Button.new()
	buy.text = "Buy cart"
	buy.disabled = furniture_cart.is_empty()
	column.add_child(buy)
	buy.pressed.connect(func():
		buy.disabled = true
		var review := Label.new()
		review.text = "Confirm %d items for ₱%d?" % [furniture_cart.size(), total]
		column.add_child(review)
		_menu_button(column, "Confirm purchase", func(): _checkout_furniture(window,column))
		_menu_button(column, "Cancel review", func(): _refresh_furniture_cart(window,column)))
	for is_store in [true,false]:
		var upgrade := Button.new()
		upgrade.text = "Expand selling area - ₱15000" if is_store else "Expand stockroom - ₱15000"
		upgrade.disabled = selling_expanded if is_store else stockroom_stage_two
		if not is_store and expanded:
			upgrade.text = "Stockroom expansion 2 - ₱15000"
		var missing := _expansion_missing(is_store)
		if not upgrade.disabled and not missing.is_empty():
			upgrade.disabled = true
			var requirement := Label.new()
			requirement.text = "Install first: " + missing
			requirement.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			column.add_child(requirement)
		column.add_child(upgrade)
		upgrade.pressed.connect(func():
			if not _expansion_missing(is_store).is_empty():
				return
			var price := 0 if admin_free_furniture else 15000
			if cash + gcash < price:
				window.text = "Insufficient funds"
				return
			_spend_business_funds(price)
			furniture_expense += price
			if is_store:
				_expand_selling_area()
			else:
				if expanded:
					_expand_stockroom_two()
				else:
					_expand_store()
			_update_hud()
			_save_game()
			_refresh_furniture_cart(window,column))

func _checkout_furniture(window: Label, column: VBoxContainer) -> void:
	for kind in furniture_cart:
		if _furniture_count(kind) > _furniture_limit(kind):
			window.text = "Capacity reached - remove items or expand"
			return
	var total := 0
	for kind in furniture_cart:
		total += 0 if admin_free_furniture else FURNITURE_PRICES[kind]
	if cash + gcash < total:
		window.text = "Insufficient funds"
		return
	var original_count := furniture_orders.size()
	for kind in furniture_cart:
		var slot := _free_furniture_slot(kind)
		if slot.is_empty():
			furniture_orders.resize(original_count)
			window.text = "Not enough slots - remove items or expand"
			return
		furniture_orders.append({"kind":kind,"pos":slot[0],"angle":slot[1],"paid":0 if admin_free_furniture else FURNITURE_PRICES[kind]})
	_spend_business_funds(total)
	furniture_expense += total
	furniture_cart.clear()
	window.text = "Order confirmed - claim from rider"
	_refresh_furniture_cart(window,column)
	_update_hud()
	_save_game()

func _fridge_position() -> Vector3:
	return Vector3(8.20 if selling_expanded else 4.20,0,2.8)

func _placement_zone(kind: int) -> int:
	if kind in [16,17,18]:
		return 4
	if kind in [0,15]:
		return 0
	if kind == 14:
		return 2
	if kind in [7,8,9]:
		return 3
	return 1

func _placement_conflicts(kind: int, other: int) -> bool:
	var outdoor := [7,8,9,14,16,17,18]
	if kind in outdoor or other in outdoor:
		return kind == other
	return _placement_zone(kind) == _placement_zone(other)

func _free_furniture_slot(kind: int) -> Array:
	var slots: Array = []
	var right := 8.2 if selling_expanded else 4.2
	if kind in [16,17,18]:
		if stockroom_stage_two:
			match kind:
				16:
					for x in [-7.5,-3.5]:
						slots.append([Vector3(x,-0.13,-15.5),0.0])
				17:
					for x in [-10.8,9.5]:
						slots.append([Vector3(x,-0.13,-19.5),0.0])
				18: slots.append([Vector3(6.5,-0.13,-17.5),0.0])
	elif kind == 15:
		if stockroom_stage_two:
			slots.append([Vector3(0,0,17.0),0.0])
	elif kind == 0:
		for x in [-5.0,0.0,2.5,5.0]:
			slots.append([Vector3(x,0,26.85 if stockroom_stage_two else 19.85 if expanded else 12.85),PI])
		if expanded:
			for z in [15.0,17.5]:
				for x in [-7.15,7.15]:
					slots.append([Vector3(x,0,z),PI/2 if x < 0 else -PI/2])
	elif kind == 14:
		for x in [-7.5,-3.5]:
			slots.append([Vector3(x,-0.13,-15.5),0.0])
	elif kind == 8:
		# Both plastic tables on the same side of the queue (x = 0).
		for x in [3.5,7.0]:
			slots.append([Vector3(x,-0.13,-12.5),0.0])
	elif kind == 7:
		# Face each pair of chairs toward its matching table.
		for x in [3.5,7.0]:
			for offset in [-1.05,1.05]:
				slots.append([Vector3(x,-0.13,-12.5+offset),0.0 if offset > 0 else PI])
	elif kind == 9:
		# Purchased benches against the front wall, outside the queue.
		for x in [-3.8,3.8]:
			slots.append([Vector3(x,-0.13,-7.15),0.0])
	elif kind == 3:
		slots.append([_fridge_position(),-PI/2])
	elif kind == 4:
		slots.append([Vector3(right,0,0.65),-PI/2])
	else:
		match kind:
			5: slots.append([Vector3(-4.2,0,-0.9),PI/2])
			6: slots.append([Vector3(-4.2,0,1.3),PI/2])
			10: slots.append([Vector3(-3.5,0,5.8),PI])
			11: slots.append([Vector3(-1.2,0,5.8),PI])
			12: slots.append([Vector3(-1.7,0,0.0),PI/2])
			13: slots.append([Vector3(-1.7,0,2.5),PI/2])
		if selling_expanded:
			match kind:
				1:
					slots.append([Vector3(5.0,0,0.0),-PI/2])
					slots.append([Vector3(5.0,0,3.5),-PI/2])
				6: slots.append([Vector3(8.2,0,-5.0),-PI/2])
				10: slots.append([Vector3(6.0,0,5.8),PI])
				11: slots.append([Vector3(8.2,0,5.5),-PI/2])
				12: slots.append([Vector3(5.0,0,-2.5),-PI/2])
				13: slots.append([Vector3(6.0,0,-5.8),0.0])
	for slot in slots:
		var occupied := false
		var candidate: Vector3 = slot[0]
		for rack in furniture:
			if not _placement_conflicts(kind, int(rack.get_meta("kind"))):
				continue
			if rack.position.distance_to(slot[0]) < (0.7 if kind in [7,8,9,14,16,17,18] else 1.65):
				occupied = true
		for order in furniture_orders:
			if not _placement_conflicts(kind, int(order["kind"])):
				continue
			if (order["pos"] as Vector3).distance_to(slot[0]) < (0.7 if kind in [7,8,9,14,16,17,18] else 1.65):
				occupied = true
		if not occupied:
			return slot
	return []

func _spawn_furniture_tricycle() -> void:
	tricycle = Node3D.new()
	add_child(tricycle)
	tricycle.position = FURNITURE_SPAWN
	_add_box(tricycle,"Motorcycle frame",Vector3(-0.65,0.65,0),Vector3(0.38,0.45,1.65),materials.blue,false)
	_add_box(tricycle,"Cargo sidecar",Vector3(0.45,0.65,0),Vector3(1.3,0.35,1.9),materials.blue,false)
	_add_box(tricycle,"Seat",Vector3(-0.65,0.95,-0.25),Vector3(0.4,0.12,0.65),materials.black,false)
	_add_box(tricycle,"Handlebar",Vector3(-0.65,1.15,0.65),Vector3(0.7,0.08,0.08),materials.black,false)
	for pos in [Vector3(-0.65,0.32,-0.8),Vector3(-0.65,0.32,0.85),Vector3(1.1,0.32,0)]:
		var wheel := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.32
		cylinder.bottom_radius = 0.32
		cylinder.height = 0.18
		wheel.mesh = cylinder
		wheel.material_override = materials.black
		wheel.rotation.z = PI/2
		wheel.position = pos
		tricycle.add_child(wheel)
	var rider := Node3D.new()
	rider.name = "Rider"
	tricycle.add_child(rider)
	rider.position = Vector3(-0.65,0.95,-0.15)
	_add_box(rider,"Torso",Vector3(0,0.35,0),Vector3(0.42,0.65,0.3),materials.green,false)
	_add_box(rider,"Helmet",Vector3(0,0.83,0),Vector3(0.32,0.32,0.32),materials.white,false)
	var parcel := Node3D.new()
	parcel.name = "FurnitureCargo"
	tricycle.add_child(parcel)
	parcel.position = Vector3(0.45,0.85,0)
	# Consolidated shipment: compact stacked parcels represent the full order.
	for i in range(3):
		_add_box(parcel,"Packed furniture",Vector3(0,0.20 + float(i)*0.38,0),Vector3(0.95,0.35,1.4),materials.wood,false)
	var shipment_label := Label3D.new()
	shipment_label.name = "ShipmentCount"
	shipment_label.font_size = 48
	shipment_label.pixel_size = 0.004
	shipment_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	shipment_label.position.y = 1.35
	shipment_label.text = "%d furniture items" % furniture_orders.size()
	parcel.add_child(shipment_label)
	furniture_phase = 1

func _update_furniture_delivery(delta: float) -> void:
	if furniture_phase == 0:
		if furniture_orders.is_empty() or truck_phase != 0:
			return
		_spawn_furniture_tricycle()
	if furniture_phase == 1 or furniture_phase == 2:
		var shipment_label := tricycle.get_node_or_null("FurnitureCargo/ShipmentCount") as Label3D
		if shipment_label:
			shipment_label.text = "%d furniture items" % furniture_orders.size()
	if furniture_phase == 1:
		tricycle.position = tricycle.position.move_toward(FURNITURE_STOP,delta*4.0)
		if tricycle.position.distance_to(FURNITURE_STOP)<0.05 or admin_instant_delivery:
			tricycle.position = FURNITURE_STOP
			furniture_phase = 2
			furniture_wait = 0.0
	elif furniture_phase == 2:
		furniture_wait += delta
		var rider := tricycle.get_node("Rider") as Node3D
		rider.position = rider.position.move_toward(Vector3(-2.8,0,0),delta*2.0)
		if furniture_wait >= 2.0 and furniture_wait - delta < 2.0:
			_show_message("Furniture arrived! Press E near the rider to claim all items.")
	elif furniture_phase == 3:
		var rider := tricycle.get_node("Rider") as Node3D
		rider.position = rider.position.move_toward(Vector3(-0.65,0.95,-0.15),delta*2.0)
		if rider.position.distance_to(Vector3(-0.65,0.95,-0.15))<0.05:
			furniture_phase = 4
	elif furniture_phase == 4:
		tricycle.position = tricycle.position.move_toward(FURNITURE_SPAWN,delta*5.0)
		if tricycle.position.distance_to(FURNITURE_SPAWN)<0.05:
			tricycle.queue_free()
			tricycle = null
			furniture_phase = 0

func _expand_selling_area() -> void:
	if selling_expanded:
		return
	selling_expanded = true
	var wall := get_node_or_null("Right Wall")
	if wall:
		remove_child(wall)
		wall.queue_free()
	_add_box(self,"Selling extension floor",Vector3(7,-0.15,0),Vector3(4,0.3,13),materials.floor)
	_add_box(self,"Selling extension roof",Vector3(7,3.75,0),Vector3(4,0.25,13),materials.roof,false)
	_refresh_store_roof()
	_add_box(self,"Selling extension outer wall",Vector3(8.85,1.8,0),Vector3(0.3,3.6,13),materials.wall)
	_add_box(self,"Selling extension front",Vector3(7,1.8,-6.5),Vector3(4,3.6,0.3),materials.wall)
	_add_box(self,"Selling extension rear",Vector3(7,1.8,6.5),Vector3(4,3.6,0.3),materials.wall)
	var light := OmniLight3D.new()
	light.position = Vector3(7,3.2,0)
	light.omni_range = 8.0
	light.light_energy = 1.2
	add_child(light)
	light.name = "SellingExtensionLight"
	for piece in right_starter_shelf:
		piece.position.x += 4.0
	for rack in furniture:
		if int(rack.get_meta("kind")) in [3,4] and absf(rack.position.x - 4.2) < 0.25:
			rack.position.x += 4.0
	for order in furniture_orders:
		var pos: Vector3 = order["pos"]
		if int(order["kind"]) in [3,4] and absf(pos.x - 4.2) < 0.25:
			pos.x += 4.0
			order["pos"] = pos

func _expand_store() -> void:
	expanded = true
	_add_box(self,"Outdoor seating awning",Vector3(0,3.0,-8.5),Vector3(14,0.18,4),materials.roof,false)
	_add_box(self,"Expansion floor",Vector3(0,-0.15,17),Vector3(16,0.3,7),materials.floor)
	var wall := get_node_or_null("Stockroom back")
	if wall:
		remove_child(wall)
		wall.queue_free()
	for rack in racks:
		if absf(rack.position.z - 12.85) < 0.2:
			rack.position.z = 19.85
	for order in furniture_orders:
		var pos: Vector3 = order["pos"]
		if int(order["kind"]) == 0 and absf(pos.z - 12.85) < 0.2:
			pos.z = 19.85
			order["pos"] = pos
	_add_box(self,"Expansion back",Vector3(0,1.8,20.5),Vector3(16,3.6,0.3),materials.wall)
	_add_box(self,"Expansion left",Vector3(-7.85,1.8,17),Vector3(0.3,3.6,7),materials.wall)
	_add_box(self,"Expansion right",Vector3(7.85,1.8,17),Vector3(0.3,3.6,7),materials.wall)
	_add_box(self,"Expansion roof",Vector3(0,3.75,17),Vector3(16,0.25,7),materials.roof,false)
	_refresh_store_roof()
	for item in [{"name":"Biscuits","price":12,"cost":8,"stock":0},{"name":"Milk","price":28,"cost":20,"stock":0}]:
		var index := _ensure_product(item)
		# These products already have category displays in the starter store.
		pass

func _expand_stockroom_two() -> void:
	if stockroom_stage_two or not expanded:
		return
	stockroom_stage_two = true
	for rack in racks:
		if absf(rack.position.z - 19.85) < 0.2:
			rack.position.z = 26.85
			rack.rotation.y = PI
	for order in furniture_orders:
		var pos: Vector3 = order["pos"]
		if int(order["kind"]) == 0 and absf(pos.z - 19.85) < 0.2:
			pos.z = 26.85
			order["pos"] = pos
			order["angle"] = PI
	var wall := get_node_or_null("Expansion back")
	if wall:
		remove_child(wall)
		wall.queue_free()
	_add_box(self,"Stage two floor",Vector3(0,-0.15,24),Vector3(16,0.3,7),materials.floor)
	_add_box(self,"Stage two back",Vector3(0,1.8,27.5),Vector3(16,3.6,0.3),materials.wall)
	for x in [-7.85,7.85]:
		_add_box(self,"Stage two side",Vector3(x,1.8,24),Vector3(0.3,3.6,7),materials.wall)
	_add_box(self,"Stage two roof",Vector3(0,3.75,24),Vector3(16,0.25,7),materials.roof,false)
	_refresh_store_roof()

func _bill_text() -> String:
	return "Bill: ₱%.2f | Due day %d | %s" % [billed, bill_deadline, "POWER OFF" if power_cut else "Power available"]

func _show_bill() -> void:
	_show_menu(false, true)

func _show_menu(start: bool, billing: bool = false) -> void:
	menu_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 30
	add_child(menu_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.03,0.04,0.05,0.9)
	menu_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.theme = _mart_theme()
	center.add_child(panel)
	var col := VBoxContainer.new()
	panel.add_child(col)
	if not billing:
		_add_brand_logo(col, 96.0)
	var title := Label.new()
	title.text = "ELECTRICITY BILL\n" + _bill_text() + "\nPay using your phone (Tab)." if billing else "7-EVELYN: SARI-SARI STORE SIMULATOR"
	title.add_theme_font_size_override("font_size", 24)
	col.add_child(title)
	if not billing:
		_menu_button(col, "Display Settings [F11]", _show_display_settings)
		_menu_button(col, "Audio Settings", _audio_settings)
		_menu_button(col, "Controls", _show_controls)
	if start:
		_menu_button(col, "New Game", func(): _close_menu())
		if FileAccess.file_exists(SAVE_PATH):
			_menu_button(col, "Continue", func(): _load_game(); _close_menu())
	else:
		_menu_button(col, "Dismiss" if billing else "Resume", _close_menu)
		if not billing:
			_menu_button(col, "Save Game", func(): _save_game(); _close_menu())
			_menu_button(col, "Save and Exit", func(): _save_game(); get_tree().quit())

func _show_controls() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Controls"
	dialog.ok_button_text = "Back"
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 340
	dialog.add_child(col)
	for entry in ["WASD — Move", "Shift — Sprint", "Mouse — Look", "Scroll — Zoom / First Person", "E — Pick up / Deliver", "G — Return all items", "Tab — Phone", "F — Open/Close at counter", "X — Sell nearby furniture", "Esc — Pause menu", "F11 — Fullscreen"]:
		var label := Label.new()
		label.text = entry
		col.add_child(label)
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(420, 400))

func _menu_button(col: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0 if phone_open else 340,48)
	col.add_child(button)
	button.pressed.connect(action)

func _close_menu() -> void:
	menu_open = false
	menu_layer.queue_free()
	if not phone_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _save_game() -> void:
	var data := {}
	for key in ["last_supplier_order","product_sales","product_requests","business_level","lifetime_sales","stocker_count","stocker_paid_day","daily_wages","daily_customers","daily_units","daily_items","report_pending","reputation","regular_loyalty","daily_walkouts","cash","gcash","daily_gcash","debts","wallet_history","daily_credit","daily_repaid","daily_fraud","total_sales","total_profit","day","minute_of_day","weather","weather_clock","daily_sales","daily_cost","daily_purchases","daily_power","power_due","report_history","store_open","reserve","furniture_expense","billed","bill_deadline","power_cut","carried","cargo","pending","restock_load","products","expanded","stockroom_stage_two"]:
		data[key] = get(key)
	# Unpaid orders are returned to selling stock on reload.
	data["lebron_spawned"] = lebron_spawned
	data["uncle_rene_spawned"] = uncle_rene_spawned
	data["buseng_spawned"] = buseng_spawned
	# Queued encounters not yet heard must remain eligible after reload.
	for npc in customers:
		if not npc.has_meta("voice_played"):
			match str(npc.get_meta("customer_voice", "")):
				"lebron": data["lebron_spawned"] = false
				"uncle_ni_rene": data["uncle_rene_spawned"] = false
				"hoy-walang-kanen-buseng": data["buseng_spawned"] = false
	data["products"] = products.duplicate(true)
	for item in current_order:
		var index := int(item["index"])
		data["products"][index]["stock"] += int(item["delivered"])
	var saved_racks := []
	for rack in furniture:
		saved_racks.append([rack.position, int(rack.get_meta("kind")), rack.rotation.y, rack.get_meta("starter", false), rack.get_meta("paid", FURNITURE_PRICES[int(rack.get_meta("kind"))])])
	data["racks"] = saved_racks
	data["furniture_orders"] = furniture_orders
	data["selling_expanded"] = selling_expanded
	data["furniture_cart"] = furniture_cart
	var saved_boxes := []
	for box in boxes:
		saved_boxes.append([box.position, box.get_meta("contents")])
	data["boxes"] = saved_boxes
	data["position"] = stand_position if seated else player.position
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(data)
		_show_message("Game saved.")

func _load_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var raw: Variant = file.get_var()
	if not raw is Dictionary:
		return
	var data: Dictionary = raw
	lebron_spawned = bool(data.get("lebron_spawned", true))
	uncle_rene_spawned = bool(data.get("uncle_rene_spawned", false))
	buseng_spawned = bool(data.get("buseng_spawned", false))
	_merge_legacy_coke(data)
	# Preserve saved product indices (inventory dictionaries refer to them).
	# Append starter products missing from older saves, then remap built-in displays.
	var starter_products := products.duplicate(true)
	products.assign(data["products"])
	var starter_indices: Dictionary = {}
	for i in range(starter_products.size()):
		var item: Dictionary = starter_products[i]
		starter_indices[i] = _ensure_product(item)
	for display in displays:
		var old_index := int(display.get_meta("product_index"))
		if starter_indices.has(old_index):
			display.set_meta("product_index", starter_indices[old_index])
			for child in display.get_children():
				if child is Label3D:
					child.text = str(products[int(starter_indices[old_index])]["name"])
	if data.get("selling_expanded", false):
		_expand_selling_area()
	furniture_cart.assign(data.get("furniture_cart", []))
	if data.get("expanded", false):
		_expand_store()
	if data.get("stockroom_stage_two", false):
		_expand_stockroom_two()
	for key in ["last_supplier_order","product_sales","product_requests","business_level","lifetime_sales","stocker_count","stocker_paid_day","daily_wages","daily_customers","daily_units","daily_items","report_pending","reputation","regular_loyalty","daily_walkouts","cash","gcash","daily_gcash","debts","wallet_history","daily_credit","daily_repaid","daily_fraud","total_sales","total_profit","day","minute_of_day","weather","weather_clock","daily_sales","daily_cost","daily_purchases","daily_power","power_due","report_history","store_open","reserve","furniture_expense","billed","bill_deadline","power_cut","carried","cargo","pending","restock_load"]:
		if data.has(key):
			set(key, data[key])
	for i in range(2, data["racks"].size()):
		var entry: Array = data["racks"][i]
		if entry.size() > 3 and entry[3]:
			if int(entry[1]) == 3:
				for starter in furniture:
					if starter.get_meta("starter",false) and int(starter.get_meta("kind")) == 3:
						starter.position = _fridge_position()
						starter.rotation.y = -PI/2
			continue
		var old_pos: Vector3 = entry[0]
		var kind := int(entry[1])
		if _furniture_count(kind,false) >= _furniture_limit(kind):
			cash += int(entry[4]) if entry.size() > 4 else FURNITURE_PRICES[kind]
			continue
		var needs_move := kind in [0,1,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18]
		var slot: Array = _free_furniture_slot(kind) if needs_move or not data.has("furniture_orders") else []
		if slot.is_empty():
			if needs_move:
				cash += int(entry[4]) if entry.size() > 4 else FURNITURE_PRICES[kind]
				continue
			_make_rack(entry[0], kind, entry[2])
		else:
			_make_rack(slot[0], kind, slot[1])
		if entry.size() > 4:
			furniture.back().set_meta("paid", entry[4])
	for saved_order in data.get("furniture_orders", []):
		var order: Dictionary = saved_order
		var kind := int(order["kind"])
		if _furniture_count(kind,false) >= _furniture_limit(kind):
			cash += int(order.get("paid",0))
			continue
		order["kind"] = kind
		var old_pos: Vector3 = order["pos"]
		if kind in [0,1,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18]:
			var slot := _free_furniture_slot(kind)
			if slot.is_empty():
				cash += int(order.get("paid",0))
				continue
			else:
				order["pos"] = slot[0]
				order["angle"] = slot[1]
		furniture_orders.append(order)
	var old_cart := furniture_cart.duplicate()
	furniture_cart.clear()
	for kind in old_cart:
		if kind >= 0 and kind < 19 and kind not in [2,3] and _furniture_count(kind) < _furniture_limit(kind) and _cart_has_space(kind):
			furniture_cart.append(kind)
	for entry in data["boxes"]:
		var box := Node3D.new()
		add_child(box)
		box.position = entry[0]
		if box.position.x > 7.8 or box.position.z < 0.0:
			box.position = DROP_POS + Vector3(float(boxes.size() % 3) * 0.65 - 0.65, 0.25, floorf(float(boxes.size()) / 3.0) * 0.65)
		box.set_meta("contents", entry[1])
		_add_box(box,"Delivery Box",Vector3.ZERO,Vector3(0.6,0.5,0.6),materials.wood,false)
		boxes.append(box)
	if not pending.is_empty():
		_spawn_truck()
	player.position = data["position"]
	_keep_player_inside()
	_refresh_hand()
	_refresh_business()
	_update_hud()


func _ensure_product(item: Dictionary) -> int:
	for i in range(products.size()):
		if products[i]["name"] == item["name"]:
			products[i]["price"] = item["price"]
			return i
	products.append(item)
	return products.size() - 1

func _equipment_product(parent: Node3D, pos: Vector3, index: int) -> void:
	_stack_display(parent,pos+Vector3(0,-0.04,0),index,0.0,2,2,Vector3(0.20,0.30,0.16))

func _build_appliance(rack: Node3D, kind: int) -> void:
	if kind in [3,4]:
		_build_cola_fridge(rack,kind)
		return
	if kind == 5:
		if _import_furniture_visual(rack, "res://assets/equipment/freezer.glb", Vector3.ZERO, 0.85, Vector3.ZERO):
			_add_box(rack,"Freezer collision",Vector3(0,0.55,0),Vector3(1.46,1.1,1.09),materials.white)
			_hide_furniture_meshes(rack.get_child(rack.get_child_count()-1))
		else:
			_add_box(rack,"Freezer cabinet",Vector3(0,0.45,0),Vector3(1.46,0.9,1.09),materials.cooler)
		var frozen_items: Array[Dictionary] = [{"name":"Ice Candy","price":10,"cost":5,"stock":0},{"name":"Ice Cream","price":25,"cost":16,"stock":0}]
		for i in range(frozen_items.size()):
			var index := _ensure_product(frozen_items[i])
			_equipment_product(rack,Vector3(-0.34+float(i)*0.68,0.87,0.12),index)
		return
	var height := 1.1 if kind == 5 else 2.0
	_add_box(rack,"Back",Vector3(0,height/2,-0.38),Vector3(1.8,height,0.12),materials.white)
	for x in [-0.84,0.84]:
		_add_box(rack,"Side",Vector3(x,height/2,0),Vector3(0.12,height,0.8),materials.cooler)
	_add_box(rack,"Base",Vector3(0,0.12,0),Vector3(1.8,0.24,0.8),materials.cooler)
	_add_box(rack,"Top",Vector3(0,height,0),Vector3(1.8,0.12,0.8),materials.cooler)
	var door := Node3D.new()
	rack.add_child(door)
	door.position = Vector3(-0.85,0,0.43)
	_add_box(door,"Glass",Vector3(0.85,height/2,0),Vector3(1.7,height,0.06),materials.glass,false)
	_add_box(door,"Handle",Vector3(1.55,height/2,0.09),Vector3(0.07,0.3,0.09),materials.darkwood,false)
	for x in [0.04,1.66]:
		_add_box(door,"Door edge",Vector3(x,height/2,0.02),Vector3(0.08,height,0.08),materials.cooler,false)
	for y in [0.04,height-0.04]:
		_add_box(door,"Door edge",Vector3(0.85,y,0.02),Vector3(1.7,0.08,0.08),materials.cooler,false)
	appliance_doors.append(door)
	var items: Array[Dictionary] = []
	if kind == 3 or kind == 4:
		items = [{"name":"Bottled Water","price":12,"cost":7,"stock":24},{"name":"Cold Juice","price":20,"cost":13,"stock":0}, {"name":"Coca-Cola","price":15,"cost":10,"stock":12}, {"name":"Royal","price":15,"cost":10,"stock":12}, {"name":"Sprite","price":15,"cost":10,"stock":12}, {"name":"Mug Root Beer","price":20,"cost":14,"stock":8}, {"name":"Mountain Dew 1.5L","price":75,"cost":55,"stock":6}]
		if kind in [3,4]:
			items.append({"name":"Yogurt Drink","price":25,"cost":17,"stock":0})
	elif kind == 5:
		items = [{"name":"Ice Candy","price":10,"cost":5,"stock":0},{"name":"Ice Cream","price":25,"cost":16,"stock":0}]
	else:
		items = [{"name":"Bread Roll","price":10,"cost":6,"stock":0},{"name":"Crackers","price":12,"cost":8,"stock":0}]
	for level in range(ceili(float(items.size())/3.0)):
		_add_box(rack,"Display tray",Vector3(0,0.28+float(level)*0.52,0),Vector3(1.55,0.05,0.66),materials.white,false)
	for i in range(items.size()):
		var index := _ensure_product(items[i])
		var y := 0.48 + floorf(float(i) / 3.0) * 0.52
		_equipment_product(rack,Vector3(-0.52+float(i%3)*0.52,y,0.12),index)

func _update_appliances(delta: float) -> void:
	for door in appliance_doors:
		if not is_instance_valid(door):
			continue
		var target := float(door.get_meta("open_angle",-1.5)) if player.global_position.distance_to(door.global_position) < 2.0 else 0.0
		door.rotation.y = move_toward(door.rotation.y,target,delta*3.0)

func _appliance_power() -> float:
	var amount := 0.0
	for rack in furniture:
		match int(rack.get_meta("kind")):
			3: amount += 50.0
			4: amount += 80.0
			5: amount += 75.0
	return amount

func _product_available(index: int) -> bool:
	var found := false
	for display in displays:
		if is_instance_valid(display) and int(display.get_meta("product_index")) == index:
			found = true
			break
	if not found:
		return false
	return not power_cut or str(products[index]["name"]) not in ["Cold Juice","Yogurt Drink","Ice Candy","Ice Cream","Coca-Cola","Royal","Sprite","Mug Root Beer","Mountain Dew 1.5L"]


# ===== TEMPORARY DEVELOPER PANEL =====
var admin_open := false
var admin_layer: CanvasLayer
var admin_balance: Label
var admin_unlimited_stock := false
var admin_free_furniture := false
var admin_instant_delivery := false

func _admin_show() -> void:
	admin_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	admin_layer = CanvasLayer.new()
	admin_layer.layer = 50
	add_child(admin_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.05, 0.92)
	admin_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.theme = _mart_theme()
	center.add_child(panel)
	var col := VBoxContainer.new()
	panel.add_child(col)
	var heading := Label.new()
	heading.text = "DEVELOPER PANEL [F10]"
	col.add_child(heading)
	admin_balance = Label.new()
	col.add_child(admin_balance)
	_admin_refresh()
	var money := HBoxContainer.new()
	col.add_child(money)
	for amount in [1000, 10000, 100000]:
		var b := Button.new()
		b.text = "+ ₱%d" % amount
		money.add_child(b)
		b.pressed.connect(_admin_add_cash.bind(int(amount)))
	var stock := CheckButton.new()
	stock.text = "Unlimited stock"
	stock.button_pressed = admin_unlimited_stock
	col.add_child(stock)
	stock.toggled.connect(func(value: bool): admin_unlimited_stock = value)
	var free := CheckButton.new()
	free.text = "Free furniture and expansions"
	free.button_pressed = admin_free_furniture
	col.add_child(free)
	free.toggled.connect(func(value: bool): admin_free_furniture = value)
	var instant := CheckButton.new()
	instant.text = "Instant supplier deliveries"
	instant.button_pressed = admin_instant_delivery
	col.add_child(instant)
	instant.toggled.connect(func(value: bool): admin_instant_delivery = value)
	_menu_button(col, "Clear electricity bills", _admin_clear_power)
	_menu_button(col, "Skip to next day", _admin_skip_day)
	var speed := OptionButton.new()
	for duration in [5, 12, 20]:
		speed.add_item("Day length: %d min" % duration, duration)
	speed.select(0 if day_duration_minutes == 5.0 else (2 if day_duration_minutes == 20.0 else 1))
	col.add_child(speed)
	speed.item_selected.connect(func(index: int): day_duration_minutes = float(speed.get_item_id(index)))
	var weather_row := HBoxContainer.new()
	col.add_child(weather_row)
	for i in range(weather_names.size()):
		var b := Button.new()
		b.text = weather_names[i]
		weather_row.add_child(b)
		b.pressed.connect(_admin_weather.bind(i))
	_menu_button(col, "Spawn customer", _admin_spawn)
	_menu_button(col, "Test progression: +50 sales / +20 reputation", _admin_progress)
	_menu_button(col, "Close [F10]", _admin_close)

func _admin_refresh() -> void:
	admin_balance.text = "Cash: ₱%.2f | Day %d | %s" % [cash, day, weather_names[weather]]
	_update_hud()

func _admin_add_cash(amount: int) -> void:
	cash += amount
	_admin_refresh()

func _admin_clear_power() -> void:
	power_due = 0.0
	billed = 0.0
	bill_deadline = 0
	power_cut = false
	bill_notice = false
	_refresh_business()
	_admin_refresh()

func _admin_skip_day() -> void:
	_update_business((1440.0 - minute_of_day) * day_duration_minutes / 24.0)
	minute_of_day = 480.0
	_update_business(0.0)
	if is_instance_valid(admin_balance):
		_admin_refresh()

func _admin_weather(index: int) -> void:
	weather = index
	weather_clock = 0.0
	_refresh_business()
	_admin_refresh()

func _admin_spawn() -> void:
	admin_open = false
	_spawn_customer()
	admin_open = true

func _admin_close() -> void:
	admin_open = false
	admin_layer.queue_free()
	if not phone_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
# ===== END DEVELOPER PANEL =====


func _nearest_furniture() -> Node3D:
	var result: Node3D
	var distance := 2.8
	for rack in furniture:
		var d := player.global_position.distance_to(rack.global_position)
		if d < distance:
			distance = d
			result = rack
	return result

func _request_rack_sale() -> void:
	if is_instance_valid(placement) or is_instance_valid(sale_dialog):
		return
	var rack := _nearest_furniture()
	if not is_instance_valid(rack):
		return
	if rack.get_meta("starter", false):
		_show_message("Starting equipment cannot be sold.")
		return
	if rack in racks and _reserve_count() > (_storage_capacity() - _rack_capacity(rack)):
		_show_message("Empty storage before selling.")
		return
	for display in displays:
		if rack.is_ancestor_of(display) and int(products[int(display.get_meta("product_index"))]["stock"]) > 0:
			_show_message("Empty displayed products before selling.")
			return
	var refund := int(float(rack.get_meta("paid", FURNITURE_PRICES[int(rack.get_meta("kind"))])) * 0.7)
	sale_dialog = ConfirmationDialog.new()
	add_child(sale_dialog)
	sale_dialog.dialog_text = "Sell equipment for ₱%d?" % refund
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	sale_dialog.confirmed.connect(_sell_rack.bind(rack, refund))
	sale_dialog.canceled.connect(_close_sale_dialog)
	sale_dialog.popup_centered()

func _close_sale_dialog() -> void:
	if is_instance_valid(sale_dialog):
		sale_dialog.queue_free()
		sale_dialog = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _sell_rack(rack: Node3D, refund: int) -> void:
	for display in displays.duplicate():
		if rack.is_ancestor_of(display):
			displays.erase(display)
			if aimed == display:
				aimed = null
	for door in appliance_doors.duplicate():
		if rack.is_ancestor_of(door):
			appliance_doors.erase(door)
	racks.erase(rack)
	furniture.erase(rack)
	rack.queue_free()
	cash += refund
	_update_hud()
	_close_sale_dialog()


func _import_furniture_visual(parent: Node3D, path: String, center_bottom: Vector3, factor: float, offset: Vector3, yaw: float = 0.0) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var scene := load(path) as PackedScene
	if scene == null:
		return false
	var model := scene.instantiate() as Node3D
	if model == null:
		return false
	var holder := Node3D.new()
	parent.add_child(holder)
	holder.position = offset
	holder.rotation.y = yaw
	holder.scale = Vector3.ONE * factor
	holder.add_child(model)
	model.position -= center_bottom
	return true

func _hide_furniture_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		node.hide()
	for child in node.get_children():
		if child is MeshInstance3D:
			child.hide()
		else:
			_hide_furniture_meshes(child)

func _build_seating(rack: Node3D, kind: int) -> void:
	var plastic: Material = materials.white
	if kind == 9:
		_add_box(rack,"Wooden plank seat",Vector3(0,0.46,0),Vector3(1.8,0.10,0.42),materials.wood)
		for x in [-0.65,0.65]:
			_add_box(rack,"Bench support",Vector3(x,0.22,0),Vector3(0.15,0.44,0.38),materials.darkwood)
	else:
		var width := 0.48 if kind == 7 else 1.0
		var height := 0.46 if kind == 7 else 0.75
		_add_box(rack,"Plastic seat or top",Vector3(0,height,0),Vector3(width,0.07,width),plastic)
		for x in [-1,1]:
			for z in [-1,1]:
				_add_box(rack,"Plastic leg",Vector3(x*width*0.4,height/2,z*width*0.4),Vector3(0.065,height,0.065),plastic)
		if kind == 7:
			_add_box(rack,"Chair back",Vector3(0,0.73,0.21),Vector3(0.45,0.52,0.07),plastic)

	if kind == 7:
		var old_parts := rack.get_children()
		if _import_furniture_visual(rack, "res://assets/furniture/monoblock.glb", Vector3(0, -0.00001954, -0.0221547), 1.2, Vector3.ZERO, PI):
			for part in old_parts:
				_hide_furniture_meshes(part)

	elif kind == 8 or kind == 9:
		var old_parts := rack.get_children()
		var imported := false
		if kind == 8:
			imported = _import_furniture_visual(rack, "res://assets/furniture/table_alt.glb", Vector3(-1.16415322e-07,-7.5740093e-09,5.4648866e-08), 1.0, Vector3.ZERO, 0.0)
		else:
			imported = _import_furniture_visual(rack, "res://assets/furniture/bench.glb", Vector3(-0.00000298,-0.15221858,0.00002289), 1.8, Vector3.ZERO, 0.0)
		if imported:
			for part in old_parts:
				_hide_furniture_meshes(part)

func _keep_player_inside() -> void:
	# No horizontal movement restrictions; recover only if falling off the map.
	if player.position.y < -5.0:
		player.position = Vector3(0, 0.15, -11.5)
		player.velocity = Vector3.ZERO


func _refresh_reserve_visuals() -> void:
	var remaining := _reserve_count()
	for rack in racks:
		if not is_instance_valid(rack):
			continue
		var group := rack.get_node_or_null("ReserveVisuals") as Node3D
		if group == null:
			group = Node3D.new()
			group.name = "ReserveVisuals"
			rack.add_child(group)
			if int(rack.get_meta("kind")) == 15:
				for i in range(48):
					_add_box(group,"Stock carton",Vector3(-0.45 if i % 2 == 0 else 0.45,0.42+floorf(float(i)/12.0)*0.58,-2.25+float(floori(float(i)/2.0) % 6)*0.9),Vector3(0.55,0.32,0.65),materials.wood,false)
			else:
				for i in range(12):
					_add_box(group, "Stock carton", Vector3(-0.63 + float(i % 4) * 0.42, 0.67 + floorf(float(i) / 4.0) * 0.6, 0), Vector3(0.35, 0.29, 0.55), materials.wood, false)
		var count := mini(_rack_capacity(rack), remaining)
		var visible_count := ceili(float(count) * float(group.get_child_count()) / float(_rack_capacity(rack)))
		for i in range(group.get_child_count()):
			var carton := group.get_child(i) as Node3D
			carton.visible = i < visible_count
		remaining -= count


func _build_home() -> void:
	var home_start := get_child_count()
	var tile := _mat(Color("#d8d2bc"))
	var plaster := _mat(Color("#d9c5a4"))
	_add_box(self,"Home floor",Vector3(-8.4,-0.15,1),Vector3(7,0.3,10),tile)
	_add_box(self,"Home outer wall",Vector3(-11.85,1.8,1),Vector3(0.25,3.6,10),plaster)
	_add_box(self,"Home front wall",Vector3(-8.4,1.8,-4),Vector3(7,3.6,0.25),plaster)
	_add_box(self,"Home rear wall",Vector3(-8.4,1.8,6),Vector3(7,3.6,0.25),plaster)
	_add_box(self,"Home roof",Vector3(-8.4,3.65,1),Vector3(7.3,0.22,10.3),materials.roof,false)
	for i in range(14):
		_add_box(self,"Tile seam",Vector3(-11.65+i*0.5,0.006,1),Vector3(0.018,0.012,9.8),materials.darkwood,false)
	for i in range(20):
		_add_box(self,"Tile seam",Vector3(-8.4,0.006,-3.75+i*0.5),Vector3(6.8,0.012,0.018),materials.darkwood,false)
	_add_box(self,"Kitchen cabinets",Vector3(-8.5,0.45,5.35),Vector3(5.6,0.9,0.8),materials.wood)
	_add_box(self,"Kitchen worktop",Vector3(-8.5,0.94,5.35),Vector3(5.7,0.1,0.9),materials.darkwood,false)
	_add_box(self,"Sink",Vector3(-9.7,1.01,5.35),Vector3(0.8,0.08,0.55),materials.white,false)
	_add_box(self,"Tap",Vector3(-9.7,1.18,5.65),Vector3(0.08,0.32,0.08),materials.white,false)
	_add_box(self,"Stove",Vector3(-7.4,1.04,5.35),Vector3(0.85,0.15,0.65),materials.black,false)
	_add_box(self,"Upper cabinets",Vector3(-8.5,2.35,5.65),Vector3(4.5,0.85,0.45),materials.wood)
	_add_box(self,"Home refrigerator",Vector3(-11.1,0.95,3.9),Vector3(0.95,1.9,0.85),materials.white)
	var dining_start := get_child_count()
	_add_box(self,"Dining tabletop",Vector3(-8.5,0.78,-1.5),Vector3(1.65,0.12,1.1),materials.darkwood)
	for x in [-0.65,0.65]:
		for z in [-0.4,0.4]:
			_add_box(self,"Table leg",Vector3(-8.5+x,0.36,-1.5+z),Vector3(0.1,0.72,0.1),materials.wood)
	for spec in [Vector3(-8.5,0,-2.55),Vector3(-8.5,0,-0.45),Vector3(-9.75,0,-1.5),Vector3(-7.25,0,-1.5)]:
		var chair := Node3D.new()
		add_child(chair)
		chair.position = spec
		chair.rotation.y = atan2(spec.x+8.5,spec.z+1.5)
		_add_box(chair,"Wooden seat",Vector3(0,0.46,0),Vector3(0.48,0.08,0.48),materials.wood)
		_add_box(chair,"Chair back",Vector3(0,0.76,0.21),Vector3(0.48,0.55,0.08),materials.wood)
		for x in [-0.18,0.18]:
			for z in [-0.18,0.18]:
				_add_box(chair,"Chair leg",Vector3(x,0.22,z),Vector3(0.07,0.44,0.07),materials.darkwood)
		seats.append(chair)
	var dining_end := get_child_count()
	if _import_furniture_visual(self, "res://assets/furniture/dining_set.glb", Vector3(328.0, 0, -225.98717), 0.043, Vector3(-8.5,0,-1.5)):
		for i in range(dining_start, dining_end):
			_hide_furniture_meshes(get_child(i))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-8.5,3.2,1)
	lamp.light_color = Color("#ffe2b5")
	lamp.omni_range = 10.0
	add_child(lamp)

	# Move the whole room uniformly, then place dining furniture as a group.
	for i in range(home_start, get_child_count()):
		var part := get_child(i) as Node3D
		if part:
			part.position.z += 0.5
	_add_box(self,"Dining sliding door",Vector3(-5.08,1.18,4.0),Vector3(0.12,2.36,2.04),materials.wood)
	_add_box(self,"Dining door track",Vector3(-5.08,2.43,2.95),Vector3(0.18,0.10,4.2),materials.darkwood,false)

func _update_dining_door(delta: float) -> void:
	var door := get_node_or_null("Dining sliding door") as Node3D
	if not is_instance_valid(door):
		return
	var distance := Vector2(player.position.x + 4.85, player.position.z - 4.0).length()
	var target := 1.9 if distance < 1.8 else 4.0
	door.position.z = move_toward(door.position.z, target, delta * 4.5)

func _nearest_seat() -> Node3D:
	var nearest: Node3D = null
	var distance := 1.15
	var candidates: Array[Node3D] = seats.duplicate()
	for rack in furniture:
		if is_instance_valid(rack) and int(rack.get_meta("kind")) in [7,9]:
			if rack.position.x < 0 and not seated_customers.is_empty():
				continue
			candidates.append(rack)
	for seat in candidates:
		if is_instance_valid(seat):
			var d := player.position.distance_to(seat.position)
			if d < distance:
				distance = d
				nearest = seat
	return nearest

func _sit_down(seat: Node3D) -> void:
	stand_position = player.position
	seated = true
	player.position = seat.position + Vector3(0,0.45,0)
	player.velocity = Vector3.ZERO
	player_visual.scale.y = 0.65
	player_visual.position.y = 0.52
	player_head.position.y = 1.12
	camera_pivot.position.y = 1.0
	_show_message("Seated. E or Space to stand.")

func _stand_up() -> void:
	seated = false
	player.position = stand_position
	player_visual.scale.y = 1.0
	player_visual.position.y = 0.85
	player_head.position.y = 1.72
	camera_pivot.position.y = 1.55

func _update_seated_customers(delta: float) -> void:
	for i in range(seated_customers.size()-1,-1,-1):
		var entry: Dictionary = seated_customers[i]
		var npc: Node3D = entry["node"]
		var spot: Vector3 = entry["spot"]
		if not is_instance_valid(npc):
			seated_customers.remove_at(i)
			continue
		if not bool(entry.get("seated", false)) and npc.position.distance_to(spot) > 0.08:
			var movement := spot - npc.position
			npc.rotation.y = atan2(movement.x, movement.z)
			_character_animation(npc, "walk")
			npc.position = npc.position.move_toward(spot,delta*2.0)
		else:
			entry["seated"] = true
			npc.position = spot
			npc.rotation.y = float(entry["angle"])
			_character_animation(npc, "sit")
			entry["time"] = float(entry["time"]) - delta
			if float(entry["time"]) <= 0.0:
				npc.queue_free()
				seated_customers.remove_at(i)

func _assign_customer_seat(npc: Node3D) -> bool:
	var options: Array[Dictionary] = []
	for rack in furniture:
		if not is_instance_valid(rack):
			continue
		var kind := int(rack.get_meta("kind", -1))
		var local_spots: Array[Vector3] = []
		match kind:
			7: local_spots = [Vector3.ZERO]
			9: local_spots = [Vector3(-0.5,0,0), Vector3(0.5,0,0)]
			16: local_spots = [Vector3(-0.95,0,0),Vector3(0.95,0,0),Vector3(0,0,-0.95),Vector3(0,0,0.95)]
			18: local_spots = [Vector3(-1.7,0,-0.8),Vector3(-1.7,0,0.8),Vector3(1.7,0,-0.8),Vector3(1.7,0,0.8)]
		for local in local_spots:
			var spot: Vector3 = rack.to_global(local)
			var occupied := false
			for entry in seated_customers:
				if spot.distance_to(entry["spot"]) < 0.45:
					occupied = true
			if not occupied:
				var angle: float = rack.rotation.y
				if kind in [16,18]:
					var facing: Vector3 = rack.global_position - spot
					angle = atan2(facing.x, facing.z)
				options.append({"node":npc,"spot":spot,"angle":angle,"time":rng.randf_range(20.0,60.0)})
	if options.is_empty():
		return false
	seated_customers.append(options[rng.randi_range(0,options.size()-1)])
	return true

func _request_cash() -> void:
	current_credit = false
	current_gcash = false
	current_fake = false
	current_delay = false
	current_payment = current_total
	checkout_open = false
	checkout_layer.queue_free()
	_open_checkout()

func _verify_wallet() -> void:
	if current_delay:
		current_delay = false
		checkout_feedback.text = "No incoming payment yet. Check again."
		return
	current_verified = not current_fake
	_audio_play("gcash" if current_verified else "error")
	checkout_feedback.text = "Incoming payment confirmed: ₱%d" % current_total if current_verified else "No matching incoming payment. Request cash."

func _show_debts() -> void:
	_phone_debts()


func _close_notebook(dialog: AcceptDialog) -> void:
	notebook_open = false
	dialog.queue_free()
	if not phone_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _show_wallet_history() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Simulated wallet history"
	var lines := "Balance: ₱%.2f\n" % gcash
	for i in range(maxi(0,wallet_history.size()-12),wallet_history.size()):
		lines += str(wallet_history[i]) + "\n"
	dialog.dialog_text = lines
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

func _collect_due_debts() -> void:
	for customer in debts.keys():
		var debt: Dictionary = debts[customer]
		if day < int(debt["due"]):
			continue
		if rng.randf() < 0.2:
			debt["due"] = day + 1
			continue
		var amount := int(debt["amount"])
		var paid := amount if rng.randf() < 0.6 else maxi(1,int(amount/2.0))
		cash += paid
		daily_repaid += paid
		debt["amount"] = amount - paid
		debt["due"] = day + 1
		if int(debt["amount"]) == 0:
			debts.erase(customer)

func _reputation_interval() -> float:
	return lerpf(1.6, 0.65, float(reputation) / 100.0)

func _reputation_title() -> String:
	if reputation >= 85:
		return "Community Favorite"
	if reputation >= 65:
		return "Trusted Store"
	if reputation >= 40:
		return "Neighborhood Store"
	if reputation >= 20:
		return "Needs Improvement"
	return "Poor Reputation"

func _change_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, 0, 100)
	if is_instance_valid(customer_timer):
		customer_timer.wait_time = float([4.0, 6.0, 10.0, 16.0][weather]) * _reputation_interval() * float(EVENT_FACTORS[_event_for_day(day)])
	_update_hud()

func _build_dedicated(rack: Node3D, kind: int) -> void:
	var items: Array[Dictionary] = []
	match kind:
		10:
			items = [{"name":"Regular Rice 1kg","price":48,"cost":40,"stock":0},{"name":"Premium Rice 1kg","price":60,"cost":50,"stock":0},{"name":"Glutinous Rice 1kg","price":75,"cost":62,"stock":0}]
		11:
			items = [{"name":"Sardines","price":29,"cost":22,"stock":0},{"name":"Corned Beef","price":45,"cost":34,"stock":0},{"name":"Tuna","price":42,"cost":32,"stock":0},{"name":"Meatloaf","price":35,"cost":26,"stock":0}]
		12:
			items = [{"name":"Detergent","price":12,"cost":8,"stock":0},{"name":"Bath Soap","price":35,"cost":25,"stock":0},{"name":"Shampoo","price":8,"cost":5,"stock":0},{"name":"Dishwashing Liquid","price":15,"cost":10,"stock":0},{"name":"Toothpaste","price":40,"cost":30,"stock":0}]
		13:
			items = [{"name":"Egg","price":10,"cost":7,"stock":0},{"name":"Egg Tray (30)","price":280,"cost":210,"stock":0}]
	var low := kind in [10,13]
	_add_box(rack,"Base",Vector3(0,0.35,0),Vector3(1.8,0.7,0.8),materials.wood)
	if not low:
		_add_box(rack,"Back",Vector3(0,1.1,-0.38),Vector3(1.8,2.2,0.1),materials.wood)
		for y in [0.75,1.35,1.95]:
			_add_box(rack,"Board",Vector3(0,y,0),Vector3(1.8,0.08,0.8),materials.darkwood,false)
	var dedicated_glb := {10:"stand_rice",11:"shelf_canned",12:"shelf_household",13:"stand_egg"}
	var dedicated_boxes := rack.get_children()
	var imported := false
	if kind in [11,12]:
		imported = _import_storage_shelf(rack)
	if not imported:
		imported = _import_furniture_visual(rack, "res://assets/furniture/%s.glb" % dedicated_glb[kind], Vector3.ZERO, 1.0, Vector3.ZERO)
	if imported:
		for part in dedicated_boxes:
			_hide_furniture_meshes(part)
	for i in range(items.size()):
		var index := _ensure_product(items[i])
		var x := -0.55 + float(i % 3)*0.55
		var y := 0.82 if low else (0.68 + floorf(float(i)/3.0)*0.51 if imported else 0.79 + floorf(float(i)/3.0)*0.6)
		if low:
			_add_box(rack,"Bin",Vector3(x,0.76,0),Vector3(0.50,0.12,0.65),materials.darkwood,false)
		if kind == 10:
			_stack_display(rack,Vector3(x,y+0.15,0),index,0.0,1,2,Vector3(0.43,0.30,0.30))
		elif kind == 13:
			var dims := Vector3(0.08,0.30,0.08) if i == 0 else Vector3(0.30,0.30,0.30)
			_stack_display(rack,Vector3(x,y+0.15,0),index,0.0,4 if i == 0 else 1,3 if i == 0 else 2,dims)
		else:
			_stack_display(rack,Vector3(x,y+0.15,0),index,0.0,2,3,Vector3(0.20,0.30,0.14))

func _replacement_fridge_kind(kind: int) -> int:
	if kind not in [3,4] or _furniture_count(3,false) < _furniture_limit(3):
		return kind
	for replacement in [10,11,12,13]:
		if _furniture_count(replacement,false) < _furniture_limit(replacement) and not _free_furniture_slot(replacement).is_empty():
			return replacement
	return kind


func _build_umbrella(rack: Node3D) -> void:
	_add_box(rack,"Umbrella pole",Vector3(0,1.15,0),Vector3(0.07,2.3,0.07),materials.darkwood,false)
	var canopy := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.08
	mesh.bottom_radius = 1.65
	mesh.height = 0.55
	mesh.radial_segments = 8
	canopy.mesh = mesh
	canopy.material_override = materials.red
	canopy.position.y = 2.5
	rack.add_child(canopy)
	var old_parts := rack.get_children()
	if _import_furniture_visual(rack, "res://assets/furniture/umbrella.glb", Vector3(-0.0049444437,-0.268138111,0.0121107399), 4.0, Vector3.ZERO, 0.0):
		for part in old_parts:
			if part is MeshInstance3D:
				part.hide()
			else:
				_hide_furniture_meshes(part)


# ===== V23 STOCKER EMPLOYEES =====
func _stocker_limit() -> int:
	return 2 if stockroom_stage_two else (1 if expanded else 0)

func _show_employees() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var column := _phone_screen()
	_phone_heading(column, "Employees")
	_phone_card(column, "Stockroom assistant", "Restocks shelves | ₱350/day\nHiring fee: ₱1500")
	stocker_ui = Label.new()
	stocker_ui.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(stocker_ui)
	_refresh_stocker_ui()
	_menu_button(column,"Hire stocker - ₱1500",func():
		if stocker_count >= _stocker_limit():
			_show_message("Stocker capacity reached. Expand stockroom first.")
		elif cash + gcash < 1850 + (stocker_count * 350 if stocker_paid_day != day else 0):
			_show_message("Need ₱1500 hiring fee plus ₱350 first wage.")
		else:
			if stocker_paid_day != day:
				_spend_business_funds(stocker_count * 350)
				daily_wages += stocker_count * 350
				total_profit -= stocker_count * 350
			_spend_business_funds(1850)
			stocker_count += 1
			daily_wages += 350
			total_profit -= 350
			stocker_paid_day = day
			_save_game()
		_refresh_stocker_ui()
	)
	_menu_button(column,"Dismiss one stocker",func():
		if stocker_count > 0:
			stocker_count -= 1
			_save_game()
		_refresh_stocker_ui()
	)
	_menu_button(column,"Back to phone",func():
		_close_phone(true)
		_open_phone()
	)

func _refresh_stocker_ui() -> void:
	if is_instance_valid(stocker_ui):
		stocker_ui.text = "EMPLOYEES\nStockers: %d/%d\nHours: 08:00 - 18:00\nWage: ₱350/day each\nWages today: ₱%d\n%s" % [stocker_count,_stocker_limit(),daily_wages,stocker_status]

func _update_stockers(delta: float) -> void:
	var active := mini(stocker_count,_stocker_limit())
	if minute_of_day < 480.0 or minute_of_day >= 1080.0:
		active = 0
		stocker_status = "Off duty"
	elif active > 0 and stocker_paid_day != day:
		var wage := active * 350
		if cash + gcash >= wage:
			_spend_business_funds(wage)
			daily_wages += wage
			total_profit -= wage
			stocker_paid_day = day
		else:
			active = 0
			stocker_status = "Waiting for wages"
	while stocker_nodes.size() > active:
		stocker_nodes.pop_back().queue_free()
	while stocker_nodes.size() < active:
		var worker := Node3D.new()
		add_child(worker)
		worker.position = Vector3(2.5,0,8.0 + stocker_nodes.size())
		_add_box(worker,"Uniform",Vector3(0,0.85,0),Vector3(0.48,0.8,0.35),_mat(Color(0.15,0.55,0.3)),false)
		_add_box(worker,"Head",Vector3(0,1.43,0),Vector3(0.32,0.32,0.32),_mat(Color(0.8,0.57,0.4)),false)
		for x in [-0.14,0.14]:
			_add_box(worker,"Leg",Vector3(x,0.24,0),Vector3(0.18,0.48,0.2),materials.black,false)
		if _install_character_model(worker, "Worker_Female" if stocker_nodes.size() % 2 == 0 else "Worker_Male", 1.7):
			for part in worker.get_children():
				if part is Node3D and part.name != "CharacterModel":
					(part as Node3D).hide()
		_add_box(worker,"Cargo",Vector3(0,0.9,0.4),Vector3(0.5,0.35,0.4),materials.wood,false)
		(worker.get_node("Cargo") as Node3D).hide()
		var label := Label3D.new()
		label.text = "Stocker"
		label.position.y = 1.85
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		worker.add_child(label)
		worker.set_meta("phase",0)
		stocker_nodes.append(worker)
	for worker in stocker_nodes:
		var before: Vector3 = worker.position
		_stocker_step(worker,delta)
		_character_animation(worker, "walk" if worker.position.distance_to(before) > 0.001 else "idle")
	_refresh_stocker_ui()

func _stocker_step(worker: Node3D, delta: float) -> void:
	var phase := int(worker.get_meta("phase",0))
	var target := Vector3(2.5,0,8.0)
	var idx := int(worker.get_meta("index",-1))
	if phase == 0:
		for i in range(products.size()):
			if int(products[i]["stock"]) < mini(10, _shelf_capacity(i)) and int(reserve.get(i,0)) > 0 and _product_available(i):
				idx = i
				worker.set_meta("index",i)
				worker.set_meta("phase",1)
				return
		if not boxes.is_empty() and _reserve_count() < _storage_capacity():
			worker.set_meta("phase",5)
			return
		stocker_status = "Idle - reserve empty or shelves sufficiently stocked"
	elif phase == 1:
		stocker_status = "Collecting reserve stock"
	elif phase == 2:
		target = Vector3(2.5,0,5.2)
		stocker_status = "Carrying products to selling area"
	elif phase == 3:
		var found := false
		for display in displays:
			if is_instance_valid(display) and int(display.get_meta("product_index")) == idx:
				target = display.global_position
				target.y = 0
				target.z += 0.7
				found = true
				break
		if not found:
			worker.set_meta("phase",4)
			return
		stocker_status = "Restocking " + str(products[idx]["name"])
	elif phase == 4:
		target = Vector3(2.5,0,5.2)
	elif phase == 5:
		if boxes.is_empty():
			worker.set_meta("phase",0)
			return
		target = boxes[0].position
		target.y = 0
		stocker_status = "Collecting delivery"
	elif phase == 6:
		stocker_status = "Storing delivered supplies"
	var direction := target - worker.position
	if direction.length() > 0.15:
		worker.rotation.y = atan2(direction.x,direction.z)
		worker.position = worker.position.move_toward(target,delta*2.5)
		return
	if phase == 1:
		(worker.get_node("Cargo") as Node3D).show()
		worker.set_meta("phase",2)
	elif phase == 2:
		worker.set_meta("phase",3)
	elif phase == 3:
		if idx >= 0 and idx < products.size() and _product_available(idx):
			var amount := mini(int(reserve.get(idx,0)),maxi(0,_shelf_capacity(idx)-int(products[idx]["stock"])))
			if amount > 0:
				products[idx]["stock"] += amount
				reserve[idx] = int(reserve.get(idx,0))-amount
				if int(reserve[idx]) == 0:
					reserve.erase(idx)
				_update_hud()
		(worker.get_node("Cargo") as Node3D).hide()
		worker.set_meta("phase",4)
	elif phase == 4:
		worker.set_meta("phase",0)
	elif phase == 5:
		(worker.get_node("Cargo") as Node3D).show()
		worker.set_meta("delivery_box",boxes[0])
		worker.set_meta("phase",6)
	elif phase == 6:
		var box := worker.get_meta("delivery_box",null) as Node3D
		if is_instance_valid(box) and box in boxes:
			var contents: Dictionary = box.get_meta("contents")
			var space := maxi(0,_storage_capacity()-_reserve_count())
			for key in contents.keys():
				var amount := mini(space,int(contents[key]))
				if amount > 0:
					reserve[key] = int(reserve.get(key,0))+amount
					contents[key] = int(contents[key])-amount
					space -= amount
					if int(contents[key]) == 0:
						contents.erase(key)
			if contents.is_empty():
				boxes.erase(box)
				box.queue_free()
			else:
				box.set_meta("contents",contents)
			_update_hud()
		(worker.get_node("Cargo") as Node3D).hide()
		worker.set_meta("phase",0)


# ===== V24 MARKET EVENTS AND PRICES =====
func _event_for_day(value: int) -> int:
	# Predictable repeating game calendar; day one is always normal.
	match posmod(value, 14):
		3,4: return 1
		5, 12: return 2
		7: return 3
		9: return 4
		0: return 5
	return 0


# V24.1: independent display preferences and responsive logical viewport.
var display_mode: int = 2
var display_resolution: Vector2i = Vector2i(1920, 1080)
var display_vsync: bool = true
var display_fps: int = 60
const DISPLAY_CONFIG = "user://display_settings.cfg"

func _load_display_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(DISPLAY_CONFIG) == OK:
		display_mode = clampi(int(cfg.get_value("display", "mode", 2)), 0, 2)
		display_resolution = cfg.get_value("display", "resolution", Vector2i(1920,1080))
		display_vsync = bool(cfg.get_value("display", "vsync", true))
		display_fps = int(cfg.get_value("display", "fps", 60))
	var win := get_tree().root
	win.content_scale_size = Vector2i(1280, 800)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	win.min_size = Vector2i(640, 400)
	win.unresizable = false
	_apply_display_settings()

func _apply_display_settings() -> void:
	var win := get_tree().root
	var screen := DisplayServer.screen_get_usable_rect(win.current_screen)
	if display_mode == 0:
		win.mode = Window.MODE_WINDOWED
		win.borderless = false
		win.size = Vector2i(mini(display_resolution.x, screen.size.x), mini(display_resolution.y, screen.size.y))
		win.position = screen.position + (screen.size - win.size) / 2
	elif display_mode == 1:
		win.mode = Window.MODE_FULLSCREEN
	else:
		win.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if display_vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = display_fps
	_apply_graphics_quality()

func _save_display_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("display", "mode", display_mode)
	cfg.set_value("display", "resolution", display_resolution)
	cfg.set_value("display", "vsync", display_vsync)
	cfg.set_value("display", "fps", display_fps)
	cfg.save(DISPLAY_CONFIG)

var display_dialog: AcceptDialog

func _show_display_settings() -> void:
	if is_instance_valid(display_dialog):
		return
	var dialog := AcceptDialog.new()
	display_dialog = dialog
	dialog.title = "Display Settings"
	dialog.ok_button_text = "Apply"
	var col := VBoxContainer.new()
	dialog.add_child(col)
	var modes := OptionButton.new()
	for label in ["Windowed", "Borderless fullscreen", "Fullscreen"]:
		modes.add_item(label)
	modes.select(display_mode)
	col.add_child(modes)
	var resolutions := OptionButton.new()
	var sizes: Array[Vector2i] = [Vector2i(1024,768), Vector2i(1280,720), Vector2i(1366,768), Vector2i(1600,900), Vector2i(1920,1080), Vector2i(2560,1440)]
	var desktop := DisplayServer.screen_get_size(get_tree().root.current_screen)
	if not sizes.has(desktop):
		sizes.append(desktop)
	for size in sizes:
		resolutions.add_item("%d x %d (windowed)" % [size.x,size.y])
	resolutions.select(maxi(0,sizes.find(display_resolution)))
	col.add_child(resolutions)
	resolutions.disabled = display_mode != 0
	modes.item_selected.connect(func(index: int): resolutions.disabled = index != 0)
	var note := Label.new()
	note.text = "Fullscreen uses the monitor resolution. F11 toggles fullscreen."
	col.add_child(note)
	var sync := CheckButton.new()
	sync.text = "VSync"
	sync.button_pressed = display_vsync
	col.add_child(sync)
	var fps := OptionButton.new()
	for limit in [30,60,120,144,0]:
		fps.add_item("Unlimited FPS" if limit == 0 else "%d FPS" % limit, limit)
	fps.select(maxi(0,fps.get_item_index(display_fps)))
	col.add_child(fps)
	add_child(dialog)
	dialog.confirmed.connect(func():
		display_mode = modes.selected
		display_resolution = sizes[resolutions.selected]
		display_vsync = sync.button_pressed
		display_fps = fps.get_selected_id()
		_apply_display_settings()
		_save_display_settings()
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(560, 340))


# ===== V25 BUSINESS PROGRESSION =====
func _business_title() -> String:
	return ["Small Sari-Sari Store", "Neighborhood Store", "Established Store"][clampi(business_level,1,3)-1]

func _check_business_level() -> void:
	var reward := 0
	if business_level == 1 and lifetime_sales >= 50 and reputation >= 60 and expanded:
		business_level = 2
		reward += 5000
	if business_level == 2 and lifetime_sales >= 150 and reputation >= 80 and expanded and selling_expanded and stockroom_stage_two:
		business_level = 3
		reward += 15000
	if reward > 0:
		cash += reward
		_update_hud()
		_show_message("BUSINESS LEVEL %d! %s | Reward: ₱%d" % [business_level,_business_title(),reward])
		_save_game()

func _admin_progress() -> void:
	lifetime_sales += 50
	_change_reputation(20)
	_check_business_level()
	_admin_refresh()
	_save_game()

func _progress_bar(col: VBoxContainer, caption: String, value: int, target: int) -> void:
	var label := Label.new()
	label.text = "%s: %d / %d" % [caption,value,target]
	col.add_child(label)
	var bar := ProgressBar.new()
	bar.max_value = target
	bar.value = mini(value,target)
	col.add_child(bar)

func _show_progress() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_phone_heading(col, "Expansion & milestones")
	var heading := Label.new()
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.text = "BUSINESS PROGRESS | Level %d / 3\n%s" % [business_level,_business_title()]
	heading.add_theme_font_size_override("font_size",22)
	col.add_child(heading)
	if business_level < 3:
		var target := 50 if business_level == 1 else 150
		_progress_bar(col,"Lifetime successful sales",lifetime_sales,target)
		_progress_bar(col,"Reputation",reputation,60 if business_level == 1 else 80)
		var requirement := Label.new()
		requirement.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		requirement.text = "Stockroom expansion 1: %s" % ("Complete" if expanded else "Required")
		if business_level == 2:
			requirement.text += "\nSelling expansion: %s\nStockroom expansion 2: %s" % ["Complete" if selling_expanded else "Required","Complete" if stockroom_stage_two else "Required"]
		requirement.text += "\nNext reward: ₱%d" % (5000 if business_level == 1 else 15000)
		col.add_child(requirement)
	else:
		var maximum := Label.new()
		maximum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		maximum.text = "Maximum level reached!\nLifetime successful sales: %d" % lifetime_sales
		col.add_child(maximum)
	var milestones := Label.new()
	milestones.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	milestones.text = "MILESTONES\nFirst sale: %s\n50 successful sales: %s\n150 successful sales: %s\nNeighborhood Store: %s\nEstablished Store: %s" % ["Complete" if lifetime_sales >= 1 else "Pending","Complete" if lifetime_sales >= 50 else "Pending","Complete" if lifetime_sales >= 150 else "Pending","Complete" if business_level >= 2 else "Pending","Complete" if business_level >= 3 else "Pending"]
	col.add_child(milestones)
	_menu_button(col,"Back to phone",func():
		_close_phone(true)
		_open_phone())
	_menu_button(col,"Close (Tab)",_close_phone)


# V26 supplier promotions and demand tracking.
func _supplier_discount() -> int:
	# Stable daily offer, unaffected by reopening the phone or reloading.
	if posmod(day * 17 + 3, 7) < 3:
		return 10 + posmod(day * 13, 4) * 5
	return 0

func _supplier_line_cost(index: int, qty: int) -> int:
	var discount := _supplier_discount() + (5 if qty >= 20 else 0)
	return ceili(float(qty * int(products[index]["cost"])) * (1.0 - float(discount) / 100.0))

func _repeat_supplier_order() -> void:
	if last_supplier_order.is_empty():
		phone_status.text = "No previous supplier order yet."
		return
	for i in range(quantities.size()):
		quantities[i].value = int(last_supplier_order.get(i, 0))
	_phone_changed(0)
	phone_status.text = "Previous quantities loaded. Review today's price before ordering."

func _show_demand_report() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_phone_heading(col, "Inventory")
	var search := LineEdit.new()
	search.placeholder_text = "Find product..."
	col.add_child(search)
	var rows := VBoxContainer.new()
	col.add_child(rows)
	for i in range(products.size()):
		if not _product_available(i):
			continue
		var remaining := int(reserve.get(i, 0))
		var shelf := int(products[i]["stock"])
		var card := _phone_card(rows, str(products[i]["name"]), "Shelf: %d | Reserve: %d\nSold: %d | Requests: %d%s" % [shelf, remaining, int(product_sales.get(i, 0)), int(product_requests.get(i, 0)), " | LOW STOCK" if remaining+shelf < 10 else ""], Color("843e38") if remaining+shelf < 10 else Color("294c40"))
		card.set_meta("product_name", str(products[i]["name"]).to_lower())
	search.text_changed.connect(func(query: String):
		for child in rows.get_children():
			child.visible = str(child.get_meta("product_name")).contains(query.to_lower().strip_edges()))


func _build_neighborhood() -> void:
	var area := Node3D.new()
	area.name = "Barangay"
	add_child(area)
	var concrete := _mat(Color("#a9a59b"))
	var seam := _mat(Color("#777970"))
	var grass := _mat(Color("#697d46"))
	var soil := _mat(Color("#8b7959"))
	var metal := _mat(Color("#777e80"))
	var wire := _mat(Color("#303236"))
	for x in [-31.0, 31.0]:
		_add_box(area,"Grassy verge",Vector3(x,-0.30,-8),Vector3(30,0.12,27),grass,false)
		_add_box(area,"Back garden",Vector3(x,-0.30,24),Vector3(30,0.12,35),grass,false)
	_build_connected_roads(area, concrete, seam)
	var colors := [Color("#e1c9a1"),Color("#b6c6b3"),Color("#b4c5d0"),Color("#d2b1a0")]
	for i in range(4):
		_barangay_house(area,Vector3(-36.0+float(i)*24.0,-0.34,-39),colors[i],i,0.0)
	for i in range(3):
		_barangay_house(area,Vector3(-24,-0.34,-8.0+float(i)*17.0),colors[i],i+4,PI/2)
		_barangay_house(area,Vector3(29,-0.34,-8.0+float(i)*17.0),colors[3-i],i+7,-PI/2)
	for x in [-42.0,-22.0,-2.0,18.0,38.0]:
		var pole := Vector3(x,-0.34,-32.5)
		_add_box(area,"Concrete utility pole",pole+Vector3(0,3.6,0),Vector3(0.25,7.2,0.25),concrete,true)
		_add_box(area,"Crossarm",pole+Vector3(0,6.8,0),Vector3(0.25,0.15,1.7),metal,false)
		_add_box(area,"Lamp arm",pole+Vector3(0,5.7,0.8),Vector3(0.10,0.10,1.6),metal,false)
		_add_box(area,"Street lamp",pole+Vector3(0,5.65,1.6),Vector3(0.35,0.14,0.55),materials.white,false)
		var lamp := OmniLight3D.new()
		lamp.position = pole+Vector3(0,5.4,1.6)
		lamp.light_color = Color("#ffdc9b")
		lamp.omni_range = 10.0
		lamp.light_energy = 0.0
		area.add_child(lamp)
		barangay_lamps.append(lamp)
		if x < 38.0:
			for offset in [-0.65,0.0,0.65]:
				var last := pole+Vector3(0,6.95,offset)
				for j in range(1,9):
					var t := float(j)/8.0
					var next := pole+Vector3(20.0*t,6.95-0.85*sin(PI*t),offset)
					_barangay_rod(area,last,next,0.035,wire)
					last = next
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = 2701
	for i in range(22):
		var x := local_rng.randf_range(35,44) * (-1.0 if i%2==0 else 1.0)
		var z := local_rng.randf_range(-17,43)
		_barangay_palm(area,Vector3(x,-0.34,z),local_rng.randf_range(3.5,6.5),soil,grass)

	_build_kawing_arch(area)
	_expand_barangay_landscape(area, concrete, grass, soil, colors, local_rng)
	_build_living_barangay(area)
	_build_barangay_landmarks(area)

func _barangay_house(parent: Node3D, pos: Vector3, paint: Color, variant: int, angle: float) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = angle
	parent.add_child(house)
	var wall := _mat(paint)
	var roof_mat := _mat(Color("#8e5145") if variant%2==0 else Color("#818b8d"))
	_add_box(house,"House walls",Vector3(0,1.5,0),Vector3(8,3,6),wall,true)
	_add_box(house,"Foundation",Vector3(0,0.12,0),Vector3(8.3,0.24,6.3),materials.outside,false)
	_add_box(house,"Door",Vector3(0,1.05,3.04),Vector3(1.05,2.1,0.12),materials.wood,false)
	for x in [-2.5,2.5]:
		_add_box(house,"Window frame",Vector3(x,1.65,3.05),Vector3(1.65,1.3,0.13),materials.white,false)
		_add_box(house,"Window pane",Vector3(x,1.65,3.13),Vector3(1.45,1.1,0.04),materials.black,false)
		for offset in [-0.48,0.0,0.48]:
			_add_box(house,"Window grille",Vector3(x+offset,1.65,3.17),Vector3(0.045,1.1,0.045),materials.white,false)
	_barangay_gable(house, Vector3(0,3.0,0), 8.8, 7.0, roof_mat, wall)
	_add_box(house,"Front step",Vector3(0,0.1,3.45),Vector3(2,0.2,0.9),materials.outside,false)

func _barangay_rod(parent: Node3D, a: Vector3, b: Vector3, thickness: float, mat: Material) -> void:
	var rod := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(thickness,thickness,a.distance_to(b))
	rod.mesh = mesh
	rod.material_override = mat
	parent.add_child(rod)
	rod.position = (a+b)*0.5
	rod.look_at(parent.to_global(b),Vector3.UP)

func _barangay_palm(parent: Node3D, pos: Vector3, height: float, bark: Material, leaf: Material) -> void:
	var trunk := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.10
	cylinder.bottom_radius = 0.23
	cylinder.height = height
	cylinder.radial_segments = 8
	trunk.mesh = cylinder
	trunk.material_override = bark
	trunk.position = pos+Vector3(0,height*0.5,0)
	parent.add_child(trunk)
	for i in range(7):
		var frond := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.52,0.07,2.6)
		frond.mesh = mesh
		frond.material_override = leaf
		var angle := float(i)*TAU/7.0
		frond.position = pos+Vector3(sin(angle)*1.05,height-0.1,cos(angle)*1.05)
		frond.rotation = Vector3(0.23,angle,0)
		parent.add_child(frond)


# V27.1: proximity-operated garage entrance, accessible from both sides.
func _update_garage_shutter(delta: float) -> void:
	var shutter := get_node_or_null("Garage shutter") as Node3D
	if not is_instance_valid(shutter):
		return
	var entrance := Vector2(13.0, 6.5)
	var radius := 4.5 if shutter.position.y > 1.6 else 3.5
	var should_open := false
	if is_instance_valid(player):
		should_open = Vector2(player.position.x, player.position.z).distance_to(entrance) < radius
	for worker in stocker_nodes:
		if is_instance_valid(worker) and Vector2(worker.position.x, worker.position.z).distance_to(entrance) < radius:
			should_open = true
	if truck_phase != 0 and is_instance_valid(truck) and truck.position.z > -3.0:
		should_open = true
	if furniture_phase != 0 and is_instance_valid(tricycle) and tricycle.position.z > -3.0:
		should_open = true
	shutter.position.y = move_toward(shutter.position.y, 4.75 if should_open else 1.55, delta * 4.0)


func _build_kawing_arch(parent: Node3D) -> void:
	var arch := Node3D.new()
	arch.name = "Barangay Kawing Welcome Arch"
	arch.position = Vector3(48.0,-0.13,-26.0)
	arch.rotation.y = -PI/2
	parent.add_child(arch)
	var steel := _mat(Color("#a18a51"))
	var board := _mat(Color("#d4b66c"))
	var base := _mat(Color("#96958c"))
	for x in [-4.8,4.8]:
		_add_box(arch,"Concrete footing",Vector3(x,0.35,0),Vector3(0.8,0.7,0.8),base,true)
		for offset in [-0.23,0.23]:
			_add_box(arch,"Steel upright",Vector3(x+offset,3.25,0),Vector3(0.09,6.0,0.12),steel,false)
		for i in range(8):
			var y := 0.7+float(i)*0.68
			_barangay_rod(arch,Vector3(x-0.23,y,0),Vector3(x+0.23,y+0.68,0),0.065,steel)
			_add_box(arch,"Cross brace",Vector3(x,y,0),Vector3(0.55,0.065,0.1),steel,false)
	for y in [5.25,6.35]:
		_add_box(arch,"Truss beam",Vector3(0,y,0),Vector3(10.1,0.10,0.14),steel,false)
	for i in range(10):
		var x := -5.0+float(i)
		_barangay_rod(arch,Vector3(x,5.25,0),Vector3(x+0.5,6.35,0),0.065,steel)
		_barangay_rod(arch,Vector3(x+0.5,6.35,0),Vector3(x+1.0,5.25,0),0.065,steel)
	for side in [-1.0,1.0]:
		_barangay_rod(arch,Vector3(side*3.4,6.35,0),Vector3(side*1.85,7.65,0),0.09,steel)
	_add_box(arch,"Upper truss",Vector3(0,7.65,0),Vector3(3.8,0.09,0.12),steel,false)
	_kawing_sign(arch,"BARANGAY KAWING",5.8,9.1,0.76,0.012,48,board)
	_kawing_sign(arch,"WELCOME",7.25,3.7,0.65,0.009,48,board)

func _kawing_sign(parent: Node3D, words: String, y: float, width: float, height: float, pixel: float, font: int, board: Material) -> void:
	_add_box(parent,"Welcome signboard",Vector3(0,y,0),Vector3(width,height,0.18),board,false)
	for side in [-1.0,1.0]:
		var label := Label3D.new()
		label.text = words
		label.font_size = font
		label.pixel_size = pixel
		label.modulate = Color("#772e25")
		label.outline_size = 0
		label.position = Vector3(0,y,side*0.105)
		label.rotation.y = PI if side < 0.0 else 0.0
		parent.add_child(label)


# V28: thick roof panels, closed gable ends and extended landscape.
func _barangay_gable(parent: Node3D, base: Vector3, width: float, depth: float, mat: Material, wall: Material) -> void:
	var pitch := 0.28
	var half_depth := depth * 0.5
	var rise := half_depth * tan(pitch)
	for side in [-1.0, 1.0]:
		var panel := Node3D.new()
		panel.position = base + Vector3(0, rise * 0.5 + 0.12, side * half_depth * 0.5)
		panel.rotation.x = side * pitch
		parent.add_child(panel)
		_add_box(panel, "Solid metal roof", Vector3.ZERO, Vector3(width, 0.24, half_depth / cos(pitch) + 0.12), mat, false)
	_add_box(parent, "Ridge cap", base + Vector3(0, rise + 0.19, 0), Vector3(width, 0.22, 0.28), mat, false)
	# Solid stepped gable infill, avoids open gaps below the roof.
	for i in range(8):
		var t := float(i) / 8.0
		var h := rise / 8.0
		for side in [-1.0, 1.0]:
			_add_box(parent, "Gable end", base + Vector3(side * (width * 0.5 - 0.48), h * (float(i) + 0.5), 0), Vector3(0.22, h + 0.02, maxf(0.12, depth * (1.0 - t - 0.125))), wall, false)

func _refresh_store_roof() -> void:
	var old := get_node_or_null("Exterior pitched roofs")
	if is_instance_valid(old):
		remove_child(old)
		old.queue_free()
	var roofs := Node3D.new()
	roofs.name = "Exterior pitched roofs"
	add_child(roofs)
	var metal := _surface_texture(Color("#86564a"), 2)
	var width := 14.0 if selling_expanded else 10.0
	var center := 2.0 if selling_expanded else 0.0
	_barangay_gable(roofs, Vector3(center,3.88,0), width + 0.5, 13.5, metal, materials.wall)
	var length := 21.0 if stockroom_stage_two else (14.0 if expanded else 7.0)
	_barangay_gable(roofs, Vector3(0,3.88,6.5 + length * 0.5), 16.4, length + 0.2, metal, materials.wall)

func _expand_barangay_landscape(area: Node3D, concrete: Material, grass: Material, soil: Material, colors: Array, local_rng: RandomNumberGenerator) -> void:
	var field := _mat(Color("#879750"))
	var distant := _mat(Color("#62794d"))
	for side in [-1.0,1.0]:
		for i in range(7):
			var x: float = float(side) * (59.0 + float(i)*18.0)
			_barangay_house(area,Vector3(x,-0.34,-40),colors[i%colors.size()],i,0.0)
		for i in range(7):
			var z := -5.0 + float(i)*14.0
			_barangay_house(area,Vector3(side*88.0,-0.34,z),colors[(i+1)%colors.size()],i,side*PI/2.0)
		_add_box(area,"Rice field",Vector3(side*133.0,-0.29,54),Vector3(75,0.12,90),field,false)
		for i in range(9):
			_add_box(area,"Field bund",Vector3(side*133.0,-0.20,14+float(i)*10),Vector3(75,0.14,0.38),soil,false)
	for i in range(84):
		var x := local_rng.randf_range(102,185) * (-1.0 if i%2==0 else 1.0)
		var z := local_rng.randf_range(-180,180)
		if absf(z+26.0) < 7.0:
			continue
		_barangay_palm(area,Vector3(x,-0.34,z),local_rng.randf_range(4.0,8.0),soil,grass)
	# Large overlapping distant hills conceal the square terrain edge.
	for i in range(24):
		var angle := float(i)*TAU/24.0
		var hill := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 2.0
		mesh.radial_segments = 16
		mesh.rings = 8
		hill.mesh = mesh
		hill.material_override = distant
		hill.scale = Vector3(65,local_rng.randf_range(22,48),65)
		hill.position = Vector3(cos(angle)*245,-8,sin(angle)*245)
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		area.add_child(hill)
	# Boundary collision is concealed by peripheral vegetation and hills.
	for side in [-1.0,1.0]:
		for axis in [0,1]:
			var boundary := StaticBody3D.new()
			boundary.position = Vector3(side*198,2,0) if axis == 0 else Vector3(0,2,side*198)
			var collider := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(1,12,400) if axis == 0 else Vector3(400,12,1)
			collider.shape = shape
			boundary.add_child(collider)
			area.add_child(boundary)
	world_env.fog_enabled = true
	world_env.fog_light_color = Color(0.58,0.68,0.76)
	world_env.fog_density = 0.002


func _build_connected_roads(area: Node3D, concrete: Material, seam: Material) -> void:
	var paving := _mat(Color("#c5c1b6"))
	# Main road is continuous; branches stop at its edge, not on top of it.
	_add_box(area,"Main road",Vector3(0,-0.24,-26),Vector3(400,0.22,8),concrete,true)
	for x in [-75.0,75.0]:
		_add_box(area,"Side road",Vector3(x,-0.24,34.25),Vector3(7,0.22,112.5),concrete,true)
	_add_box(area,"Back road",Vector3(0,-0.24,94),Vector3(157,0.22,7),concrete,true)
	# Sidewalk strips split at the two branch roads and delivery crossing.
	for segment in [Vector2(-139.25,121.5),Vector2(-40.825,57.65),Vector2(42.825,55.65),Vector2(139.25,121.5)]:
		_add_box(area,"North sidewalk",Vector3(segment.x,-0.24,-21.15),Vector3(segment.y,0.22,1.7),paving,true)
	_add_box(area,"South sidewalk",Vector3(0,-0.235,-30.85),Vector3(400,0.23,1.7),paving,true)
	for x in [-75.0,75.0]:
		for offset in [-4.35,4.35]:
			_add_box(area,"Branch sidewalk",Vector3(x+offset,-0.235,34.25),Vector3(1.7,0.23,112.5),paving,true)
	for z in [89.65,98.35]:
		_add_box(area,"Back sidewalk",Vector3(0,-0.235,z),Vector3(140,0.23,1.7),paving,true)
	# Flush driveway and pedestrian approach across the verge.
	# Covered drainage: dark narrow seams, no raised open channels.
	for z in [-31.75,-20.25]:
		for segment in [Vector2(-139.25,121.5),Vector2(-40.825,57.65),Vector2(42.825,55.65),Vector2(139.25,121.5)]:
			_add_box(area,"Covered drain seam",Vector3(segment.x,-0.115,z),Vector3(segment.y,0.015,0.09),seam,false)

func _build_outdoor_extra(rack: Node3D, kind: int) -> void:
	var cement := _mat(Color("#a8a49a"))
	var bamboo := _mat(Color("#b89a56"))
	if kind == 16:
		_outdoor_cylinder(rack,Vector3(0,0.40,0),0.22,0.8,cement)
		_outdoor_cylinder(rack,Vector3(0,0.83,0),0.67,0.12,cement)
		for i in range(4):
			var angle := float(i)*TAU/4.0
			var spot := Vector3(cos(angle)*0.95,0,sin(angle)*0.95)
			_outdoor_cylinder(rack,spot+Vector3(0,0.23,0),0.16,0.46,cement)
			_outdoor_cylinder(rack,spot+Vector3(0,0.48,0),0.28,0.12,cement)
	elif kind == 17:
		var green := _mat(Color("#426c43"))
		_add_box(rack,"Bin body",Vector3(0,0.43,0),Vector3(0.48,0.86,0.48),green)
		_add_box(rack,"Bin lid",Vector3(0,0.89,0),Vector3(0.55,0.09,0.55),materials.black,false)
	else:
		_add_box(rack,"Kubo foundation",Vector3(0,0.02,0),Vector3(2.5,0.12,2.5),bamboo,true)
		for x in [-1.1,1.1]:
			for z in [-1.1,1.1]:
				_add_box(rack,"Bamboo post",Vector3(x,1.15,z),Vector3(0.12,2.3,0.12),bamboo,true)
			_add_box(rack,"Bamboo bench",Vector3(x*0.77,0.45,0),Vector3(0.42,0.12,1.9),bamboo,true)
			_add_box(rack,"Bench support",Vector3(x*0.77,0.23,0),Vector3(0.12,0.46,1.6),bamboo,true)
		_barangay_gable(rack,Vector3(0,2.3,0),2.9,2.9,_mat(Color("#a28b51")),bamboo)
	if kind == 17 or kind == 18:
		var old_parts := rack.get_children()
		var imported := false
		if kind == 17:
			imported = _import_furniture_visual(rack, "res://assets/environment/garbage.glb", Vector3(0,-0.093082,-0.1451005), 0.38, Vector3.ZERO)
		else:
			imported = _import_furniture_visual(rack, "res://assets/environment/kubo_textured.glb", Vector3.ZERO, 11.0, Vector3.ZERO)
		if imported:
			for part in old_parts:
				_hide_furniture_meshes(part)
				if kind == 18 and part is Node3D:
					part.position *= 2.2
					part.scale *= 2.2

		elif kind == 18:
			for part in old_parts:
				if part is Node3D:
					part.position *= 2.2
					part.scale *= 2.2

func _outdoor_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)
	var visual := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	visual.mesh = mesh
	visual.material_override = mat
	body.add_child(visual)
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	collider.shape = shape
	body.add_child(collider)

# V29: ambient traffic and residents, independent of business NPCs.
var ambient_vehicles: Array[Node3D] = []
var ambient_walkers: Array[Node3D] = []

func _build_living_barangay(area: Node3D) -> void:
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = 2901
	var rubber := _mat(Color("#292929"))
	var glass := _mat(Color("#435c70"))
	var lamp_mat := _mat(Color("#fff1bd"))
	for i in range(8):
		var vehicle := Node3D.new()
		vehicle.name = "Ambient vehicle %d" % i
		area.add_child(vehicle)
		var direction: float = 1.0 if i%2 == 0 else -1.0
		vehicle.position = Vector3(-175.0+float(i)*47.0,-0.13,-26.0+direction*1.9)
		vehicle.rotation.y = PI/2.0*direction
		vehicle.set_meta("direction",direction)
		vehicle.set_meta("speed", 6.0 if i%3 == 0 else 8.0)
		var paint := _mat(Color.from_hsv(local_rng.randf(),0.55,0.72))
		var kind: int = i%3
		var width: float = 1.65 if kind == 0 else (1.25 if kind == 1 else 0.45)
		var length: float = 3.5 if kind == 0 else 2.1
		_add_box(vehicle,"Chassis",Vector3(0,0.48,0),Vector3(width,0.48,length),paint,false)
		if kind == 0:
			_add_box(vehicle,"Cabin",Vector3(0,0.99,-0.15),Vector3(1.4,0.65,1.65),glass,false)
			_add_box(vehicle,"Roof",Vector3(0,1.35,-0.15),Vector3(1.48,0.12,1.7),paint,false)
		elif kind == 1:
			_add_box(vehicle,"Sidecar",Vector3(0.43,0.72,-0.15),Vector3(0.7,0.7,1.4),paint,false)
			_add_box(vehicle,"Canopy",Vector3(0.2,1.65,0),Vector3(1.5,0.12,1.85),paint,false)
			for x in [-0.5,0.85]:
				for z in [-0.7,0.7]:
					_add_box(vehicle,"Canopy post",Vector3(x,1.1,z),Vector3(0.06,1.05,0.06),rubber,false)
		if kind != 0:
			var rider_x: float = -0.35 if kind == 1 else 0.0
			_add_box(vehicle,"Rider",Vector3(rider_x,1.05,-0.2),Vector3(0.35,0.65,0.32),paint,false)
			_add_box(vehicle,"Helmet",Vector3(rider_x,1.48,-0.2),Vector3(0.32,0.3,0.32),rubber,false)
		var wheel_positions: Array[Vector3] = []
		if kind == 0:
			for x in [-0.76,0.76]:
				for z in [-1.05,1.05]:
					wheel_positions.append(Vector3(x,0.32,z))
		else:
			var wheel_x: float = -0.35 if kind == 1 else 0.0
			wheel_positions = [Vector3(wheel_x,0.32,-0.75),Vector3(wheel_x,0.32,0.75)]
			if kind == 1:
				wheel_positions.append(Vector3(0.75,0.32,-0.25))
		for p in wheel_positions:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.32
			mesh.bottom_radius = 0.32
			mesh.height = 0.17
			mesh.radial_segments = 12
			wheel.mesh = mesh
			wheel.material_override = rubber
			wheel.rotation.z = PI/2.0
			wheel.position = p
			vehicle.add_child(wheel)
		_add_box(vehicle,"Headlamp",Vector3(0,0.65,length/2.0),Vector3(width*0.65,0.16,0.06),lamp_mat,false)
		var light := SpotLight3D.new()
		light.name = "TrafficHeadlight"
		light.position = Vector3(0,0.65,length/2.0)
		light.rotation.y = PI
		light.spot_range = 12.0
		light.spot_angle = 30.0
		light.light_color = Color("#fff1d0")
		light.light_energy = 0.0
		vehicle.add_child(light)
		ambient_vehicles.append(vehicle)
	for i in range(12):
		var resident := Node3D.new()
		resident.name = "Resident %d" % i
		area.add_child(resident)
		var direction: float = 1.0 if i%2 == 0 else -1.0
		resident.position = Vector3(-175.0+float(i)*31.0,-0.12,-30.85)
		resident.set_meta("direction",direction)
		resident.set_meta("speed",local_rng.randf_range(0.9,1.45))
		resident.rotation.y = direction*PI/2.0
		var shirt := _mat(Color.from_hsv(local_rng.randf(),0.45,0.8))
		_add_box(resident,"Torso",Vector3(0,1.05,0),Vector3(0.43,0.65,0.26),shirt,false)
		var head := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.20
		sphere.height = 0.40
		head.mesh = sphere
		head.material_override = materials.skin
		head.position.y = 1.58
		resident.add_child(head)
		for j in range(2):
			var leg := Node3D.new()
			leg.name = "Leg%d" % j
			leg.position = Vector3(-0.12 if j == 0 else 0.12,0.73,0)
			resident.add_child(leg)
			_add_box(leg,"Trouser",Vector3(0,-0.31,0),Vector3(0.19,0.62,0.20),rubber,false)
			_add_box(leg,"Shoe",Vector3(0,-0.65,0.07),Vector3(0.20,0.12,0.32),rubber,false)
		if _install_character_model(resident, CHARACTER_CUSTOMERS[i % CHARACTER_CUSTOMERS.size()], 1.7):
			for part in resident.get_children():
				if part is Node3D and part.name != "CharacterModel":
					(part as Node3D).hide()
		ambient_walkers.append(resident)

func _update_living_barangay(delta: float) -> void:
	var night: bool = minute_of_day < 360.0 or minute_of_day >= 1080.0
	for i in range(ambient_vehicles.size()):
		var vehicle: Node3D = ambient_vehicles[i]
		var direction: float = float(vehicle.get_meta("direction"))
		vehicle.visible = not night or i%2 == 0 or i == 1
		var speed: float = float(vehicle.get_meta("speed")) * (0.7 if weather >= 2 else 1.0)
		# Ambient vehicles yield to the player; no collision or damage mechanic.
		if is_instance_valid(player):
			var gap: float = (player.position.x-vehicle.position.x)*direction
			if gap >= -1.0 and gap < 5.0 and absf(player.position.z-vehicle.position.z)<1.5:
				speed = 0.0
		vehicle.position.x += direction*speed*delta
		if absf(vehicle.position.x)>190.0:
			vehicle.position.x = -direction*190.0
		var light := vehicle.get_node("TrafficHeadlight") as SpotLight3D
		light.light_energy = 1.2 if night and vehicle.visible else 0.0
	for i in range(ambient_walkers.size()):
		var resident: Node3D = ambient_walkers[i]
		resident.visible = (not night or i%4 == 0) and (weather < 2 or i%3 == 0)
		var direction: float = float(resident.get_meta("direction"))
		resident.position.x += direction*float(resident.get_meta("speed"))*delta
		if absf(resident.position.x)>190.0:
			resident.position.x = -direction*190.0
		_character_animation(resident, "walk")
		var swing: float = sin(resident.position.x*6.0)*0.38
		(resident.get_node("Leg0") as Node3D).rotation.x = swing
		(resident.get_node("Leg1") as Node3D).rotation.x = -swing

# V29.1: landmarks in the vacant central rear district.
var landmark_animals: Array[Node3D] = []
var landmark_clock: float = 0.0

func _landmark_label(parent: Node3D, words: String, pos: Vector3) -> void:
	var label := Label3D.new()
	label.text = words
	label.font_size = 64
	label.pixel_size = 0.012
	label.modulate = Color.WHITE
	label.outline_size = 8
	label.position = pos
	parent.add_child(label)

func _build_barangay_landmarks(area: Node3D) -> void:
	var cement := _mat(Color("#aaa69b"))
	var blue := _mat(Color("#315e89"))
	var cream := _mat(Color("#e1d3ac"))
	var steel := _mat(Color("#535b60"))
	var court := Node3D.new()
	court.position = Vector3(-34,-0.34,68)
	area.add_child(court)
	_add_box(court,"Court slab",Vector3(0,0.12,0),Vector3(18,0.24,28),cement,true)
	for x in [-8.0,8.0]:
		_add_box(court,"Sideline",Vector3(x,0.25,0),Vector3(0.10,0.02,26),materials.white,false)
	for z in [-13.0,0.0,13.0]:
		_add_box(court,"Court line",Vector3(0,0.25,z),Vector3(16,0.02,0.10),materials.white,false)
	for i in range(48):
		var a: float = float(i)*TAU/48.0
		var b: float = float(i+1)*TAU/48.0
		_barangay_rod(court,Vector3(cos(a)*1.8,0.26,sin(a)*1.8),Vector3(cos(b)*1.8,0.26,sin(b)*1.8),0.07,materials.white)
	for side in [-1.0,1.0]:
		var z: float = float(side)*12.0
		_add_box(court,"Hoop post",Vector3(0,1.8,z),Vector3(0.15,3.6,0.15),steel,true)
		_add_box(court,"Backboard",Vector3(0,3.55,z-float(side)*0.5),Vector3(1.8,1.05,0.12),materials.white,false)
		var hoop := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.22
		ring.outer_radius = 0.25
		hoop.mesh = ring
		hoop.material_override = materials.red
		hoop.position = Vector3(0,3.05,z-float(side)*0.85)
		court.add_child(hoop)
	for z in [-12.0,12.0]:
		for x in [-9.5,9.5]:
			_add_box(court,"Roof column",Vector3(x,3.3,z),Vector3(0.22,6.6,0.22),steel,true)
	_barangay_gable(court,Vector3(0,6.6,0),20,29,blue,blue)
	_add_box(court,"Spectator bench",Vector3(8.7,0.5,0),Vector3(0.55,0.2,9),materials.wood,true)
	_landmark_label(court,"KAWING BASKETBALL COURT",Vector3(0,5.7,14.7))
	if _import_furniture_visual(court, "res://assets/environment/ping_pong.glb", Vector3(2.20537186e-06,1.39990729e-07,0.0586287826), 1.3, Vector3(6.0,0.24,8.0), 0.0):
		var ping_body := StaticBody3D.new()
		court.add_child(ping_body)
		ping_body.position = Vector3(6.0,0.76,8.0)
		var ping_shape := CollisionShape3D.new()
		var ping_box := BoxShape3D.new()
		ping_box.size = Vector3(1.95,1.04,2.71)
		ping_shape.shape = ping_box
		ping_body.add_child(ping_shape)
	var hall := Node3D.new()
	hall.position = Vector3(34,-0.34,68)
	area.add_child(hall)
	_barangay_house(hall,Vector3.ZERO,Color("#e1d3ac"),0,0.0)
	_add_box(hall,"Hall sign",Vector3(0,2.65,3.2),Vector3(7.5,0.65,0.14),blue,false)
	_landmark_label(hall,"BARANGAY KAWING HALL",Vector3(0,2.65,3.29))
	_add_box(hall,"Flag pole",Vector3(5.5,2.8,3.5),Vector3(0.10,5.6,0.10),steel,true)
	_add_box(hall,"Flag blue",Vector3(6.3,5.25,3.5),Vector3(1.5,0.45,0.035),blue,false)
	_add_box(hall,"Flag red",Vector3(6.3,4.80,3.5),Vector3(1.5,0.45,0.035),materials.red,false)
	var flag := MeshInstance3D.new()
	var triangle := SurfaceTool.new()
	triangle.begin(Mesh.PRIMITIVE_TRIANGLES)
	triangle.add_vertex(Vector3(5.55,4.575,3.53))
	triangle.add_vertex(Vector3(5.55,5.475,3.53))
	triangle.add_vertex(Vector3(6.35,5.025,3.53))
	triangle.generate_normals()
	flag.mesh = triangle.commit()
	var flag_white := _mat(Color.WHITE)
	flag_white.cull_mode = BaseMaterial3D.CULL_DISABLED
	flag.material_override = flag_white
	hall.add_child(flag)
	_add_box(hall,"Flag sun",Vector3(5.80,5.025,3.56),Vector3(0.15,0.15,0.025),_mat(Color.GOLD),false)
	for x in [-34.0,34.0]:
		_add_box(area,"Landmark path",Vector3(x,-0.24,84),Vector3(2.2,0.22,10),cement,true)
	for x in [-54.0,54.0]:
		var shed := Node3D.new()
		shed.position = Vector3(x,-0.34,-17.8)
		area.add_child(shed)
		_add_box(shed,"Shelter floor",Vector3(0,0.12,0),Vector3(4,0.24,2.5),cement,true)
		_add_box(shed,"Shelter back",Vector3(0,1.2,1.1),Vector3(4,2.4,0.15),cream,true)
		for p in [-1.8,1.8]:
			_add_box(shed,"Shelter post",Vector3(p,1.4,-1),Vector3(0.15,2.8,0.15),steel,true)
		_add_box(shed,"Shelter roof",Vector3(0,2.85,0),Vector3(4.5,0.18,3),blue,false)
		_add_box(shed,"Shelter bench",Vector3(0,0.55,0.7),Vector3(3.5,0.2,0.65),materials.wood,true)
		_landmark_label(shed,"WAITING SHED",Vector3(0,2.55,-1.55))
	for x in [-36.0,-12.0,12.0,36.0]:
		for side in [-1.0,1.0]:
			_add_box(area,"Residential fence",Vector3(x+float(side)*3.4,0.25,-34.7),Vector3(4.0,1.18,0.15),cement,true)
	for i in range(6):
		var animal := Node3D.new()
		area.add_child(animal)
		var origin := Vector3(-48.0+float(i)*18.0,-0.34,49)
		animal.set_meta("origin",origin)
		animal.position = origin
		var dog: bool = i%3 == 0
		var coat := _mat(Color("#a7794e") if dog else Color("#eee4ce"))
		var h: float = 0.48 if dog else 0.24
		_add_box(animal,"Body",Vector3(0,h,0),Vector3(h*0.8,h*0.7,h*1.6),coat,false)
		_add_box(animal,"Head",Vector3(0,h*1.35,h*0.8),Vector3(h*0.65,h*0.65,h*0.65),coat,false)
		for leg in range(4 if dog else 2):
			_add_box(animal,"Leg",Vector3((float(leg%2)-0.5)*h*0.55,h*0.25,(float(leg/2)-0.5)*h*0.7),Vector3(0.06,h*0.5,0.06),coat,false)
		landmark_animals.append(animal)
	# Convert two existing car bodies into longer jeepney-style silhouettes.
	for index in [0,3]:
		var jeep: Node3D = ambient_vehicles[index]
		jeep.scale.z = 1.35
		_add_box(jeep,"Jeepney passenger cabin",Vector3(0,1.02,-0.55),Vector3(1.5,0.75,1.8),blue,false)
		for side in [-1.0,1.0]:
			for j in range(3):
				_add_box(jeep,"Passenger window",Vector3(float(side)*0.76,1.12,-1.1+float(j)*0.55),Vector3(0.04,0.42,0.42),steel,false)
		_add_box(jeep,"Jeepney roof",Vector3(0,1.48,-0.55),Vector3(1.65,0.13,2.0),cement,false)

func _update_landmarks(delta: float) -> void:
	landmark_clock += delta
	for i in range(landmark_animals.size()):
		var animal: Node3D = landmark_animals[i]
		var origin: Vector3 = animal.get_meta("origin")
		var a: float = landmark_clock*0.25+float(i)*1.7
		animal.position = origin+Vector3(cos(a)*2.0,0,sin(a)*2.0)
		animal.rotation.y = -a
		animal.visible = weather < 2

# V30: product visuals; display roots retain the existing aiming and stock metadata.
# Product texture materials are shared between all shelf copies.
var product_photo_materials: Dictionary = {}

func _product_photo_material(product_name: String) -> StandardMaterial3D:
	if product_photo_materials.has(product_name):
		return product_photo_materials[product_name] as StandardMaterial3D
	var specs: Dictionary = {
		"detergent": ["detergent", Rect2(0.1722595, 0.1029083, 0.6554810, 0.7964206)],
		"shampoo": ["shampoo", Rect2(0.0457256, 0.2720403, 0.8886680, 0.4937028)],
		"corned beef": ["corn beef", Rect2(0.1400000, 0.1444444, 0.7500000, 0.7600000)],
		"milk": ["milk", Rect2(0.2354260, 0.1989130, 0.4887892, 0.6076087)],
		"chocnut": ["chocnut", Rect2(0.1407942, 0.2635379, 0.7057762, 0.4657040)],
		"nilo": ["milo", Rect2(0.1612200, 0.0873563, 0.6732026, 0.8275862)],
		"coffee sachet": ["coffee sachet", Rect2(0.1744966, 0.0648770, 0.6442953, 0.8612975)],
		"pancit canton": ["pancit canton", Rect2(0.0671506, 0.0718232, 0.8838475, 0.8397790)],
		"piattos": ["piattos", Rect2(0.1755556, 0.0444444, 0.6488889, 0.9133333)],
		"regular rice 1kg": ["regular rice", Rect2(0.22, 0.06, 0.60, 0.88)],
		"premium rice 1kg": ["premum rice", Rect2(0.23, 0.08, 0.54, 0.84)],
		"glutinous rice 1kg": ["glutunous rice", Rect2(0.20, 0.12, 0.67, 0.72)],
		"toothpaste": ["toothpaste", Rect2(0.10, 0.39, 0.81, 0.22)],
		"dishwashing liquid": ["dishwasing", Rect2(0.02, 0.15, 0.96, 0.73)],
		"bath soap": ["soap", Rect2(0.35, 0.12, 0.30, 0.76)],
		"meatloaf": ["meat loaf", Rect2(0.30, 0.15, 0.42, 0.69)],
		"tuna": ["tuna", Rect2(0.30, 0.17, 0.40, 0.66)],
		"ice cream": ["ice cream", Rect2(0.29, 0.06, 0.42, 0.88)],
		"ice candy": ["ice candy", Rect2(0.17, 0.14, 0.70, 0.81)],
		"crackers": ["rebisco crakers", Rect2(0.08, 0.02, 0.84, 0.96)],
		"bread roll": ["breadroll", Rect2(0.02, 0.06, 0.96, 0.88)],
		"biscuits": ["skyflakes", Rect2(0.28, 0.08, 0.44, 0.84)],
		"yogurt drink": ["yogurt", Rect2(0.36, 0.02, 0.36, 0.94)],
		"cold juice": ["zesto", Rect2(0.24, 0.09, 0.51, 0.85)],
	}
	if not specs.has(product_name):
		return null
	var spec: Array = specs[product_name]
	var base_path: String = "res://assets/products/textures/" + str(spec[0])
	var path: String = base_path + ".jpg"
	if not FileAccess.file_exists(path):
		path = base_path + ".jpeg"
	var tex: Texture2D
	var image := Image.new()
	var bytes := FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()
	if bytes.size() > 2 and bytes[0] == 255 and bytes[1] == 216 and image.load_jpg_from_buffer(bytes) == OK:
		tex = ImageTexture.create_from_image(image)
	elif ResourceLoader.exists(path.get_basename() + ".png"):
		tex = load(path.get_basename() + ".png") as Texture2D
	if tex == null:
		product_photo_materials[product_name] = null
		return null
	var region: Rect2 = spec[1]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3(region.size.x, region.size.y, 1.0)
	mat.uv1_offset = Vector3(region.position.x, region.position.y, 0.0)
	mat.roughness = 0.85
	product_photo_materials[product_name] = mat
	return mat

func _add_product_photo(piece: MeshInstance3D, mat: StandardMaterial3D, width: float, height: float, depth: float) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	for side in [-1.0, 1.0]:
		var face := MeshInstance3D.new()
		face.mesh = quad
		face.material_override = mat
		face.position.z = depth * float(side)
		face.rotation.y = PI if side < 0.0 else 0.0
		piece.add_child(face)

func _packaged_product(index: int, size: Vector3, small_packet: bool = false) -> MeshInstance3D:
	var item_name: String = str(products[index]["name"])
	var n := item_name.to_lower()
	var piece := MeshInstance3D.new()
	var tint := Color("e8b842")
	var brand := "KAWING"
	var soda_models: Dictionary = {
		"coca-cola": "coca_cola_bottle.glb",
		"royal": "royal.glb",
		"mountain dew 1.5l": "mountain_dew_1.5l.glb",
		"mug root beer": "mug_root_beer_can.glb",
		"sprite": "sprite_lemongrab_zest_soda_bottle.glb",
		"egg": "egg.glb",
		"egg tray (30)": "egg tray.glb"
	}
	if not small_packet and soda_models.has(n):
		if _fit_soda_model(piece, "res://assets/products/" + str(soda_models[n]), size):
			piece.set_meta("product_index", index)
			return piece
	var shape := "packet"
	if not small_packet:
		if soda_models.has(n) or "water" in n or "cola" in n or "coke" in n or "soda" in n or "beer" in n or "juice" in n or "drink" in n or "liquid" in n:
			shape = "bottle"
			tint = Color("61372c")
			if "water" in n: tint = Color("a8d9ef")
			elif "orange" in n or "juice" in n: tint = Color("ed8d25")
			elif "lemon" in n: tint = Color("8ac66b")
			elif "yogurt" in n: tint = Color("eee5d5")
		elif n in ["sardines", "corned beef", "tuna", "meatloaf", "ice cream"]:
			shape = "can"
			tint = Color("ba4238") if n != "ice cream" else Color("e6a6c8")
		elif n == "egg":
			shape = "egg"
			tint = Color("e9c8a0")
		elif "rice" in n or "bread" in n:
			shape = "sack"
			tint = Color("e5d7b7")
	if n == "corned beef":
		shape = "can"
		tint = Color("e7bd45")
	if "coffee" in n: tint = Color("75442c")
	elif "pancit" in n: tint = Color("d9a32e")
	elif "shampoo" in n or "detergent" in n: tint = Color("398dba")
	elif "chocnut" in n: tint = Color("b96a37")
	elif "ice candy" in n: tint = Color("df7d9f")
	var photo := _product_photo_material(n)
	if n == "sardines":
		var source_size := Vector3(2.050532, 3.257603, 2.050532)
		var factor: float = minf(size.x / source_size.x, minf(size.y / source_size.y, size.z / source_size.z))
		if _fit_building_asset(piece, "res://assets/products/sardines.glb", Vector3(0, 1.656445, 0), source_size, source_size * factor, Vector3(0, -size.y * 0.5 + source_size.y * factor * 0.5, 0), 0.0):
			piece.set_meta("product_index", index)
			return piece
	if photo != null and n not in ["corned beef","tuna","meatloaf"]:
		var ratio: float = photo.albedo_texture.get_width() * photo.uv1_scale.x / (photo.albedo_texture.get_height() * photo.uv1_scale.y)
		var h: float = minf(size.y, size.x / ratio)
		var w: float = h * ratio
		var depth: float = minf(size.z, h * (0.40 if "rice" in n or n == "bread roll" else (0.30 if n in ["piattos", "pancit canton", "chocnut"] else 0.20)))
		var packet := BoxMesh.new()
		packet.size = Vector3(w, h, depth)
		piece.mesh = packet
		piece.material_override = _mat(tint)
		_add_product_photo(piece, photo, w, h, depth * 0.5 + 0.0005)
		piece.set_meta("product_index", index)
		return piece
	if not small_packet and ("water" in n or "cola" in n or "coke" in n or "soda" in n or "root beer" in n):
		var imported := false
		if "water" in n:
			imported = _import_furniture_visual(piece, "res://assets/products/water_bottle.glb", Vector3(0,0.0660360008,0), minf(size.y/9.947, minf(size.x,size.z)/3.686), Vector3(0,-size.y*0.5,0), 0.0)
		else:
			imported = _import_furniture_visual(piece, "res://assets/products/soda.glb", Vector3(4.91738319e-07,-1.41471601,4.91738319e-07), minf(size.y/2.568, minf(size.x,size.z)/0.952), Vector3(0,-size.y*0.5,0), 0.0)
		if imported:
			piece.set_meta("product_index",index)
			return piece
	var label_y := 0.0
	var label_z := size.z * 0.51
	if shape == "bottle" or shape == "can":
		var radius: float = minf(size.x,size.z)*0.43
		var cylinder := CylinderMesh.new()
		cylinder.radial_segments = 12
		cylinder.rings = 1
		cylinder.top_radius = radius
		cylinder.bottom_radius = radius
		cylinder.height = size.y * (0.72 if shape == "bottle" else 0.75)
		piece.mesh = cylinder
		label_z = radius + 0.004
		if shape == "bottle":
			_pack_cylinder(piece, Vector3(0,size.y*0.39,0),radius*0.48,radius,size.y*0.13,tint)
			_pack_cylinder(piece, Vector3(0,size.y*0.49,0),radius*0.48,radius*0.48,size.y*0.09,Color("c83e35"))
		else:
			for y in [-0.38,0.38]:
				_pack_cylinder(piece,Vector3(0,size.y*float(y),0),radius*1.04,radius*1.04,size.y*0.045,Color("bfc4c6"))
	elif shape == "egg" or shape == "sack":
		var sphere := SphereMesh.new()
		sphere.radial_segments = 12
		sphere.rings = 6
		sphere.radius = 0.5
		sphere.height = 1.0
		piece.mesh = sphere
		piece.scale = size
	else:
		var mesh := BoxMesh.new()
		mesh.size = size
		piece.mesh = mesh
	piece.material_override = _mat(tint)
	piece.set_meta("product_index",index)
	if photo != null and n in ["corned beef","tuna","meatloaf"]:
		_add_product_photo(piece, photo, minf(size.x,size.z)*0.78, size.y*0.72, label_z)
		return piece
	if shape != "egg" and shape != "sack" and size.x >= 0.18:
		var label := Label3D.new()
		label.text = brand + "\n" + item_name.left(18)
		label.font_size = 24
		label.pixel_size = size.x / 280.0
		label.modulate = Color.WHITE
		label.outline_size = 4
		label.position = Vector3(0,label_y,label_z)
		piece.add_child(label)
		var back := label.duplicate() as Label3D
		back.position.z = -label_z
		back.rotation.y = PI
		piece.add_child(back)
	return piece

func _pack_cylinder(parent: Node3D, pos: Vector3, top: float, bottom: float, height: float, tint: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 1
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	part.mesh = mesh
	part.material_override = _mat(tint)
	part.position = pos
	parent.add_child(part)


func _surface_texture(base: Color, kind: int) -> StandardMaterial3D:
	var img := Image.create(128,128,false,Image.FORMAT_RGB8)
	for y in range(128):
		for x in range(128):
			var noise := float((x * 17 + y * 31 + x * y * 3) % 23) / 230.0 - 0.05
			var shade := 1.0 + noise
			if kind == 1:
				shade += 0.10 * sin(float(y) * TAU / 16.0 + 0.7 * sin(float(x) * TAU / 128.0))
			elif kind == 2:
				shade += 0.18 * cos(float(x) * TAU / 16.0)
			img.set_pixel(x,y,Color(base.r * shade,base.g * shade,base.b * shade))
	img.generate_mipmaps()
	var mat := _mat(Color.WHITE)
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(1.0,1.0,1.0)
	return mat

func _tile_material() -> StandardMaterial3D:
	var img := Image.create(128,128,false,Image.FORMAT_RGB8)
	for y in range(128):
		for x in range(128):
			var dx := absf(float(x) - 63.5)
			var dy := absf(float(y) - 63.5)
			var d := dx + dy
			var c := Color("#e4d7b8")
			if x < 2 or y < 2 or x > 125 or y > 125:
				c = Color("#a99d88")
			elif absf(d - 47.0) < 3.0:
				c = Color("#668475")
			elif d < 15.0:
				c = Color("#b47c51")
			elif dx > 48.0 and dy > 48.0:
				c = Color("#668475")
			var grain := float((x * 13 + y * 17 + x * y) % 19) / 900.0
			img.set_pixel(x,y,c.lightened(grain))
	img.generate_mipmaps()
	var mat := _mat(Color.WHITE)
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(1.7,1.7,1.7)
	return mat

func _decor_label(parent: Node3D, words: String, pos: Vector3, angle: float, pixel: float, tint: Color) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.font_size = 48
	label.pixel_size = pixel
	label.modulate = tint
	label.outline_size = 0
	label.position = pos
	label.rotation.y = angle
	parent.add_child(label)
	return label

func _build_store_decor() -> void:
	var root := Node3D.new()
	root.name = "StoreDecor"
	add_child(root)
	_add_box(root,"Green wall accent",Vector3(-4.68,0.35,-1.75),Vector3(0.025,0.7,9.5),materials.sage,false)
	_add_box(root,"Green wall accent rear",Vector3(-4.68,0.35,5.75),Vector3(0.025,0.7,1.5),materials.sage,false)
	for z in [-4.5,0.0,4.5]:
		_add_box(root,"Ceiling beam",Vector3(0,3.48,z),Vector3(9.4,0.20,0.20),materials.darkwood,false)
	for z in [-3.0,2.0]:
		_add_box(root,"Light housing",Vector3(0,3.42,z),Vector3(1.55,0.13,0.23),materials.white,false)
		var tube := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.42,0.07,0.12)
		tube.mesh = mesh
		tube.position = Vector3(0,3.32,z)
		var mat := _mat(Color(0.92,0.91,0.85))
		mat.emission_enabled = true
		mat.emission = Color(1.0,0.94,0.82)
		mat.emission_energy_multiplier = 0.8
		tube.material_override = mat
		root.add_child(tube)
		decor_tubes.append(tube)
	# Ceiling fan, above the walking area, without collision.
	_add_box(root,"Fan stem",Vector3(0,3.32,-0.5),Vector3(0.09,0.44,0.09),materials.black,false)
	decor_fan = Node3D.new()
	decor_fan.position = Vector3(0,3.06,-0.5)
	root.add_child(decor_fan)
	_add_box(decor_fan,"Fan hub",Vector3.ZERO,Vector3(0.28,0.15,0.28),materials.black,false)
	for i in range(3):
		var blade := Node3D.new()
		blade.rotation.y = float(i)*TAU/3.0
		decor_fan.add_child(blade)
		_add_box(blade,"Blade",Vector3(0.48,0,0),Vector3(0.85,0.045,0.19),materials.wood,false)
	# Keep the fixed stem and independently rotating procedural blades.
	# Wall details use the fixed left wall, not the expandable right wall.
	_wall_calendar(root, "calendar_month.png", Vector3(-4.63,2.85,2.5), Vector2(0.85,1.2))
	_wall_calendar(root, "calendar_year.png", Vector3(-4.63,2.25,-0.9), Vector2(1.3,1.7))
	if _import_furniture_visual(root,"res://assets/equipment/wall_clock.glb",Vector3.ZERO,1.0,Vector3(-4.60,2.85,1.0),PI/2):
		imported_clock = root.get_child(root.get_child_count()-1) as Node3D
	else:
		_add_box(root,"Clock frame",Vector3(-4.67,2.85,1.0),Vector3(0.06,0.36,0.66),materials.darkwood,false)
	if _import_furniture_visual(root,"res://assets/equipment/cash_register.glb",Vector3.ZERO,1.0,Vector3(-2.15,0.91,-5.45),0.0):
		for register_part in ["Cash Register","Register Screen"]:
			var old_register := get_node_or_null(register_part)
			if old_register != null:
				_hide_furniture_meshes(old_register)
	_import_furniture_visual(root,"res://assets/equipment/weighing_scale.glb",Vector3.ZERO,1.0,Vector3(-3.0,0.91,-5.4),0.0)
	for z in [-0.9,1.7]:
		_add_box(root,"Outlet plate",Vector3(-4.67,0.65,z),Vector3(0.035,0.14,0.20),materials.white,false)
		for offset in [-0.045,0.045]:
			_add_box(root,"Outlet slot",Vector3(-4.645,0.65,z+offset),Vector3(0.015,0.05,0.018),materials.black,false)
	# Raised gable over the existing customer canopy, facing the road (-Z).
	var green := _mat(Color("#168779"))
	var orange := _mat(Color("#f49a43"))
	var red := _mat(Color("#e84648"))
	var white := _mat(Color("#f5f4ed"))
	var pitch := atan(1.15 / 7.0)
	for side in [-1.0, 1.0]:
		var slope := Node3D.new()
		slope.position = Vector3(float(side)*3.5,3.68,-9.1)
		slope.rotation.z = -float(side)*pitch
		root.add_child(slope)
		_add_box(slope,"Customer pitched roof",Vector3.ZERO,Vector3(7.0/cos(pitch)+0.06,0.12,5.5),materials.roof,false)
		_add_box(slope,"White fascia",Vector3(0,-0.12,-2.78),Vector3(7.0/cos(pitch),0.55,0.10),white,false)
		_add_box(slope,"Orange fascia",Vector3(0,0.05,-2.85),Vector3(7.0/cos(pitch),0.10,0.04),orange,false)
		_add_box(slope,"Green fascia",Vector3(0,-0.12,-2.85),Vector3(7.0/cos(pitch),0.20,0.04),green,false)
		_add_box(slope,"Red fascia",Vector3(0,-0.30,-2.85),Vector3(7.0/cos(pitch),0.10,0.04),red,false)
	# Square logo in front of the gable peak; no collision in customer path.
	_add_box(root,"Logo mount",Vector3(0,3.85,-11.82),Vector3(0.18,1.45,0.18),materials.darkwood,false)
	_add_box(root,"Square white sign frame",Vector3(0,4.35,-12.0),Vector3(1.92,1.92,0.18),white,false)
	if ResourceLoader.exists(LOGO_PATH):
		var sign_mesh := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(1.78, 1.78)
		sign_mesh.mesh = quad
		var logo_mat := StandardMaterial3D.new()
		logo_mat.albedo_texture = load(LOGO_PATH) as Texture2D
		logo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sign_mesh.material_override = logo_mat
		sign_mesh.position = Vector3(0, 4.35, -12.12)
		sign_mesh.rotation.y = PI
		root.add_child(sign_mesh)
	else:
		_add_box(root,"Green sign face",Vector3(0,4.35,-12.11),Vector3(1.78,1.78,0.05),green,false)
		_add_box(root,"White logo field",Vector3(0,4.35,-12.15),Vector3(1.35,1.53,0.035),white,false)
		_decor_label(root,"7",Vector3(0,4.35,-12.19),PI,0.035,Color("#e84648"))
		_add_box(root,"Orange seven top",Vector3(0.20,4.88,-12.22),Vector3(0.66,0.20,0.025),orange,false)
		_add_box(root,"Logo text backing",Vector3(0,4.30,-12.24),Vector3(1.26,0.30,0.025),white,false)
		_decor_label(root,"EVELYN",Vector3(0,4.30,-12.27),PI,0.0062,Color("#168779"))
	_add_box(root,"Calculator",Vector3(-1.72,0.94,-5.4),Vector3(0.23,0.05,0.31),materials.black,false)
	for row in range(3):
		for col in range(3):
			_add_box(root,"Calculator key",Vector3(-1.79+float(col)*0.07,0.972,-5.4+float(row)*0.055),Vector3(0.045,0.012,0.04),materials.white,false)

func _update_store_decor(delta: float) -> void:
	var active := store_open and not power_cut
	if is_instance_valid(decor_fan) and active:
		decor_fan.rotate_y(delta * 7.0)
	for tube in decor_tubes:
		var mat := tube.material_override as StandardMaterial3D
		mat.emission_enabled = active
	if is_instance_valid(imported_clock):
		for hand in imported_clock.find_children("*hand*", "Node3D", true, false):
			var hand_name := str(hand.name).to_lower()
			if "second" in hand_name:
				hand.visible = false
			elif "hour" in hand_name:
				hand.rotation.z = -TAU * float(int(minute_of_day)) / 720.0
			elif "minute" in hand_name:
				hand.rotation.z = -TAU * float(int(minute_of_day)) / 60.0


# V33: shared interface theme and phone launcher.
var mart_ui_theme: Theme

func _mart_style(bg: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style

func _mart_theme() -> Theme:
	if mart_ui_theme != null:
		return mart_ui_theme
	mart_ui_theme = Theme.new()
	var ui_font := SystemFont.new()
	ui_font.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "Arial"])
	mart_ui_theme.default_font = ui_font
	mart_ui_theme.default_font_size = 15
	mart_ui_theme.set_stylebox("panel", "PanelContainer", _mart_style(Color("182923"), Color("397456"), 12))
	mart_ui_theme.set_stylebox("normal", "Button", _mart_style(Color("28533e"), Color("437b58"), 8))
	mart_ui_theme.set_stylebox("hover", "Button", _mart_style(Color("386d50"), Color("ffad55"), 8))
	mart_ui_theme.set_stylebox("pressed", "Button", _mart_style(Color("944b32"), Color("ffad55"), 8))
	mart_ui_theme.set_color("font_color", "Label", Color("f4f1e8"))
	mart_ui_theme.set_color("font_color", "Button", Color("ffffff"))
	mart_ui_theme.set_constant("separation", "VBoxContainer", 6)
	mart_ui_theme.set_stylebox("disabled", "Button", _mart_style(Color("1f2d28"), Color("2e3f38"), 8))
	mart_ui_theme.set_color("font_disabled_color", "Button", Color(0.58, 0.64, 0.61))
	mart_ui_theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for control_type in ["OptionButton", "MenuButton"]:
		mart_ui_theme.set_stylebox("normal", control_type, _mart_style(Color("28533e"), Color("437b58"), 8))
		mart_ui_theme.set_stylebox("hover", control_type, _mart_style(Color("386d50"), Color("ffad55"), 8))
		mart_ui_theme.set_stylebox("pressed", control_type, _mart_style(Color("944b32"), Color("ffad55"), 8))
		mart_ui_theme.set_stylebox("disabled", control_type, _mart_style(Color("1f2d28"), Color("2e3f38"), 8))
		mart_ui_theme.set_stylebox("focus", control_type, StyleBoxEmpty.new())
		mart_ui_theme.set_color("font_color", control_type, Color("ffffff"))
	mart_ui_theme.set_stylebox("normal", "LineEdit", _mart_style(Color("0f1a16"), Color("397456"), 8))
	mart_ui_theme.set_stylebox("focus", "LineEdit", _mart_style(Color("0f1a16"), Color("ffad55"), 8))
	mart_ui_theme.set_color("font_color", "LineEdit", Color("f4f1e8"))
	mart_ui_theme.set_color("font_placeholder_color", "LineEdit", Color(0.6, 0.66, 0.63))
	mart_ui_theme.set_color("caret_color", "LineEdit", Color("ffad55"))
	mart_ui_theme.set_stylebox("panel", "PopupMenu", _mart_style(Color("182923"), Color("397456"), 8))
	mart_ui_theme.set_stylebox("hover", "PopupMenu", _mart_style(Color("386d50"), Color("386d50"), 6))
	mart_ui_theme.set_color("font_color", "PopupMenu", Color("f4f1e8"))
	for bar_type in ["VScrollBar", "HScrollBar"]:
		var track := _mart_style(Color("101c17"), Color("101c17"), 6)
		track.content_margin_left = 3.0
		track.content_margin_right = 3.0
		mart_ui_theme.set_stylebox("scroll", bar_type, track)
		mart_ui_theme.set_stylebox("grabber", bar_type, _mart_style(Color("437b58"), Color("437b58"), 6))
		mart_ui_theme.set_stylebox("grabber_highlight", bar_type, _mart_style(Color("ffad55"), Color("ffad55"), 6))
		mart_ui_theme.set_stylebox("grabber_pressed", bar_type, _mart_style(Color("e08a30"), Color("e08a30"), 6))
	return mart_ui_theme

func _mart_phone_home() -> void:
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_add_brand_logo(col, 76.0)
	var heading := Label.new()
	heading.text = "7-EVELYN"
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", Color("ffad55"))
	col.add_child(heading)
	var status := Label.new()
	status.text = "Barangay Kawing"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(status)
	var balance_card := PanelContainer.new()
	col.add_child(balance_card)
	phone_balance = Label.new()
	phone_balance.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phone_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	balance_card.add_child(phone_balance)
	var grid := GridContainer.new()
	grid.columns = 3
	col.add_child(grid)
	_mart_app(grid, "Supplier", func(): _close_phone(true); _open_supplier())
	_mart_app(grid, "Wallet", _phone_wallet)
	_mart_app(grid, "Furniture", _furniture_shop)
	_mart_app(grid, "Reports", _show_business_phone)
	_mart_app(grid, "Employees", _show_employees)
	_mart_app(grid, "Utang", _phone_debts)
	_mart_app(grid, "Inventory", _show_demand_report)
	_mart_app(grid, "Progress", _show_progress)
	_mart_app(grid, "Bills", _phone_bills)
	var alerts := _phone_alert_count()
	_menu_button(col, "Notifications (%d)" % alerts if alerts > 0 else "Notifications", _phone_notifications)
	if not store_open:
		_menu_button(col, "Skip to next morning", func(): _close_phone(); _admin_skip_day())
	_menu_button(col, "Close phone [Tab]", _close_phone)

func _mart_app(grid: GridContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 76)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_font_size_override("font_size", 14)
	var colors := ["b66c30", "246db0", "80553d", "7656a2", "327d86", "a94e46", "9b7933", "8b7434", "a94e46"]
	var symbols := ["▣", "₱", "▤", "▥", "●", "▧", "□", "★", "!"]
	var idx := grid.get_child_count()
	button.text = symbols[idx] + "\n" + caption.replace(" / ", "/")
	button.add_theme_stylebox_override("normal", _mart_style(Color(colors[idx]), Color("e2d6bd"), 12))
	button.add_theme_stylebox_override("hover", _mart_style(Color(colors[idx]).lightened(0.18), Color("ffad55"), 12))
	button.add_theme_stylebox_override("pressed", _mart_style(Color(colors[idx]).darkened(0.22), Color("ffad55"), 12))
	button.tooltip_text = caption
	grid.add_child(button)
	button.pressed.connect(action)


var phone_frame: PanelContainer
var phone_clock: Label
var phone_viewport_size := Vector2.ZERO
var phone_slide: Tween
var phone_balance: Label

func _phone_screen() -> VBoxContainer:
	var frame := PanelContainer.new()
	phone_frame = frame
	frame.theme = _mart_theme()
	var shell := _mart_style(Color("111719"), Color("68736e"), 24)
	shell.set_border_width_all(4)
	shell.shadow_size = 16
	shell.shadow_color = Color(0, 0, 0, 0.5)
	shell.shadow_offset = Vector2(0, 4)
	frame.add_theme_stylebox_override("panel", shell)
	phone_layer.add_child(frame)
	var viewport_size := get_viewport().get_visible_rect().size
	phone_balance = null
	phone_viewport_size = viewport_size
	var height := minf(620.0, viewport_size.y - 24.0)
	frame.size = Vector2(350, height)
	frame.position = Vector2(viewport_size.x - 366.0, viewport_size.y + 20.0)
	var layout := VBoxContainer.new()
	frame.add_child(layout)
	var status_bar := HBoxContainer.new()
	layout.add_child(status_bar)
	for bar_text in ["5G", "● ━━━━━ ●", "100%"]:
		var bar_label := Label.new()
		bar_label.text = bar_text
		bar_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if bar_text == "5G" else (HORIZONTAL_ALIGNMENT_RIGHT if bar_text == "100%" else HORIZONTAL_ALIGNMENT_CENTER)
		bar_label.add_theme_font_size_override("font_size", 12)
		bar_label.add_theme_color_override("font_color", Color(0.7, 0.76, 0.73))
		status_bar.add_child(bar_label)
	phone_clock = Label.new()
	phone_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phone_clock.add_theme_font_size_override("font_size", 24)
	layout.add_child(phone_clock)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 80)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var nav := HBoxContainer.new()
	layout.add_child(nav)
	for caption in ["⌂ Home", "Close [Tab]"]:
		var button := Button.new()
		button.text = caption
		button.custom_minimum_size = Vector2(0, 40)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav.add_child(button)
		if caption.begins_with("Close"):
			button.add_theme_stylebox_override("normal", _mart_style(Color("843e38"), Color("c06a5f"), 8))
			button.add_theme_stylebox_override("hover", _mart_style(Color("a64b43"), Color("ffad55"), 8))
			button.pressed.connect(_close_phone)
		else:
			button.pressed.connect(func(): _close_phone(true); _open_phone())
	_resize_phone()
	var target_y := frame.position.y
	frame.position.y = viewport_size.y + 20.0
	phone_slide = create_tween()
	phone_slide.tween_property(frame, "position:y", target_y, 0.23).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return content

func _resize_phone() -> void:
	if not is_instance_valid(phone_frame):
		return
	if phone_slide != null and phone_slide.is_valid():
		phone_slide.kill()
	phone_viewport_size = get_viewport().get_visible_rect().size
	var factor := clampf(minf((phone_viewport_size.y - 24.0) / 620.0, (phone_viewport_size.x - 24.0) / 350.0), 0.25, 1.0)
	phone_frame.scale = Vector2.ONE * factor
	phone_frame.size = Vector2(350, 620)
	phone_frame.position = phone_viewport_size - Vector2(350, 620) * factor - Vector2(12, 12)

func _phone_wallet() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_phone_heading(col, "GCash Wallet")
	_phone_card(col, "Available balance", "₱%.2f" % gcash, Color("246db0"))
	_phone_heading(col, "Recent transactions")
	if wallet_history.is_empty():
		_phone_card(col, "No transactions yet", "Payments will appear here.")
	for i in range(wallet_history.size()-1, maxi(-1, wallet_history.size()-13), -1):
		_phone_card(col, "Transaction", str(wallet_history[i]))


func _phone_debts() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_build_utang_ledger(col)

func _utang_label(parent: Control, value: String, font_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _build_utang_ledger(col: VBoxContainer) -> void:
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", _mart_style(Color("fff5db"), Color("b99b6c"), 12))
	col.add_child(paper)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	paper.add_child(body)
	_utang_label(body, "LISTA NG UTANG", 25, Color("234638"))
	_utang_label(body, "7-EVELYN  |  Day %d" % day, 15, Color("695640"))
	var total: int = 0
	for customer in debts:
		total += int(debts[customer]["amount"])
	_utang_label(body, "₱%d outstanding" % total, 25, Color("234638"))
	_utang_label(body, "%d unpaid accounts  |  ₱%d collected today" % [debts.size(), daily_repaid], 15, Color("695640"))
	if debts.is_empty():
		_utang_label(body, "Wala pang utang. No outstanding balances.", 18, Color("234638"))
	for customer in debts:
		var debt: Dictionary = debts[customer]
		var overdue: bool = int(debt["due"]) < day
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _mart_style(Color("fffdf4"), Color("d4bd96"), 8))
		body.add_child(card)
		var details := VBoxContainer.new()
		card.add_child(details)
		_utang_label(details, str(customer), 20, Color("233b30"))
		_utang_label(details, "₱%d unpaid" % int(debt["amount"]), 23, Color("9c332a"))
		_utang_label(details, "Since day %d  |  Due day %d" % [debt["since"], debt["due"]], 15, Color("695640"))
		_utang_label(details, "OVERDUE" if overdue else "PENDING", 15, Color("9c332a") if overdue else Color("32664a"))
		var purchases: Array = debt.get("purchases", [])
		for entry in purchases:
			_utang_label(details, str(entry), 15, Color("423b32"))
	_utang_label(body, "Repayments are collected automatically on due days.", 14, Color("695640"))


func _phone_heading(col: VBoxContainer, caption: String) -> void:
	var label := Label.new()
	label.text = caption
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("ffad55"))
	col.add_child(label)

func _phone_card(col: VBoxContainer, caption: String, detail: String, tint: Color = Color("294c40")) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := _mart_style(tint, Color("68736e"), 10)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	col.add_child(panel)
	var content := VBoxContainer.new()
	panel.add_child(content)
	var title := Label.new()
	title.text = caption
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 16)
	content.add_child(title)
	var label := Label.new()
	label.text = detail
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(label)
	return panel

func _phone_bills() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_phone_heading(col, "Electricity bills")
	_phone_card(col, "Amount due", _bill_text(), Color("843e38") if power_cut else Color("294c40"))
	_menu_button(col, "Pay electricity bill", func():
		var amount := ceilf(billed * 100.0) / 100.0
		if amount > 0.0 and cash + gcash >= amount:
			_spend_business_funds(amount)
			power_due = maxf(0.0, power_due - billed)
			billed = 0.0
			power_cut = false
			_refresh_business()
			_update_hud()
			_save_game()
			_phone_bills()
		else:
			_show_message("Insufficient funds or no bill due."))

func _phone_alert_count() -> int:
	var count := 0
	if power_cut or billed > 0.0:
		count += 1
	if furniture_phase == 2:
		count += 1
	for i in range(products.size()):
		if _product_available(i) and int(products[i]["stock"]) + int(reserve.get(i, 0)) < 10:
			count += 1
			break
	return count

func _phone_notifications() -> void:
	_close_phone(true)
	phone_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	phone_layer = CanvasLayer.new()
	phone_layer.layer = 21
	add_child(phone_layer)
	var col := _phone_screen()
	_phone_heading(col, "Notifications")
	_phone_card(col, "Deliveries", "Delivery active" if truck_phase != 0 or furniture_phase != 0 else "No active deliveries")
	_phone_card(col, "Electricity", _bill_text())
	var low := 0
	for i in range(products.size()):
		if _product_available(i) and int(products[i]["stock"]) + int(reserve.get(i, 0)) < 10:
			low += 1
	_phone_card(col, "Inventory alerts", "%d products low in stock" % low)
	_menu_button(col, "View inventory", _show_demand_report)


# V34: Rendering presets; advanced screen-space effects require Forward+.
func _apply_graphics_quality() -> void:
	if not is_instance_valid(sun) or not is_instance_valid(world_env):
		return
	var forward_plus := RenderingServer.get_current_rendering_method() == "forward_plus"
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65.0
	sun.directional_shadow_blend_splits = true
	sun.shadow_blur = 1.3
	world_env.fog_enabled = true
	world_env.fog_density = 0.0015
	world_env.fog_sky_affect = 0.25
	world_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.adjustment_enabled = true
	world_env.adjustment_saturation = 1.06
	world_env.adjustment_contrast = 1.03
	world_env.ssao_enabled = forward_plus
	world_env.ssao_radius = 1.2
	world_env.ssao_intensity = 1.1
	world_env.ssil_enabled = false
	world_env.ssr_enabled = false
	world_env.glow_enabled = false
	get_viewport().msaa_3d = Viewport.MSAA_2X

func _build_cola_fridge(rack: Node3D, kind: int) -> void:
	var width := 1.05 if kind == 3 else 1.9
	var path := "res://assets/equipment/fridge.glb" if kind == 3 else "res://assets/equipment/double_fridge.glb"
	var red := _mat(Color("#cf101e"))
	var black := _mat(Color("#252525"))
	var shell := rack.get_children()
	_add_box(rack,"Back",Vector3(0,1.05,-0.36),Vector3(width,2.1,0.08),materials.white)
	for x in [-width/2+0.045,width/2-0.045]:
		_add_box(rack,"Side",Vector3(x,1.05,0),Vector3(0.09,2.1,0.8),red)
	_add_box(rack,"Base",Vector3(0,0.14,0),Vector3(width,0.28,0.8),black)
	_add_box(rack,"Top",Vector3(0,2.05,0),Vector3(width,0.1,0.8),red)
	var old_parts := rack.get_children()
	if _import_furniture_visual(rack,path,Vector3.ZERO,1.0,Vector3.ZERO,0.0):
		for part in old_parts:
			_hide_furniture_meshes(part)
	var items: Array[Dictionary] = [{"name":"Bottled Water","price":12,"cost":7,"stock":24},{"name":"Cold Juice","price":20,"cost":13,"stock":0},{"name":"Coca-Cola","price":15,"cost":10,"stock":12},{"name":"Royal","price":15,"cost":10,"stock":12},{"name":"Sprite","price":15,"cost":10,"stock":12},{"name":"Mug Root Beer","price":20,"cost":14,"stock":8},{"name":"Mountain Dew 1.5L","price":75,"cost":55,"stock":6},{"name":"Yogurt Drink","price":25,"cost":17,"stock":0}]
	for level in range(3):
		_add_box(rack,"Shelf",Vector3(0,0.34+level*0.47,0),Vector3(width-0.14,0.04,0.65),materials.white,false)
	for i in range(items.size()):
		var index := _ensure_product(items[i])
		var spacing := (width-0.14)/3.0
		var x := (float(i%3)-1.0)*spacing
		var y := 0.49+floorf(float(i)/3.0)*0.47
		_stack_display(rack,Vector3(x,y,0.12),index,0.0,2 if kind == 3 else 3,3,Vector3(0.10 if kind == 3 else 0.15,0.26,0.12))

func _wall_calendar(parent: Node3D, filename: String, pos: Vector3, dimensions: Vector2) -> void:
	var path := "res://assets/textures/" + filename
	var poster := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = dimensions
	poster.mesh = quad
	poster.position = pos
	poster.rotation.y = PI / 2.0
	var mat := StandardMaterial3D.new()
	mat.roughness = 1.0
	if ResourceLoader.exists(path):
		mat.albedo_texture = load(path) as Texture2D
	else:
		mat.albedo_color = Color.WHITE
	poster.material_override = mat
	parent.add_child(poster)

func _fit_building_asset(parent: Node3D, path: String, center: Vector3, source_size: Vector3, target_size: Vector3, offset: Vector3, yaw: float) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var scene := load(path) as PackedScene
	if scene == null:
		return false
	var model := scene.instantiate() as Node3D
	if model == null:
		return false
	var holder := Node3D.new()
	parent.add_child(holder)
	holder.position = offset
	holder.rotation.y = yaw
	holder.scale = target_size / source_size
	holder.add_child(model)
	model.position = -center
	for child in model.find_children("*", "CollisionObject3D", true, false):
		var collider := child as CollisionObject3D
		collider.collision_layer = 0
		collider.collision_mask = 0
	return true

func _import_storage_shelf(rack: Node3D) -> bool:
	var path := "res://assets/furniture/wooden_storage_shelf"
	if not ResourceLoader.exists(path + ".fbx"):
		return false
	var scene := load(path + ".fbx") as PackedScene
	if scene == null:
		return false
	var holder := Node3D.new()
	rack.add_child(holder)
	var model := scene.instantiate() as Node3D
	if model == null:
		holder.queue_free()
		return false
	holder.add_child(model)
	var bounds := AABB()
	var found := false
	var mat := StandardMaterial3D.new()
	for suffix in ["Albedo", "AO", "Metallic", "Normal", "Roughness"]:
		var tex_path: String = path + "_" + str(suffix) + ".webp"
		if not ResourceLoader.exists(tex_path):
			continue
		var tex := load(tex_path) as Texture2D
		match suffix:
			"Albedo": mat.albedo_texture = tex
			"AO":
				mat.ao_enabled = true
				mat.ao_texture = tex
			"Metallic":
				mat.metallic = 1.0
				mat.metallic_texture = tex
			"Normal":
				mat.normal_enabled = true
				mat.normal_texture = tex
			"Roughness":
				mat.roughness = 1.0
				mat.roughness_texture = tex
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := child as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var box := (holder.global_transform.affine_inverse() * mesh_node.global_transform) * mesh_node.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
		if mat.albedo_texture != null:
			mesh_node.material_override = mat
	if not found or minf(bounds.size.x, minf(bounds.size.y, bounds.size.z)) <= 0.0001:
		holder.queue_free()
		return false
	var factor := Vector3(1.8, 2.2, 0.8) / bounds.size
	holder.scale = factor
	holder.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * factor
	for child in model.find_children("*", "CollisionObject3D", true, false):
		var collider := child as CollisionObject3D
		collider.collision_layer = 0
		collider.collision_mask = 0
	return true

# Decorative stockroom shelf; independent of inventory and furniture systems.
func _add_warehouse_display() -> void:
	var display := Node3D.new()
	display.name = "WarehouseShelvingDisplay"
	add_child(display)
	display.position = Vector3(-7.35, 1.1, 9.5)
	if not _fit_building_asset(display, "res://assets/furniture/warehouse_shelving_unit.glb", Vector3(-3.7489204,66.625,3.8220787), Vector3(36.875,133.25,91.75), Vector3(0.65,2.2,1.6), Vector3.ZERO, 0.0):
		display.queue_free()
		return
	var body := StaticBody3D.new()
	display.add_child(body)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.65,2.2,1.6)
	collider.shape = shape
	body.add_child(collider)

	# Decorative cartons: not counted as sellable reserve.
	for level in range(3):
		for slot in range(2):
			var carton_pos := Vector3(0, -0.91 + level * 0.62, -0.55 + slot * 0.38)
			var carton_path := _decor_asset_path("stockroom_boxes_decorations.glb")
			if not _fit_building_asset(display, carton_path, Vector3(0.00000,0.25467,-0.00000), Vector3(0.97554,0.50935,0.72655), Vector3(0.42000,0.21929,0.31280), carton_pos + Vector3(0, 0.10965, 0), 0.0):
				_add_box(display, "Decorative warehouse carton", carton_pos + Vector3(0,0.14,0), Vector3(0.42,0.28,0.32), materials.wood, false)

func _update_customer_bubble() -> void:
	if customers.is_empty() or not customer_ready:
		return

	var npc := customers[0] as Node3D
	var signature := str(current_order)

	if npc.get_meta("bubble_signature", "") == signature:
		return

	npc.set_meta("bubble_signature", signature)

	var old := npc.get_node_or_null("OrderBubble")
	if old != null:
		npc.remove_child(old)
		old.queue_free()

	var holder := Node3D.new()
	holder.name = "OrderBubble"
	npc.add_child(holder)
	var viewport := SubViewport.new()
	viewport.disable_3d = true
	viewport.size = Vector2i(1280, 560)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	holder.add_child(viewport)

	var panel := Panel.new()
	panel.size = Vector2(1280, 560)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.96, 0.89)
	style.set_corner_radius_all(24)
	style.set_border_width_all(4)
	style.border_color = Color(0.25, 0.18, 0.12)
	panel.add_theme_stylebox_override("panel", style)
	viewport.add_child(panel)

	var heading := Label.new()
	heading.text = "Pabili po!"
	heading.position = Vector2(0, 20)
	heading.size = Vector2(1280, 90)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 64)
	heading.add_theme_color_override("font_color", Color.BLACK)
	panel.add_child(heading)

	var row := HBoxContainer.new()
	row.position = Vector2(30, 130)
	row.size = Vector2(1220, 390)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	panel.add_child(row)

	for item in current_order:
		var column := VBoxContainer.new()
		column.custom_minimum_size = Vector2(230, 360)
		row.add_child(column)

		var photo := TextureRect.new()
		photo.custom_minimum_size = Vector2(100, 205)
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		column.add_child(photo)

		var mat := _product_photo_material(
			str(item["name"]).to_lower()
		)

		if mat != null and mat.albedo_texture != null:
			photo.texture = mat.albedo_texture
		else:
			photo.texture = _product_thumbnail(int(item["index"]))

		var label := Label.new()
		label.text = "%s\n%d / %d" % [
			item["name"],
			item["delivered"],
			item["qty"]
		]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 230
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 44)
		label.add_theme_color_override(
			"font_color",
			Color.DARK_GREEN if int(item["delivered"]) >= int(item["qty"]) else Color.BLACK
		)
		column.add_child(label)

	var bubble := Sprite3D.new()
	bubble.texture = viewport.get_texture()
	bubble.position = Vector3(1.65, 2.05, 0) if bool(npc.get_meta("is_lebron", false)) else Vector3(1.45, 1.95, 0)
	bubble.pixel_size = 0.00145
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	holder.add_child(bubble)

func _fit_soda_model(piece: Node3D, path: String, size: Vector3) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var scene := load(path) as PackedScene
	if scene == null:
		return false
	var holder := Node3D.new()
	var model := scene.instantiate() as Node3D
	if model == null:
		holder.free()
		return false
	holder.add_child(model)
	var bounds := AABB()
	var found := false
	for child in holder.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := child as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var local_xform := Transform3D.IDENTITY
		var node: Node3D = mesh_node
		while node != holder:
			local_xform = node.transform * local_xform
			node = node.get_parent() as Node3D
		var box: AABB = local_xform * mesh_node.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if not found:
		holder.free()
		return false
	var factor: float = minf(size.x / maxf(bounds.size.x, 0.001), minf(size.y / maxf(bounds.size.y, 0.001), size.z / maxf(bounds.size.z, 0.001)))
	holder.scale = Vector3.ONE * factor
	holder.position = -bounds.get_center() * factor + Vector3(0, -size.y * 0.5 + bounds.size.y * factor * 0.5, 0)
	for child in holder.find_children("*", "CollisionObject3D", true, false):
		var collider := child as CollisionObject3D
		collider.collision_layer = 0
		collider.collision_mask = 0
	piece.add_child(holder)
	return true

var product_thumbnail_cache: Dictionary = {}

func _product_thumbnail(index: int) -> Texture2D:
	if product_thumbnail_cache.has(index):
		return product_thumbnail_cache[index]

	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.world_3d = World3D.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)

	var model := _packaged_product(
		index,
		Vector3(0.65, 1.0, 0.65)
	)
	vp.add_child(model)

	var cam := Camera3D.new()
	vp.add_child(cam)
	cam.position = Vector3(0.8, 0.3, 2.5)
	cam.look_at(Vector3.ZERO)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.45
	cam.current = true

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, 25, 0)
	light.light_energy = 1.5
	vp.add_child(light)

	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.8
	vp.add_child(env)

	var texture := vp.get_texture()
	product_thumbnail_cache[index] = texture

	return texture

func _stack_mesh_bounds(piece: MeshInstance3D) -> AABB:
	var bounds := AABB()
	var found := false
	var meshes: Array[Node] = piece.find_children("*", "MeshInstance3D", true, false)
	meshes.push_front(piece)
	for node in meshes:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var box := (piece.global_transform.affine_inverse() * mesh_node.global_transform) * mesh_node.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	return bounds

func _merge_legacy_coke(data: Dictionary) -> void:
	var saved: Array = data["products"]
	var old := -1
	var cola := -1
	for i in range(saved.size()):
		if saved[i]["name"] == "Coke 290ml":
			old = i
		elif saved[i]["name"] == "Coca-Cola":
			cola = i
	if old < 0:
		return
	if cola < 0:
		saved[old]["name"] = "Coca-Cola"
		saved[old]["price"] = 15
		saved[old]["cost"] = 10
		return
	saved[cola]["stock"] = int(saved[cola]["stock"]) + int(saved[old]["stock"])
	for key in ["last_supplier_order", "product_sales", "product_requests", "reserve", "carried", "cargo", "pending", "restock_load"]:
		if data.has(key) and data[key] is Dictionary:
			data[key] = _merge_coke_indices(data[key], old, cola)
	for entry in data.get("boxes", []):
		if entry[1] is Dictionary:
			entry[1] = _merge_coke_indices(entry[1], old, cola)
	saved.remove_at(old)

func _merge_coke_indices(items: Dictionary, old: int, cola: int) -> Dictionary:
	var result: Dictionary = {}
	for key in items:
		var index := int(key)
		if index == old:
			index = cola
		if index > old:
			index -= 1
		result[index] = int(result.get(index, 0)) + int(items[key])
	return result

# Animated character visuals; existing collision and gameplay remain unchanged.
const CHARACTER_CUSTOMERS: Array[String] = ["Casual_Male", "Casual_Female", "Casual2_Male", "Casual2_Female", "Casual3_Female", "OldClassy_Male", "OldClassy_Female", "Suit_Male", "Suit_Female"]

func _character_bounds(node: Node3D, relative: Transform3D) -> AABB:
	var bounds := AABB()
	var found := false
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			bounds = relative * mesh_node.get_aabb()
			found = true
	for child in node.get_children():
		if child is Node3D:
			var child_node := child as Node3D
			var part := _character_bounds(child_node, relative * child_node.transform)
			if part.size.length_squared() > 0.000001:
				bounds = bounds.merge(part) if found else part
				found = true
	return bounds

func _install_character_model(host: Node3D, model_name: String, height: float, floor_offset: float = 0.0) -> bool:
	var path := "res://assets/characters/" + model_name + (".glb" if model_name == "lebron_james" else ".fbx")
	if not ResourceLoader.exists(path):
		return false
	var scene := load(path) as PackedScene
	if scene == null:
		return false
	var model := scene.instantiate() as Node3D
	if model == null:
		return false
	var wrapper := Node3D.new()
	wrapper.name = "CharacterModel"
	wrapper.add_child(model)
	var bounds := _character_bounds(model, model.transform)
	if model_name == "lebron_james":
		# Skinned rest-pose bounds measured from the supplied GLB.
		bounds = AABB(Vector3(-0.8008, -0.00116, -0.2522), Vector3(1.60164, 1.96166, 0.44887))
	if bounds.size.y <= 0.001:
		wrapper.free()
		return false
	var factor := height / bounds.size.y
	wrapper.scale = Vector3.ONE * factor
	var center := bounds.get_center()
	wrapper.position = Vector3(-center.x * factor, floor_offset - bounds.position.y * factor, -center.z * factor)
	if model_name == "lebron_james":
		wrapper.rotation.y = PI
		wrapper.position.x = center.x * factor
		wrapper.position.z = center.z * factor
	host.add_child(wrapper)
	var animator := _find_character_animator(model)
	if animator != null:
		host.set_meta("character_animator", animator)
		_character_animation(host, "idle")
	return true

func _find_character_animator(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var result := _find_character_animator(child)
		if result != null:
			return result
	return null

func _character_animation(host: Node3D, action: String) -> void:
	if not host.has_meta("character_animator"):
		return
	var animator := host.get_meta("character_animator") as AnimationPlayer
	if not is_instance_valid(animator):
		return
	if str(host.get_meta("character_action", "")) == action:
		return
	for clip in animator.get_animation_list():
		var clip_name := str(clip).to_lower()
		var sit_match: bool = action == "sit" and (clip_name.ends_with("sitdown") or clip_name.ends_with("sit_down") or clip_name.ends_with("sitting"))
		if sit_match or clip_name == action or clip_name.ends_with("|" + action) or clip_name.ends_with("/" + action) or clip_name.ends_with("_" + action):
			var animation := animator.get_animation(clip)
			if animation != null:
				animation.loop_mode = Animation.LOOP_NONE if action == "sit" else Animation.LOOP_LINEAR
			animator.play(clip, 0.15)
			host.set_meta("character_action", action)
			return
	if action == "sit":
		animator.stop(true)
		host.set_meta("character_action", action)

func _register_theme() -> Theme:
	var theme := _mart_theme().duplicate() as Theme
	theme.set_stylebox("panel", "PanelContainer", _mart_style(Color("392b1e"), Color("98784a"), 8))
	theme.set_stylebox("normal", "Button", _mart_style(Color("292015"), Color("796044"), 5))
	theme.set_stylebox("hover", "Button", _mart_style(Color("59432a"), Color("f0bd62"), 5))
	return theme

func _register_action(parent: HBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(80, 46)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	parent.add_child(button)

func _register_total(parent: HBoxContainer, caption: String) -> Label:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _mart_style(Color("151b16"), Color("796044"), 5))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var col := VBoxContainer.new()
	panel.add_child(col)
	var title := Label.new()
	title.text = caption
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var amount := Label.new()
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount.add_theme_font_size_override("font_size", 36)
	amount.add_theme_color_override("font_color", Color("ffcf68"))
	col.add_child(amount)
	return amount

func _register_money_icon(value: int) -> Texture2D:
	var colors := {1000:"729cce",500:"dfbc61",200:"80b782",100:"b79bd5",50:"df9292",20:"d4a84b",10:"c8c8c8",5:"d9b957",1:"c8c8c8"}
	var color := str(colors[value])
	var shape := '<rect x="4" y="12" width="112" height="56" rx="5" fill="#%s" stroke="#e6d8b4" stroke-width="3"/><rect x="10" y="18" width="100" height="44" rx="3" fill="none" stroke="#ffffff" opacity=".5"/>' % color
	if value <= 20:
		shape = '<circle cx="60" cy="40" r="33" fill="#%s" stroke="#796044" stroke-width="4"/><circle cx="60" cy="40" r="26" fill="none" stroke="#ffffff" opacity=".6"/>' % color
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="120" height="80" viewBox="0 0 120 80">' + shape + '</svg>'
	var img := Image.new()
	if img.load_svg_from_string(svg) != OK:
		return null
	return ImageTexture.create_from_image(img)

func _undo_change() -> void:
	if not change_history.is_empty():
		selected_change -= int(change_history.pop_back())
	_refresh_checkout()

func _cancel_register() -> void:
	checkout_open = false
	checkout_layer.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _show_daily_report() -> void:
	_audio_play("day_complete")
	report_layer = CanvasLayer.new()
	report_layer.layer = 35
	add_child(report_layer)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.02, 0.8)
	report_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _mart_style(Color("fafafa"), Color("d5dce0"), 8))
	center.add_child(panel)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	panel.add_child(layout)
	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size.x = 150
	sidebar.add_theme_stylebox_override("panel", _mart_style(Color("17465b"), Color("17465b"), 4))
	layout.add_child(sidebar)
	var brand := Label.new()
	brand.text = "7-EVELYN\n\nSARI-SARI STORE\n\nBARANGAY KAWING\n\nBUSINESS REPORT"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_color", Color("f4d478"))
	var brand_column := VBoxContainer.new()
	brand_column.alignment = BoxContainer.ALIGNMENT_CENTER
	sidebar.add_child(brand_column)
	_add_brand_logo(brand_column, 110.0)
	brand_column.add_child(brand)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	layout.add_child(margin)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 390
	margin.add_child(col)
	var heading := Label.new()
	heading.text = "DAILY SALES REPORT"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 25)
	heading.add_theme_color_override("font_color", Color("b51d20"))
	col.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(390, minf(470.0, get_viewport().get_visible_rect().size.y * 0.62))
	col.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for line in report_history.split("\n"):
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _mart_style(Color("edf0f1"), Color("edf0f1"), 4))
		rows.add_child(row)
		var label := Label.new()
		label.text = line
		label.add_theme_color_override("font_color", Color("17465b"))
		label.add_theme_font_size_override("font_size", 16)
		row.add_child(label)
	_menu_button(col, "Continue to Day %d" % day, _close_daily_report)

func _close_daily_report() -> void:
	_audio_play("rooster")
	report_pending = false
	report_layer.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _decor_asset_path(filename: String) -> String:
	for folder in ["res://assets/furniture/", "res://assets/decorations/", "res://assets/environment/"]:
		var path: String = folder + filename
		if ResourceLoader.exists(path):
			return path
	return "res://assets/furniture/" + filename

func _add_decor_asset(filename: String, floor_pos: Vector3, center: Vector3, source_size: Vector3, target_size: Vector3, yaw: float, solid: bool) -> void:
	var holder := Node3D.new()
	holder.position = floor_pos
	add_child(holder)
	if not _fit_building_asset(holder, _decor_asset_path(filename), center, source_size, target_size, Vector3(0,target_size.y * 0.5,0), yaw):
		holder.queue_free()
		return
	if solid:
		var body := StaticBody3D.new()
		holder.add_child(body)
		body.rotation.y = yaw
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = target_size
		collider.shape = shape
		collider.position.y = target_size.y * 0.5
		body.add_child(collider)

# Visual-only cartons attached to racks, so they move with furniture.
func _stock_decor_carton(parent: Node3D, base: Vector3, width: float, height: float, depth: float) -> void:
	var dims := Vector3(width, height, depth)
	var center := base + Vector3(0, height * 0.5, 0)
	if not _fit_building_asset(parent, _decor_asset_path("stockroom_boxes_decorations.glb"), Vector3(0,0.25467,0), Vector3(0.97554,0.50935,0.72655), dims, center, 0.0):
		_add_box(parent, "Decorative stock carton", center, dims, _mat(Color("#a77c4b")), false)
		_add_box(parent, "Carton tape", center + Vector3(0,height*0.5+0.002,0), Vector3(width*0.18,0.004,depth), _mat(Color("#d4b98a")), false)

const LOGO_PATH: String = "res://assets/textures/7evelyn_logo.png"

func _add_brand_logo(parent: Container, logo_size: float) -> void:
	if not ResourceLoader.exists(LOGO_PATH):
		return
	var logo := TextureRect.new()
	logo.texture = load(LOGO_PATH) as Texture2D
	logo.custom_minimum_size = Vector2(logo_size, logo_size)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(logo)

func _create_startup_screen() -> void:
	startup_layer = CanvasLayer.new()
	startup_layer.layer = 100
	add_child(startup_layer)
	var background := ColorRect.new()
	background.color = Color("#073c30")
	startup_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	background.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 420
	column.add_theme_constant_override("separation", 20)
	center.add_child(column)
	_add_brand_logo(column, 180.0)
	var title_label := Label.new()
	title_label.text = "7-EVELYN"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 52)
	column.add_child(title_label)
	var subtitle := Label.new()
	subtitle.text = "Sari-Sari Store Simulator"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 24)
	column.add_child(subtitle)
	startup_progress = ProgressBar.new()
	startup_progress.custom_minimum_size = Vector2(420, 28)
	startup_progress.max_value = 100
	column.add_child(startup_progress)
	startup_status = Label.new()
	startup_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	startup_status.add_theme_font_size_override("font_size", 20)
	column.add_child(startup_status)

func _startup_step(percent: float, status: String) -> void:
	startup_progress.value = percent
	startup_status.text = status
	await get_tree().process_frame
	await get_tree().process_frame

# ===== AUDIO SYSTEM =====
var audio_players: Dictionary = {}
var audio_levels: Dictionary = {"Master": 0.8, "Music": 0.35, "Effects": 0.8, "Ambience": 0.45}
var audio_step_clock: float = 0.0
var audio_door_target: float = 0.0

func _audio_setup() -> void:
	var config := ConfigFile.new()
	if config.load("user://audio_settings.cfg") == OK:
		for key in audio_levels:
			audio_levels[key] = clampf(float(config.get_value("audio", key, audio_levels[key])), 0.0, 1.0)
	for key in ["TONEEJAY_711", "ambience", "rain", "cash_register", "click", "day_complete", "door", "error", "footstep", "gcash", "notification", "pickup", "return", "rooster", "truck", "lebron", "uncle_ni_rene", "hoy-walang-kanen-buseng"]:
		var path: String = "res://assets/audio/" + str(key) + (".wav" if key == "lebron" else ".mp3")
		if not ResourceLoader.exists(path):
			if key in ["lebron", "uncle_ni_rene", "hoy-walang-kanen-buseng"]:
				push_warning("Missing special customer audio: " + path)
			continue
		var stream := load(path) as AudioStream
		if stream == null:
			continue
		var sound := AudioStreamPlayer.new()
		sound.stream = stream.duplicate() as AudioStream
		if key in ["TONEEJAY_711", "ambience", "rain"] and sound.stream is AudioStreamMP3:
			(sound.stream as AudioStreamMP3).loop = true
		add_child(sound)
		audio_players[key] = sound
	_audio_apply()
	_audio_play("TONEEJAY_711")
	get_tree().node_added.connect(_audio_node_added)

func _audio_node_added(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).pressed.connect(func(): _audio_play("click"))

func _audio_play(key: String) -> void:
	var sound := audio_players.get(key) as AudioStreamPlayer
	if is_instance_valid(sound):
		sound.play()

func _audio_loop(key: String, enabled: bool) -> void:
	var sound := audio_players.get(key) as AudioStreamPlayer
	if not is_instance_valid(sound):
		return
	if enabled and not sound.playing:
		sound.play()
	elif not enabled and sound.playing:
		sound.stop()

func _audio_apply() -> void:
	for key in audio_players:
		var sound := audio_players[key] as AudioStreamPlayer
		var group := "Music" if key == "TONEEJAY_711" else ("Ambience" if key in ["ambience", "rain"] else "Effects")
		var level := float(audio_levels["Master"]) * float(audio_levels[group])
		# Keep only the background song quiet.
		if key == "TONEEJAY_711":
			level *= 0.25
		sound.volume_db = linear_to_db(maxf(0.0001, level))

func _audio_tick(delta: float) -> void:
	if startup_active:
		return
	var active := not menu_open and not admin_open and not is_instance_valid(report_layer)
	_audio_loop("ambience", active)
	_audio_loop("rain", active and weather >= 2)
	if not active or not is_instance_valid(player) or seated or checkout_open or phone_open:
		audio_step_clock = 0.0
		return
	var moving := Vector2(player.velocity.x, player.velocity.z).length()
	if moving > 0.2 and player.is_on_floor():
		audio_step_clock -= delta
		if audio_step_clock <= 0.0:
			_audio_play("footstep")
			audio_step_clock = 0.32 if moving > WALK_SPEED + 0.1 else 0.48
	else:
		audio_step_clock = 0.0

func _audio_settings() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Audio Settings"
	dialog.ok_button_text = "Done"
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 340
	dialog.add_child(col)
	for key in ["Master", "Music", "Effects", "Ambience"]:
		var label := Label.new()
		label.text = "%s: %d%%" % [key, roundi(float(audio_levels[key]) * 100.0)]
		col.add_child(label)
		var slider := HSlider.new()
		slider.max_value = 100.0
		slider.step = 1.0
		slider.value = float(audio_levels[key]) * 100.0
		col.add_child(slider)
		slider.value_changed.connect(func(value: float):
			audio_levels[key] = value / 100.0
			label.text = "%s: %d%%" % [key, roundi(value)]
			_audio_apply()
			var config := ConfigFile.new()
			for setting in audio_levels:
				config.set_value("audio", setting, audio_levels[setting])
			config.save("user://audio_settings.cfg"))
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(420, 320))
