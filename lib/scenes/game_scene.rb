require_relative '../entities/player'
require_relative '../entities/enemy'
require_relative '../entities/wingman'
require_relative '../entities/bullet'
require_relative '../entities/laser'
require_relative '../entities/blaster'
require_relative '../entities/explosion'
require_relative '../systems/collision_detector'
require_relative '../systems/weapon_progression'

class GameScene
  ENEMY_FREQUENCY = 0.03
  MAX_ENEMIES     = 1000

  def initialize(window, on_transition, wingman_enabled: false)
    @window        = window
    @on_transition = on_transition
    @player        = Player.new(window)
    @wingman       = wingman_enabled ? Wingman.new(window, @player) : nil
    @enemies       = []
    @bullets       = []
    @lasers        = []
    @blasters      = []
    @explosions    = []
    @enemies_appeared  = 0
    @enemies_destroyed = 0
    @progression       = WeaponProgression.new
    @message_font      = Gosu::Font.new(28)
    @unlock_message    = nil
    @unlock_timer      = 0
    @game_over         = false
    @explosion_sound        = Gosu::Sample.new('sounds/explosion.ogg')
    @shooting_sound         = Gosu::Sample.new('sounds/shoot.ogg')
    @laser_shooting_sound   = Gosu::Sample.new('sounds/laser_2.wav')
    @blaster_shooting_sound = Gosu::Sample.new('sounds/blaster.wav')
    @game_music = Gosu::Song.new('sounds/Cephalopod.ogg')
    @game_music.play(true)
  end

  def update
    return if @game_over
    handle_input
    @wingman&.update(@enemies, @bullets)
    spawn_enemy
    move_all
    check_collisions
    update_progression
    cleanup
    check_end_conditions
  end

  def draw
    @player.draw
    @wingman&.draw
    @enemies.each(&:draw)
    @bullets.each(&:draw)
    @lasers.each(&:draw)
    @blasters.each(&:draw)
    @explosions.each(&:draw)
    draw_hud
  end

  def button_down(id)
    return if @game_over
    if id == Gosu::KbSpace
      @bullets.push Bullet.new(@window, @player.x, @player.y, @player.angle)
      @shooting_sound.play(0.3)
    end
  end

  private

  def handle_input
    @player.turn_left    if @window.button_down?(Gosu::KbLeft)
    @player.turn_right   if @window.button_down?(Gosu::KbRight)
    @player.accelerate   if @window.button_down?(Gosu::KbUp)
    @player.go_backwards if @window.button_down?(Gosu::KbDown)
    @player.move
    if @progression.laser_available? && @window.button_down?(Gosu::KbC)
      @lasers.push Laser.new(@window, @player.x, @player.y, @player.angle)
      @laser_shooting_sound.play(0.05)
    end
    if @progression.blaster_available? && @window.button_down?(Gosu::KbV)
      @blasters.push Blaster.new(@window, @player.x, @player.y, @player.angle)
      @blaster_shooting_sound.play(0.05)
    end
  end

  def spawn_enemy
    if rand < ENEMY_FREQUENCY
      @enemies_appeared += 1
      @enemies.push Enemy.new(@window)
    end
  end

  def move_all
    @enemies.each(&:move)
    @bullets.each(&:move)
    @lasers.each(&:move)
    @blasters.each(&:move)
    @explosions.each(&:move)
  end

  def check_collisions
    check_projectile_vs_enemies(@bullets)
    check_projectile_vs_enemies(@lasers)
    check_projectile_vs_enemies(@blasters)
    check_explosion_vs_enemies
  end

  def check_projectile_vs_enemies(projectiles)
    @enemies.dup.each do |enemy|
      projectiles.dup.each do |projectile|
        if CollisionDetector.overlap?(enemy.x, enemy.y, enemy.radius, projectile.x, projectile.y, projectile.radius)
          destroy_enemy(enemy)
          projectiles.delete(projectile)
          break
        end
      end
    end
  end

  def check_explosion_vs_enemies
    @enemies.dup.each do |enemy|
      @explosions.each do |explosion|
        if CollisionDetector.overlap?(enemy.x, enemy.y, enemy.radius, explosion.x, explosion.y, explosion.radius)
          destroy_enemy(enemy)
          break
        end
      end
    end
  end

  def destroy_enemy(enemy)
    @enemies.delete(enemy)
    @progression.record_kill
    @enemies_destroyed += 1
    @explosions.push Explosion.new(@window, enemy.x, enemy.y, @player.angle)
    @explosion_sound.play
  end

  def update_progression
    @progression.newly_unlocked.each do |weapon|
      case weapon
      when :laser   then show_unlock("You have acquired lasers (hold 'C')", Gosu::Color::AQUA)
      when :blaster then show_unlock("You have acquired the Blaster (hold 'V')", Gosu::Color::RED)
      end
    end
    @unlock_timer -= 1 if @unlock_timer > 0
    @unlock_message = nil if @unlock_timer <= 0
  end

  def show_unlock(text, color)
    @unlock_message = { text: text, color: color }
    @unlock_timer   = 180
  end

  def cleanup
    @explosions.delete_if(&:finished)
    @enemies.delete_if    { |e| e.y > @window.height + e.radius }
    @bullets.delete_if    { |b| !b.onscreen? }
    @lasers.delete_if     { |l| !l.onscreen? }
    @blasters.delete_if   { |b| !b.onscreen? }
  end

  def check_end_conditions
    if @enemies_appeared > MAX_ENEMIES
      end_game(:count_reached)
    elsif @player.y < -@player.radius
      end_game(:off_top)
    else
      @enemies.each do |enemy|
        if CollisionDetector.overlap?(@player.x, @player.y, @player.radius, enemy.x, enemy.y, enemy.radius)
          end_game(:hit_by_enemy)
          break
        end
      end
    end
  end

  def end_game(fate)
    @game_over = true
    @on_transition.call(:end, fate: fate, enemies_destroyed: @enemies_destroyed)
  end

  def draw_hud
    return unless @unlock_message
    @message_font.draw_text(@unlock_message[:text], 40, 40, 1, 1, 1, @unlock_message[:color])
  end
end
