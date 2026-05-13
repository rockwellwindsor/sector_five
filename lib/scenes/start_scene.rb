class StartScene
  def initialize(window, on_transition)
    @window          = window
    @on_transition   = on_transition
    @wingman_enabled = false
    @background      = Gosu::Image.new('images/start_screen.png')
    @font            = Gosu::Font.new(24)
    @music           = Gosu::Song.new('sounds/Lost Frontier.ogg')
    @music.play(true)
  end

  def update; end

  def draw
    @background.draw(0, 0, 0)
    @font.draw_text(
      "Press W to toggle wingman: #{@wingman_enabled ? 'ON' : 'OFF'}",
      20, @window.height - 60, 1, 1, 1,
      @wingman_enabled ? Gosu::Color::AQUA : Gosu::Color::WHITE
    )
    @font.draw_text('Press SPACE to start', 20, @window.height - 30, 1, 1, 1, Gosu::Color::WHITE)
  end

  def button_down(id)
    case id
    when Gosu::KbW     then @wingman_enabled = !@wingman_enabled
    when Gosu::KbSpace then @on_transition.call(:game, wingman_enabled: @wingman_enabled)
    end
  end
end
