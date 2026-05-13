module FormationKeeper
  def self.compute_target(player_x, player_y, offset_x, offset_y, screen_width, screen_height, radius)
    target_x = (player_x + offset_x).clamp(radius, screen_width  - radius)
    target_y = (player_y + offset_y).clamp(radius, screen_height - radius)
    [target_x, target_y]
  end
end
