class Projectile
  attr_reader :x, :y, :radius

  def initialize(window, x, y, angle)
    @window    = window
    @x         = x
    @y         = y
    @direction = angle
    @radius    = self.class::RADIUS
  end

  def move
    @x += offset_x(@direction, self.class::SPEED)
    @y += offset_y(@direction, self.class::SPEED)
  end

  def onscreen?
    @x > -@radius && @x < @window.width  + @radius &&
    @y > -@radius && @y < @window.height + @radius
  end

  private

  def offset_x(angle, dist) =  Math.sin(angle * Math::PI / 180) * dist
  def offset_y(angle, dist) = -Math.cos(angle * Math::PI / 180) * dist
end
