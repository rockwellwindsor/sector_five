require_relative 'ship'

class Enemy < Ship
  RADIUS = 20

  def initialize(window)
    @speed = rand(1..7)
    super(window, rand(window.width - 2 * RADIUS) + RADIUS, 0, 180)
    @image = Gosu::Image.new('images/enemy.png')
  end

  def move
    @y += @speed
  end

  def draw
    @image.draw(@x - @radius, @y - @radius, 1)
  end
end
