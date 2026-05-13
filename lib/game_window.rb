require_relative 'scenes/start_scene'
require_relative 'scenes/game_scene'
require_relative 'scenes/end_scene'

class GameWindow < Gosu::Window
  WINDOW_WIDTH  = 800
  WINDOW_HEIGHT = 600

  def initialize
    super(WINDOW_WIDTH, WINDOW_HEIGHT)
    self.caption = 'Sector Five'
    transition_to(:start)
  end

  def update
    @scene.update
  end

  def draw
    @scene.draw
  end

  def button_down(id)
    super
    @scene.button_down(id)
  end

  def transition_to(scene_name, fate: nil, enemies_destroyed: 0, wingman_enabled: false)
    case scene_name
    when :start then @scene = StartScene.new(self, method(:transition_to))
    when :game  then @scene = GameScene.new(self, method(:transition_to), wingman_enabled: wingman_enabled)
    when :end   then @scene = EndScene.new(self, fate, enemies_destroyed, method(:transition_to))
    end
  end
end
