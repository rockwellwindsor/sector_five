require_relative '../entities/credit'

class EndScene
  def initialize(window, fate, enemies_destroyed, on_transition)
    @window        = window
    @on_transition = on_transition
    @message_font  = Gosu::Font.new(28)

    case fate
    when :count_reached
      @message   = "You made it! You destroyed #{enemies_destroyed} ships."
      @message_2 = "and #{1000 - enemies_destroyed.to_i} reached your base."
    when :hit_by_enemy
      @message   = "You collided with an enemy ship and died."
      @message_2 = "But you took #{enemies_destroyed} of those damn dirty aliens out with you."
    when :off_top
      @message   = "You got too close to the enemy MotherShip and have been killed."
      @message_2 = "But you took #{enemies_destroyed} of those damn dirty aliens out with you."
    end

    @bottom_message = "Press P to play again, or Q to quit"
    @credits = []
    y = 700
    File.open('credits.txt').each do |line|
      @credits.push Credit.new(window, line.chomp, 100, y)
      y += 30
    end

    @music = Gosu::Song.new('sounds/FromHere.ogg')
    @music.play(true)
  end

  def update
    @credits.each(&:move)
    @credits.each(&:reset) if @credits.last.y < 150
  end

  def draw
    Gosu.clip_to(50, 140, 700, 360) { @credits.each(&:draw) }
    Gosu.draw_line(0, 140, Gosu::Color::RED, @window.width, 140, Gosu::Color::RED, 1)
    @message_font.draw_text(@message,        40,  40, 1, 1, 1, Gosu::Color::FUCHSIA)
    @message_font.draw_text(@message_2,      40,  75, 1, 1, 1, Gosu::Color::FUCHSIA)
    Gosu.draw_line(0, 500, Gosu::Color::RED, @window.width, 500, Gosu::Color::RED, 1)
    @message_font.draw_text(@bottom_message, 180, 540, 1, 1, 1, Gosu::Color::AQUA)
  end

  def button_down(id)
    case id
    when Gosu::KbP then @on_transition.call(:game)
    when Gosu::KbQ then @window.close
    end
  end
end
