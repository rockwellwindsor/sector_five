module TargetPrioritizer
  def self.rank(enemies, player_x, player_y)
    enemies.sort_by { |enemy| -score(enemy, player_x, player_y) }
  end

  def self.score(enemy, player_x, player_y)
    distance          = Math.sqrt((player_x - enemy.x)**2 + (player_y - enemy.y)**2)
    distance_score    = 1.0 / (1.0 + distance)
    trajectory_score  = compute_trajectory_score(enemy, player_x, player_y)
    distance_score + trajectory_score
  end

  def self.compute_trajectory_score(enemy, player_x, player_y)
    vx = enemy.velocity_x
    vy = enemy.velocity_y
    velocity_magnitude = Math.sqrt(vx**2 + vy**2)
    return 0.5 if velocity_magnitude.zero?

    to_player_x = player_x - enemy.x
    to_player_y = player_y - enemy.y
    to_player_magnitude = Math.sqrt(to_player_x**2 + to_player_y**2)
    return 0.5 if to_player_magnitude.zero?

    dot = (vx * to_player_x + vy * to_player_y) / (velocity_magnitude * to_player_magnitude)
    (dot + 1.0) / 2.0
  end

  private_class_method :score, :compute_trajectory_score
end
