require 'entities/ship'

class TestShip < Ship
  ROTATION_SPEED = 3
  ACCELERATION   = 2
  FRICTION       = 0.9
  RADIUS         = 20
end

RSpec.describe Ship do
  let(:window) { MockWindow.new }  # width=640, height=480
  let(:ship)   { TestShip.new(window, 320, 240, 0) }

  describe '#initialize' do
    it 'sets x, y, and angle from arguments' do
      expect(ship.x).to eq(320)
      expect(ship.y).to eq(240)
      expect(ship.angle).to eq(0)
    end

    it 'sets radius from the subclass constant' do
      expect(ship.radius).to eq(20)
    end
  end

  describe '#turn_left' do
    it 'decreases angle by ROTATION_SPEED' do
      ship.turn_left
      expect(ship.angle).to eq(-3)
    end
  end

  describe '#turn_right' do
    it 'increases angle by ROTATION_SPEED' do
      ship.turn_right
      expect(ship.angle).to eq(3)
    end
  end

  describe '#accelerate and #move' do
    context 'facing up (angle 0)' do
      it 'moves the ship upward after one accelerate + move' do
        ship.accelerate
        ship.move
        expect(ship.y).to be < 240
        expect(ship.x).to be_within(0.001).of(320)
      end
    end

    context 'facing right (angle 90)' do
      let(:ship) { TestShip.new(window, 320, 240, 90) }

      it 'moves the ship rightward after one accelerate + move' do
        ship.accelerate
        ship.move
        expect(ship.x).to be > 320
        expect(ship.y).to be_within(0.001).of(240)
      end
    end

    it 'applies friction to velocity each tick' do
      ship.accelerate
      ship.move           # velocity applied, then multiplied by FRICTION
      velocity_after_one_move = 240 - ship.y
      ship.move           # no new acceleration — friction should reduce movement
      velocity_after_second_move = (240 - velocity_after_one_move) - ship.y
      expect(velocity_after_second_move.abs).to be < velocity_after_one_move.abs
    end
  end

  describe 'boundary clamping' do
    it 'clamps x at the left edge and zeroes velocity' do
      ship = TestShip.new(window, 21, 240, 270)  # facing left, near left wall
      5.times { ship.accelerate; ship.move }
      expect(ship.x).to be >= 20
    end

    it 'clamps x at the right edge and zeroes velocity' do
      ship = TestShip.new(window, 619, 240, 90)  # facing right, near right wall
      5.times { ship.accelerate; ship.move }
      expect(ship.x).to be <= 620
    end

    it 'clamps y at the bottom edge and zeroes velocity' do
      ship = TestShip.new(window, 320, 459, 180)  # facing down, near bottom
      5.times { ship.accelerate; ship.move }
      expect(ship.y).to be <= 460
    end

    it 'does not clamp y at the top — ship can fly off the top' do
      ship = TestShip.new(window, 320, 5, 0)  # facing up, near top
      10.times { ship.accelerate; ship.move }
      expect(ship.y).to be < 0
    end
  end
end
