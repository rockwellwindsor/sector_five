class WingmanStateMachine
  ENGAGEMENT_RANGE    = 200
  COLLISION_RANGE     = 60
  FORMATION_THRESHOLD = 30

  attr_reader :state

  def initialize
    @state = :escorting
  end

  def tick(wingman_x:, wingman_y:, player_x:, player_y:, formation_x:, formation_y:, enemies:)
    if collision_threat?(wingman_x, wingman_y, enemies)
      @state = :evading
    elsif @state == :evading
      @state = :returning
    elsif @state == :returning
      @state = :escorting if in_formation?(wingman_x, wingman_y, formation_x, formation_y)
    elsif @state == :escorting
      @state = :engaging if enemy_in_range?(wingman_x, wingman_y, enemies, ENGAGEMENT_RANGE)
    elsif @state == :engaging
      @state = :escorting unless enemy_in_range?(wingman_x, wingman_y, enemies, ENGAGEMENT_RANGE)
    end
  end

  private

  def collision_threat?(wx, wy, enemies)
    enemy_in_range?(wx, wy, enemies, COLLISION_RANGE)
  end

  def enemy_in_range?(wx, wy, enemies, range)
    enemies.any? { |e| distance(wx, wy, e.x, e.y) < range }
  end

  def in_formation?(wx, wy, fx, fy)
    distance(wx, wy, fx, fy) < FORMATION_THRESHOLD
  end

  def distance(x1, y1, x2, y2)
    Math.sqrt((x2 - x1)**2 + (y2 - y1)**2)
  end
end
