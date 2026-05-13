class StartScene
  def initialize(window, on_transition)
    @on_transition = on_transition
    @background    = Gosu::Image.new('images/start_screen.png')
    @music         = Gosu::Song.new('sounds/Lost Frontier.ogg')
    @music.play(true)
  end

  def update; end

  def draw
    @background.draw(0, 0, 0)
  end

  def button_down(id)
    @on_transition.call(:game)
  end
end
