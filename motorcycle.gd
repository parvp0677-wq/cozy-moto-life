extends CharacterBody3D

var speed := 0.0
var steering := 0.0
var first_person := false
var camera: Camera3D
var bike_root: Node3D
var wheel_meshes := []

const ACCEL := 8.0
const MAX_SPEED := 19.0
const BRAKE := 15.0
const DRAG := 2.2
const TURN_RATE := 1.65

func _ready():
    _make_bike()
    camera = Camera3D.new()
    camera.current = is_multiplayer_authority()
    add_child(camera)
    set_camera_mode(false)

func _make_bike():
    bike_root = Node3D.new()
    add_child(bike_root)
    _part(BoxMesh.new(), Vector3(0,0.85,0), Vector3(0.48,0.38,1.25), Color(0.72,0.27,0.16))
    _part(BoxMesh.new(), Vector3(0,1.12,-0.25), Vector3(0.42,0.22,0.5), Color(0.12,0.13,0.14))
    _part(BoxMesh.new(), Vector3(0,0.75,0.55), Vector3(0.38,0.2,0.42), Color(0.12,0.12,0.12))
    _wheel(Vector3(0,0.42,-0.72))
    _wheel(Vector3(0,0.42,0.76))
    _part(BoxMesh.new(), Vector3(0,1.55,0.12), Vector3(0.38,0.55,0.25), Color(0.20,0.25,0.30))

func _part(mesh_type, pos, size, color):
    var m = MeshInstance3D.new()
    var mesh = mesh_type
    mesh.size = size
    m.mesh = mesh
    m.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    bike_root.add_child(m)

func _wheel(pos):
    var m = MeshInstance3D.new()
    var mesh = CylinderMesh.new()
    mesh.top_radius = 0.39
    mesh.bottom_radius = 0.39
    mesh.height = 0.16
    m.mesh = mesh
    m.position = pos
    m.rotation_degrees.z = 90
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.07,0.07,0.07)
    m.material_override = mat
    bike_root.add_child(m)
    wheel_meshes.append(m)

func _physics_process(delta):
    if is_multiplayer_authority():
        _drive(delta)
    else:
        # Network transform replication is intentionally kept lightweight for this prototype.
        pass

func _drive(delta):
    var throttle = Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
    var steer_input = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    speed += throttle * ACCEL * delta
    if abs(throttle) < 0.05:
        speed = move_toward(speed, 0.0, DRAG * delta)
    if Input.is_action_pressed("brake") or Input.is_key_pressed(KEY_SPACE):
        speed = move_toward(speed, 0.0, BRAKE * delta)
    speed = clamp(speed, -5.0, MAX_SPEED)
    steering = move_toward(steering, steer_input, delta*3.0)
    if abs(speed) > 0.4:
        rotate_y(-steering * TURN_RATE * delta * sign(speed) * clamp(abs(speed)/7.0,0.25,1.0))
    var forward = -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 9.8 * delta
    move_and_slide()
    bike_root.rotation.z = lerp_angle(bike_root.rotation.z, -steering*0.13*clamp(abs(speed)/8.0,0,1), delta*4)
    for wheel in wheel_meshes:
        wheel.rotate_x(speed*delta*2.0)

func set_camera_mode(fp):
    first_person = fp
    if not is_instance_valid(camera):
        return
    if first_person:
        camera.position = Vector3(0,1.62,-0.05)
        camera.rotation_degrees = Vector3(-4,180,0)
        camera.fov = 82
    else:
        camera.position = Vector3(0,3.0,6.8)
        camera.rotation_degrees = Vector3(-13,0,0)
        camera.fov = 72
    camera.look_at(global_position + Vector3(0,1.0,0) + (-global_transform.basis.z * (1.0 if first_person else -1.0)), Vector3.UP)

func set_remote_state(pos: Vector3, yaw: float, remote_speed: float):
    if is_multiplayer_authority():
        return
    global_position = global_position.lerp(pos, 0.42)
    rotation.y = lerp_angle(rotation.y, yaw, 0.42)
    speed = remote_speed
