require_relative 'projectile'

class Laser < Projectile
  SPEED  = 15
  RADIUS = 0.05

  def initialize(window, x, y, angle)
    super
    @image = Gosu::Image.new('images/laser.png')
  end

  def draw
    @image.draw(@x - @radius, @y - @radius, 1)
  end
end
