extends CharacterBody2D

#region "VARIAVEIS"
@export var speed: float = 200.0
@export var jumpForce: float = -400.0
@export var gravity: float = 1000.0
@export var ghostNode : PackedScene
@export var ghostSpawnRate: float = 0.05

var ghostSpawnTimer: float = 0.0
var isGhostTrailActive: bool = false

@onready var animatedSprite = $AnimatedSprite2D

<<<<<<< HEAD
<<<<<<< HEAD
# Sistema de habilidades desbloqueadas
=======
=======
>>>>>>> d5f85c5b60bf6c4fbcbbc8c28f4fe2a5c82c53cc
# Sistema de prioridade de animações
var animationPriority: int = 0
var currentAnimation: String = ""
var isAnimationLocked: bool = false

# Sistema de habilidades desbloqueadas (permanentes)
>>>>>>> d5f85c5b60bf6c4fbcbbc8c28f4fe2a5c82c53cc
var unlockedAbilities: Dictionary = {
	"coke_dash": false,
	"beck_smoke": false, 
	"meth_jump": false,
	"mushroom_vision": false
}

var baseSpeed: float = 200.0
var baseJumpForce: float = -400.0

# Variáveis de controle de habilidades
var canDoubleJump: bool = false
var hasDoubleJumped: bool = false
var wasOnFloor: bool = false
var isJumping: bool = false

# Variáveis do dash
@export var dashSpeed: float = 600.0
@export var dashDuration: float = 0.2
@export var dashCooldown: float = 1.0

var isDashing: bool = false
var dashDirection: Vector2 = Vector2.ZERO
var dashTimer: float = 0.0
var dashCooldownTimer: float = 0.0
var canDash: bool = true

# Variáveis da visão de cogumelo
var mushroomVisionActive: bool = false
var visionCooldown: float = 0.0
var visionDuration: float = 5.0
var visionCooldownTime: float = 10.0

# Sistema de ataque - CORRIGIDO
@export var attack_damage: int = 15
@export var attack_combo_damage: int = 25
@export var attack_cooldown: float = 0.3
@export var attack_range: float = 60.0
@export var hitstop_duration: float = 0.1
@export var attack_knockback: float = 200.0

var can_attack: bool = true
var is_attacking: bool = false
var attack_combo: int = 0
var current_attack_animation: String = ""
var attack_queue: bool = false  # Novo: para fila de ataques

# Referências
@onready var attack_area = $AttackArea
@onready var hit_particles = $AttackEffects/HitParticles
@onready var swing_effect = $AttackEffects/SwingEffect

#endregion

func _ready():
	animatedSprite.play("Idle")
	animatedSprite.animation_finished.connect(_on_animation_finished)  # Conectar sinal
	baseSpeed = speed
	baseJumpForce = jumpForce
	add_to_group("player") 
	attack_area.body_entered.connect(_on_attack_area_body_entered)
	attack_area.monitoring = false

	setup_attack_effects()

func _on_animation_finished():
	# Quando a animação de ataque termina
	if is_attacking:
		end_attack()
		
		# Se há um ataque na fila, executa o próximo
		if attack_queue:
			attack_queue = false
			perform_attack()

func _physics_process(delta):
	# Atualizar cooldowns
	if visionCooldown > 0:
		visionCooldown -= delta
	
	if dashCooldownTimer > 0:
		dashCooldownTimer -= delta
	else:
		canDash = true  
	
	# Atualizar sistema de ghosts APENAS durante o dash
	if isDashing:
		ghostSpawnTimer += delta
		if ghostSpawnTimer >= ghostSpawnRate:
			ghostSpawnTimer = 0.0
			spawnGhost()
		
		velocity = dashDirection * dashSpeed
		dashTimer -= delta
		if dashTimer <= 0:
			isDashing = false
			dashCooldownTimer = dashCooldown
			canDash = false
		move_and_slide()
		return
	
	# Física normal
	wasOnFloor = is_on_floor()
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		hasDoubleJumped = false
		isJumping = false
	
	# Input de ataque - CORRIGIDO
	if Input.is_action_just_pressed("attack") and can_attack:
		if not is_attacking:
			perform_attack()
		else:
			# Se já está atacando, coloca na fila para o próximo ataque
			attack_queue = true
	
	# Input de pulo
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = jumpForce
			isJumping = true
			if not is_attacking:  # Só muda animação se não estiver atacando
				animatedSprite.play("Jump")
		elif unlockedAbilities["meth_jump"] and not hasDoubleJumped:
			velocity.y = jumpForce * 0.8
			hasDoubleJumped = true
	
	# Movimento horizontal (só se não estiver atacando)
	var direction = Input.get_axis("moveLeft", "moveRight")
	if not is_attacking:
		velocity.x = direction * speed

	# Input de dash
	if unlockedAbilities["coke_dash"] and Input.is_action_just_pressed("sprint") and not isDashing:
		performDash()
	
	# Input de visão de cogumelo
	if unlockedAbilities["mushroom_vision"] and Input.is_action_just_pressed("vision") and visionCooldown <= 0:
		toggleMushroomVision()
	
	move_and_slide()
	
	# Atualizar animação (só se não estiver atacando)
	if not is_attacking and not isDashing:
		updateAnimation(direction)

func perform_attack():
	can_attack = false
	is_attacking = true
	
	# Para o movimento durante o ataque
	velocity.x = 0
	
	# Determina qual animação de ataque usar baseada no combo
	if attack_combo == 0:
		current_attack_animation = "Attack1"
		attack_combo = 1
	elif attack_combo == 1:
		current_attack_animation = "Attack2"
		attack_combo = 2
	else:
		current_attack_animation = "Attack3"
		attack_combo = 0
	
	# Toca a animação de ataque COMPLETA
	animatedSprite.play(current_attack_animation)
	
	# Ativa a área de ataque após um pequeno delay (para sincronizar com a animação)
	await get_tree().create_timer(0.1).timeout  # Ajuste este tempo conforme sua animação
	update_attack_area_position()
	attack_area.monitoring = true
	
	# Efeito visual do swing
	show_swing_effect()

<<<<<<< HEAD
func end_attack():
	attack_area.monitoring = false
	is_attacking = false
	swing_effect.visible = false
	attack_queue = false
	
	# Cooldown entre ataques
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
=======
func performDash():
    if unlockedAbilities["coke_dash"] and canDash and not isDashing:
        var inputDirection = Vector2(
            Input.get_axis("moveLeft", "moveRight"),
            0  # Dash apenas horizontal por padrão
        )
        
        if inputDirection != Vector2.ZERO:
            dashDirection = inputDirection.normalized()
        else:
            # Dash na direção que o personagem está virado
            dashDirection = Vector2.RIGHT if not animatedSprite.flip_h else Vector2.LEFT
        
        isDashing = true
        dashTimer = dashDuration
        
        # Toca a animação de dash
        playAnimationWithPriority("Dash", 5)
        
        # Cria efeito visual
        createDashEffect()
        
        print("Dash realizado! Recarga: ", dashCooldown, " segundos")


func toggleMushroomVision():
    mushroomVisionActive = not mushroomVisionActive
    
    if mushroomVisionActive:
        visionCooldown = visionDuration
        # Ativar efeitos visuais da visão
        enableMushroomVision()
        # Iniciar timer para desativar automaticamente
        get_tree().create_timer(visionDuration).timeout.connect(disableMushroomVision)
    else:
        disableMushroomVision()

func enableMushroomVision():
    # Aqui você implementaria a lógica para revelar elementos escondidos
    print("Visão de cogumelo ativada!")
    # Exemplo: mudar camadas de colisão, mostrar plataformas invisíveis, etc.

func disableMushroomVision():
    mushroomVisionActive = false
    visionCooldown = visionCooldownTime
    print("Visão de cogumelo desativada. Recarregando...")
    # Reverter mudanças feitas pela visão

func createDashEffect():
    # Implementar efeito visual do dash
    print("Efeito de dash criado")

func createSmokeEffect():
    if unlockedAbilities["beck_smoke"]:
        # Implementar efeito de fumaça que pode interagir com inimigos/ambiente
        print("Efeito de fumaça criado")

func createUnlockEffect(abilityType: String):
    # Efeito visual quando desbloqueia uma habilidade
    print("Efeito de desbloqueio para: ", abilityType)
>>>>>>> d5f85c5b60bf6c4fbcbbc8c28f4fe2a5c82c53cc

func playAnimationWithPriority(animationName: String, priority: int = 0) -> bool:
    # Se já está tocando uma animação de maior prioridade, ignora
    if priority < animationPriority and isAnimationLocked:
        return false
    
    # Se a animação não existe, ignora
    if not animatedSprite.sprite_frames.has_animation(animationName):
        print("Animação não encontrada: ", animationName)
        return false
    
    # Se é a mesma animação atual, não precisa trocar
    if animationName == currentAnimation:
        return true
    
    # Troca para a nova animação
    currentAnimation = animationName
    animationPriority = priority
    animatedSprite.play(animationName)
    
    return true
func reset_animation_priority():
    animationPriority = 0
    isAnimationLocked = false
func updateAnimation(direction):
<<<<<<< HEAD
<<<<<<< HEAD
	if is_attacking or isDashing:
		return
	
	var animationToPlay = ""
	if not is_on_floor():
		animationToPlay = "Jump"
	elif direction != 0:
		animationToPlay = "Run"
	else:
		animationToPlay = "Idle"
	
	if animatedSprite.animation != animationToPlay:
		animatedSprite.play(animationToPlay)
	
	if direction > 0:
		animatedSprite.flip_h = false
	elif direction < 0:
		animatedSprite.flip_h = true

# O resto das funções permanece igual...
func unlockAbility(abilityType: String):
	if abilityType in unlockedAbilities:
		unlockedAbilities[abilityType] = true
		print("Habilidade desbloqueada: ", abilityType)
		createUnlockEffect(abilityType)

func performDash():
	if unlockedAbilities["coke_dash"] and canDash and not isDashing:
		var inputDirection = Vector2(
			Input.get_axis("moveLeft", "moveRight"),
			0
		)
		
		if inputDirection != Vector2.ZERO:
			dashDirection = inputDirection.normalized()
		else:
			dashDirection = Vector2.RIGHT if not animatedSprite.flip_h else Vector2.LEFT
		
		isDashing = true
		dashTimer = dashDuration
		ghostSpawnTimer = 0.0
		animatedSprite.play("Dash")

func toggleMushroomVision():
	mushroomVisionActive = not mushroomVisionActive
	
	if mushroomVisionActive:
		visionCooldown = visionDuration
		enableMushroomVision()
		get_tree().create_timer(visionDuration).timeout.connect(disableMushroomVision)
	else:
		disableMushroomVision()

func enableMushroomVision():
	print("Visão de cogumelo ativada!")

func disableMushroomVision():
	mushroomVisionActive = false
	visionCooldown = visionCooldownTime
	print("Visão de cogumelo desativada. Recarregando...")

func createDashEffect():
	# Implementar efeito visual do dash
	print("Efeito de dash criado")

func createSmokeEffect():
	if unlockedAbilities["beck_smoke"]:
		# Implementar efeito de fumaça que pode interagir com inimigos/ambiente
		print("Efeito de fumaça criado")

func createUnlockEffect(abilityType: String):
	# Efeito visual quando desbloqueia uma habilidade
	print("Efeito de desbloqueio para: ", abilityType)





func setup_attack_effects():
	hit_particles.emitting = false
	hit_particles.one_shot = true
	swing_effect.visible = false

func update_attack_area_position():
	var attack_offset = Vector2(attack_range, 0)
	if animatedSprite.flip_h:
		attack_offset.x = -attack_range
		attack_area.scale.x = -1
	else:
		attack_area.scale.x = 1
	attack_area.position = attack_offset

func _on_attack_area_body_entered(body):
	if body.is_in_group("enemy") and is_attacking:
		apply_hitstop()
		var damage = attack_damage if attack_combo == 1 else attack_combo_damage
		if body.has_method("take_damage"):
			body.take_damage(damage)
			apply_knockback(body)
			show_hit_effect(body.global_position)

func apply_hitstop():
	Engine.time_scale = 0.0
	var hitstop_timer = Timer.new()
	hitstop_timer.wait_time = hitstop_duration
	hitstop_timer.one_shot = true
	hitstop_timer.process_mode = Timer.TIMER_PROCESS_PHYSICS
	hitstop_timer.timeout.connect(
		func(): 
			Engine.time_scale = 1.0
			hitstop_timer.queue_free()
	)
	add_child(hitstop_timer)
	hitstop_timer.start()

func apply_knockback(enemy):
	var knockback_direction = Vector2.RIGHT
	if animatedSprite.flip_h:
		knockback_direction = Vector2.LEFT
	if enemy.has_method("apply_knockback"):
		enemy.apply_knockback(knockback_direction * attack_knockback)

func show_swing_effect():
	swing_effect.visible = true
	swing_effect.flip_h = animatedSprite.flip_h
	swing_effect.position = Vector2(attack_range, 0) if not animatedSprite.flip_h else Vector2(-attack_range, 0)
	var tween = create_tween()
	tween.tween_property(swing_effect, "scale", Vector2(1.5, 1.5), 0.1)
	tween.tween_property(swing_effect, "scale", Vector2(1, 1), 0.1)
	tween.tween_callback(func(): swing_effect.visible = false)

func show_hit_effect(position: Vector2):
	hit_particles.global_position = position
	hit_particles.emitting = true
	
func spawnGhost():
	if ghostNode == null:
		return
	var ghost = ghostNode.instantiate()
	var hueVariation = randf_range(-0.1, 0.1)
	ghost.modulate = Color.from_hsv(0.9 + hueVariation, 0.5, 1, 0.7)
	ghost.set_properties(
		global_position, 
		animatedSprite.scale, 
		animatedSprite.animation, 
		animatedSprite.frame, 
		animatedSprite.flip_h
	)
	get_parent().add_child(ghost)
=======
=======
>>>>>>> d5f85c5b60bf6c4fbcbbc8c28f4fe2a5c82c53cc
    # Não atualiza animação se estiver em animação de alta prioridade
    if animationPriority > 1:  # Prioridades > 1 bloqueiam animações normais
        return
    
    var animationToPlay = ""
    if not is_on_floor():
        animationToPlay = "Jump"
    elif direction != 0:
        animationToPlay = "Run"
    else:
        animationToPlay = "Idle"
    
    if animatedSprite.animation != animationToPlay:
        # Usa prioridade baixa (1) para animações normais
        playAnimationWithPriority(animationToPlay, 1)
    
    if direction > 0:
        animatedSprite.flip_h = false
    elif direction < 0:
        animatedSprite.flip_h = true
>>>>>>> d5f85c5b60bf6c4fbcbbc8c28f4fe2a5c82c53cc
