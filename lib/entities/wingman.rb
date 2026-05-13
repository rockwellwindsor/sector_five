require_relative 'ship'
require_relative 'bullet'
require_relative '../wingman/formation_keeper'
require_relative '../wingman/target_prioritizer'
require_relative '../wingman/predictive_aimer'
require_relative '../wingman/wingman_state_machine'

class Wingman < Ship
  RADIUS             = 20
  FORMATION_OFFSET_X = -80
  FORMATION_OFFSET_Y = 0
  FIRE_RATE          = 0.02   # probability of firing per tick when in range

  SPEED = {
    escorting: 3,
    engaging:  5,
    evading:   8,
    returning: 4
  }.freeze

  def initialize(window, player)
    @player        = player
    @state_machine = WingmanStateMachine.new
    super(window, player.x + FORMATION_OFFSET_X, player.y + FORMATION_OFFSET_Y, 0)
    @image = Gosu::Image.new('images/ship.png')
  end

  def update(enemies, bullets)
    fx, fy = FormationKeeper.compute_target(
      @player.x, @player.y,
      FORMATION_OFFSET_X, FORMATION_OFFSET_Y,
      @window.width, @window.height, @radius
    )

    @state_machine.tick(
      wingman_x: @x, wingman_y: @y,
      player_x: @player.x, player_y: @player.y,
      formation_x: fx, formation_y: fy,
      enemies: enemies
    )

    case @state_machine.state
    when :escorting, :returning
      steer_toward(fx, fy, SPEED[@state_machine.state])
    when :engaging
      target = TargetPrioritizer.rank(enemies, @player.x, @player.y).first
      if target
        steer_toward(target.x, target.y - 80, SPEED[:engaging])
        maybe_fire(target, bullets)
      else
        steer_toward(fx, fy, SPEED[:escorting])
      end
    when :evading
      evade(enemies, fx, fy)
    end
  end

  def draw
    @image.draw_rot(@x, @y, 1, @angle, 0.5, 0.5, 1, 1, Gosu::Color.new(255, 120, 210, 255))
  end

  private

  def steer_toward(tx, ty, speed)
    dx = tx - @x
    dy = ty - @y
    dist = Math.sqrt(dx**2 + dy**2)
    return if dist < 1

    step = [speed, dist].min
    @x = (@x + dx / dist * step).clamp(@radius, @window.width  - @radius)
    @y = (@y + dy / dist * step).clamp(@radius, @window.height - @radius)
    @angle = Math.atan2(dx, -dy) * 180 / Math::PI
  end

  def maybe_fire(target, bullets)
    return unless rand < FIRE_RATE
    lead = PredictiveAimer.lead_angle(
      shooter_x: @x,       shooter_y: @y,
      target_x:  target.x, target_y:  target.y,
      target_vx: target.velocity_x, target_vy: target.velocity_y,
      projectile_speed: Bullet::SPEED
    )
    bullets << Bullet.new(@window, @x, @y, lead) if lead
  end

  def evade(enemies, fx, fy)
    nearest = enemies.min_by { |e| Math.sqrt((e.x - @x)**2 + (e.y - @y)**2) }
    if nearest
      evade_x = nearest.x < @x ? @window.width - @radius : @radius
      steer_toward(evade_x, @y, SPEED[:evading])
    else
      steer_toward(fx, fy, SPEED[:returning])
    end
  end
end
