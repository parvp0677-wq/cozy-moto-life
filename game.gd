extends Node3D

const BIKE_SCRIPT = preload("res://scripts/motorcycle.gd")
var players := {}
var bike_mesh_material: Material
var status_label: Label
var first_person := false
var network_peer: ENetMultiplayerPeer
var sync_clock := 0.0

func _ready():
    _build_world()
    _build_ui()
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    _spawn_player(multiplayer.get_unique_id())

func _build_world():
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.78, 0.82, 0.86)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.1
    sun.shadow_enabled = false
    add_child(sun)

    _box("Ground", Vector3(0,-0.35,0), Vector3(100,0.5,100), Color(0.28,0.43,0.28))
    _box("Road", Vector3(0,-0.08,0), Vector3(7,0.12,100), Color(0.22,0.23,0.22))
    for z in range(-48,50,8):
        _box("RoadMark", Vector3(0,0.0,z), Vector3(0.12,0.025,3.2), Color(0.88,0.79,0.55))
    for i in range(34):
        var x = -12.0 if i % 2 == 0 else 12.0
        var z = float(i * 3 - 50)
        _tree(Vector3(x + sin(float(i))*3,0,z))
    for i in range(8):
        _box("Hill", Vector3(-28 + i*8, -1.0, -35 - (i%3)*10), Vector3(10,3,12), Color(0.35,0.50,0.34))

func _box(n, pos, size, color):
    var body = StaticBody3D.new()
    body.name = n
    body.position = pos
    var mesh = MeshInstance3D.new()
    var shape = BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    body.add_child(mesh)
    var collision = CollisionShape3D.new()
    var box = BoxShape3D.new()
    box.size = size
    collision.shape = box
    body.add_child(collision)
    add_child(body)

func _tree(pos):
    var trunk = MeshInstance3D.new()
    var tm = CylinderMesh.new()
    tm.top_radius = 0.16
    tm.bottom_radius = 0.23
    tm.height = 1.7
    trunk.mesh = tm
    trunk.position = pos + Vector3(0,0.85,0)
    var brown = StandardMaterial3D.new()
    brown.albedo_color = Color(0.32,0.22,0.14)
    trunk.material_override = brown
    add_child(trunk)
    var crown = MeshInstance3D.new()
    var cm = SphereMesh.new()
    cm.radius = 1.15
    cm.height = 2.1
    crown.mesh = cm
    crown.position = pos + Vector3(0,2.35,0)
    var green = StandardMaterial3D.new()
    green.albedo_color = Color(0.22,0.39 + randf()*0.1,0.23)
    crown.material_override = green
    add_child(crown)

func _build_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    var panel = PanelContainer.new()
    panel.position = Vector2(14,14)
    panel.custom_minimum_size = Vector2(265,0)
    layer.add_child(panel)
    var v = VBoxContainer.new()
    panel.add_child(v)
    var title = Label.new()
    title.text = "COZY MOTO LIFE"
    title.add_theme_font_size_override("font_size",20)
    v.add_child(title)
    status_label = Label.new()
    status_label.text = "Explore the countryside"
    v.add_child(status_label)
    var host = Button.new()
    host.text = "Host Wi-Fi game"
    host.pressed.connect(_host_game)
    v.add_child(host)
    var join_row = HBoxContainer.new()
    v.add_child(join_row)
    var ip = LineEdit.new()
    ip.name = "IP"
    ip.placeholder_text = "Host IP address"
    ip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    join_row.add_child(ip)
    var join = Button.new()
    join.text = "Join"
    join.pressed.connect(func(): _join_game(ip.text))
    join_row.add_child(join)
    var camera = Button.new()
    camera.text = "Switch camera (V)"
    camera.pressed.connect(_toggle_camera)
    v.add_child(camera)
    var help = Label.new()
    help.text = "WASD / arrows: ride\nV: first/third person\nTouch: use on-screen controls (add in next pass)"
    v.add_child(help)

    # Large touch buttons positioned at the bottom corners for phone screens.
    var touch_layer = Control.new()
    touch_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(touch_layer)

    var left_button = _make_hold_button("◀", "ui_left")
    left_button.anchor_left = 0.02
    left_button.anchor_top = 0.78
    left_button.anchor_right = 0.15
    left_button.anchor_bottom = 0.96
    touch_layer.add_child(left_button)

    var right_button = _make_hold_button("▶", "ui_right")
    right_button.anchor_left = 0.16
    right_button.anchor_top = 0.78
    right_button.anchor_right = 0.29
    right_button.anchor_bottom = 0.96
    touch_layer.add_child(right_button)

    var accel_button = _make_hold_button("ACCEL", "ui_up")
    accel_button.anchor_left = 0.80
    accel_button.anchor_top = 0.75
    accel_button.anchor_right = 0.98
    accel_button.anchor_bottom = 0.88
    touch_layer.add_child(accel_button)

    var brake_button = _make_hold_button("BRAKE", "brake")
    brake_button.anchor_left = 0.80
    brake_button.anchor_top = 0.89
    brake_button.anchor_right = 0.98
    brake_button.anchor_bottom = 0.99
    touch_layer.add_child(brake_button)

func _make_hold_button(caption: String, action: String) -> Button:
    var b = Button.new()
    b.text = caption
    b.add_theme_font_size_override("font_size", 18)
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))
    return b

func _process(delta):
    sync_clock += delta
    if sync_clock >= 0.05:
        sync_clock = 0.0
        var local_id = multiplayer.get_unique_id()
        if players.has(local_id) and multiplayer.multiplayer_peer != null and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and local_id != 1:
            var bike = players[local_id]
            _send_player_state.rpc_id(1, local_id, bike.global_position, bike.global_rotation.y, bike.speed)

@rpc("any_peer", "call_remote", "unreliable")
func _send_player_state(player_id: int, pos: Vector3, yaw: float, bike_speed: float):
    if not multiplayer.is_server():
        return
    _relay_player_state.rpc(player_id, pos, yaw, bike_speed)

@rpc("authority", "call_remote", "unreliable")
func _relay_player_state(player_id: int, pos: Vector3, yaw: float, bike_speed: float):
    if players.has(player_id) and player_id != multiplayer.get_unique_id():
        players[player_id].set_remote_state(pos, yaw, bike_speed)

func _host_game():
    network_peer = ENetMultiplayerPeer.new()
    var err = network_peer.create_server(2456, 8)
    if err != OK:
        status_label.text = "Host failed: " + str(err)
        return
    multiplayer.multiplayer_peer = network_peer
    status_label.text = "Hosting on port 2456. Share your IP."

func _join_game(address):
    if address.strip_edges().is_empty():
        status_label.text = "Enter the host's IP address."
        return
    network_peer = ENetMultiplayerPeer.new()
    var err = network_peer.create_client(address.strip_edges(), 2456)
    if err != OK:
        status_label.text = "Join failed: " + str(err)
        return
    multiplayer.multiplayer_peer = network_peer
    status_label.text = "Connecting to " + address

func _on_peer_connected(id):
    status_label.text = "Player connected: " + str(id)
    _spawn_player(id)
    _sync_new_player.rpc(id)

func _on_peer_disconnected(id):
    if players.has(id):
        players[id].queue_free()
        players.erase(id)

@rpc("any_peer", "call_local", "reliable")
func _sync_new_player(id):
    if not players.has(id):
        _spawn_player(id)

func _spawn_player(id):
    if players.has(id):
        return
    var bike = CharacterBody3D.new()
    bike.name = "Rider_" + str(id)
    bike.set_script(BIKE_SCRIPT)
    bike.position = Vector3((players.size()%3)*2.0,0.3, -2.0 - players.size()*2.0)
    bike.set_multiplayer_authority(id)
    add_child(bike)
    players[id] = bike

func _toggle_camera():
    first_person = !first_person
    for id in players:
        if id == multiplayer.get_unique_id():
            players[id].set_camera_mode(first_person)

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and event.keycode == KEY_V:
        _toggle_camera()
