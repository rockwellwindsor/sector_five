require_relative 'ship'

class Player < Ship
  ROTATION_SPEED = 3
  ACCELERATION   = 2
  FRICTION       = 0.9
  RADIUS         = 20

  def initialize(window)
    super(window, window.width / 2, window.height - 60, 0)
    @image = Gosu::Image.new('images/ship.png')
  end

  def go_backwards
    @velocity_x -= offset_x(@angle, ACCELERATION)
    @velocity_y -= offset_y(@angle, ACCELERATION)
  end

  def draw
    @image.draw_rot(@x, @y, 1, @angle)
  end
end
