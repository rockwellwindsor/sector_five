require_relative 'projectile'

class Bullet < Projectile
  SPEED  = 5
  RADIUS = 3

  def initialize(window, x, y, angle)
    super
    @image = Gosu::Image.new('images/bullet.png')
  end

  def draw
    @image.draw(@x - @radius, @y - @radius, 1)
  end
end
