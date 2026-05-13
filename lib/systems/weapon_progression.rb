class WeaponProgression
  LASER_THRESHOLD   = 50
  BLASTER_THRESHOLD = 150

  attr_reader :enemies_destroyed

  def initialize
    @enemies_destroyed = 0
    @notified = []
  end

  def record_kill
    @enemies_destroyed += 1
  end

  def bullet_available?  = true
  def laser_available?   = @enemies_destroyed > LASER_THRESHOLD
  def blaster_available? = @enemies_destroyed > BLASTER_THRESHOLD

  def newly_unlocked
    unlocked = []
    if laser_available? && !@notified.include?(:laser)
      @notified << :laser
      unlocked << :laser
    end
    if blaster_available? && !@notified.include?(:blaster)
      @notified << :blaster
      unlocked << :blaster
    end
    unlocked
  end
end
