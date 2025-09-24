extends AnimatedSprite2D

var dissolveProgress: float = 0.0

func _ready():
	# Define a cor rosada inicial
	modulate = Color(1, 0.5, 0.8, 0.7)
	ghosting()
	spawnParticles()

func set_properties(txPos: Vector2, txScale: Vector2, animation: String, frame: int, flip_h: bool):
	global_position = txPos
	scale = txScale
	self.flip_h = flip_h
	
	if sprite_frames != null and sprite_frames.has_animation(animation):
		play(animation)
		self.frame = frame
	elif sprite_frames != null and sprite_frames.get_animation_names().size() > 0:
		play(sprite_frames.get_animation_names()[0])

func ghosting():
	var tweenFade = create_tween()
	tweenFade.tween_property(self, "modulate:a", 0.0, 0.75)
	tweenFade.parallel().tween_property(self, "scale", scale * 1.2, 0.75)
	
	# Aplica dissolve effect se o material tiver o parâmetro
	if material is ShaderMaterial:
		var shader_mat = material as ShaderMaterial
		if shader_mat.shader != null:
			tweenFade.parallel().tween_method(set_dissolveProgress, 0.0, 1.0, 0.75)
	
	# O callback deve estar FORA do bloco if
	tweenFade.tween_callback(queue_free)

func set_dissolveProgress(value: float):
	dissolveProgress = value
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("time_effect", value)

func spawnParticles():
	var particles = GPUParticles2D.new()
	particles.emitting = true
	particles.one_shot = true
	particles.explosiveness = 0.8
	particles.amount = 8
	particles.lifetime = 0.5
	
	var particleMaterial = ParticleProcessMaterial.new()
	particleMaterial.gravity = Vector3(0, 0, 0)
	particleMaterial.initial_velocity_min = 20
	particleMaterial.initial_velocity_max = 50
	
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(1, 0.5, 0.8, 1))
	gradient.add_point(1.0, Color(1, 0.5, 0.8, 0))
	particleMaterial.color_ramp = gradient
	
	particles.process_material = particleMaterial
	particles.position = Vector2(0, 0)
	
	add_child(particles)