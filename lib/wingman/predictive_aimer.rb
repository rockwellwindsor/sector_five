module PredictiveAimer
  def self.lead_angle(shooter_x:, shooter_y:, target_x:, target_y:, target_vx:, target_vy:, projectile_speed:)
    dx = target_x - shooter_x
    dy = target_y - shooter_y

    a = target_vx**2 + target_vy**2 - projectile_speed**2
    b = 2 * (dx * target_vx + dy * target_vy)
    c = dx**2 + dy**2

    t = solve_for_intercept_time(a, b, c)
    return nil if t.nil?

    intercept_x = target_x + target_vx * t
    intercept_y = target_y + target_vy * t

    angle_rad = Math.atan2(intercept_x - shooter_x, -(intercept_y - shooter_y))
    angle_rad * 180 / Math::PI
  end

  def self.solve_for_intercept_time(a, b, c)
    if a.abs < 1e-6
      t = b.abs < 1e-6 ? nil : -c.to_f / b
      return (t && t > 0) ? t : nil
    end

    discriminant = b**2 - 4 * a * c
    return nil if discriminant < 0

    sqrt_d = Math.sqrt(discriminant)
    t1 = (-b + sqrt_d) / (2 * a)
    t2 = (-b - sqrt_d) / (2 * a)

    candidates = [t1, t2].select { |t| t > 1e-6 }
    candidates.min
  end

  private_class_method :solve_for_intercept_time
end
