require_relative 'projectile'

class Blaster < Projectile
  SPEED  = 20
  RADIUS = 5

  def initialize(window, x, y, angle)
    super
    @image = Gosu::Image.new('images/blaster.png')
  end

  def draw
    @image.draw(@x - @radius, @y - @radius, 1)
  end
end
