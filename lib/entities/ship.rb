class Ship
  attr_reader :x, :y, :angle, :radius

  def initialize(window, x, y, angle)
    @window     = window
    @x          = x
    @y          = y
    @angle      = angle
    @radius     = self.class::RADIUS
    @velocity_x = 0
    @velocity_y = 0
  end

  def turn_left
    @angle -= self.class::ROTATION_SPEED
  end

  def turn_right
    @angle += self.class::ROTATION_SPEED
  end

  def accelerate
    @velocity_x += offset_x(@angle, self.class::ACCELERATION)
    @velocity_y += offset_y(@angle, self.class::ACCELERATION)
  end

  def move
    @x += @velocity_x
    @y += @velocity_y
    @velocity_x *= self.class::FRICTION
    @velocity_y *= self.class::FRICTION

    if @x > @window.width - @radius
      @velocity_x = 0
      @x = @window.width - @radius
    end
    if @x < @radius
      @velocity_x = 0
      @x = @radius
    end
    if @y > @window.height - @radius
      @velocity_y = 0
      @y = @window.height - @radius
    end
  end

  private

  def offset_x(angle, dist) =  Math.sin(angle * Math::PI / 180) * dist
  def offset_y(angle, dist) = -Math.cos(angle * Math::PI / 180) * dist
end
