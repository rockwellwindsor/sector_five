require 'entities/projectile'

# Concrete subclass used only in tests — no Gosu image loading
class TestProjectile < Projectile
  SPEED  = 5
  RADIUS = 3
end

RSpec.describe Projectile do
  let(:window)     { MockWindow.new }  # width=640, height=480
  let(:projectile) { TestProjectile.new(window, 320, 240, 0) }

  describe '#initialize' do
    it 'sets x and y from arguments' do
      expect(projectile.x).to eq(320)
      expect(projectile.y).to eq(240)
    end

    it 'sets radius from the subclass constant' do
      expect(projectile.radius).to eq(3)
    end
  end

  describe '#move' do
    context 'facing up (angle 0)' do
      it 'decreases y by SPEED' do
        projectile.move
        expect(projectile.y).to be_within(0.001).of(235)
      end

      it 'leaves x unchanged' do
        projectile.move
        expect(projectile.x).to be_within(0.001).of(320)
      end
    end

    context 'facing right (angle 90)' do
      let(:projectile) { TestProjectile.new(window, 320, 240, 90) }

      it 'increases x by SPEED' do
        projectile.move
        expect(projectile.x).to be_within(0.001).of(325)
      end

      it 'leaves y unchanged' do
        projectile.move
        expect(projectile.y).to be_within(0.001).of(240)
      end
    end

    context 'facing down (angle 180)' do
      let(:projectile) { TestProjectile.new(window, 320, 240, 180) }

      it 'increases y by SPEED' do
        projectile.move
        expect(projectile.y).to be_within(0.001).of(245)
      end
    end

    it 'accumulates position correctly over multiple ticks' do
      3.times { projectile.move }
      expect(projectile.y).to be_within(0.001).of(225)
    end
  end

  describe '#onscreen?' do
    it 'returns true when in the middle of the screen' do
      expect(projectile.onscreen?).to be true
    end

    it 'returns false when off the left edge' do
      p = TestProjectile.new(window, -4, 240, 0)
      expect(p.onscreen?).to be false
    end

    it 'returns false when off the right edge' do
      p = TestProjectile.new(window, 644, 240, 0)
      expect(p.onscreen?).to be false
    end

    it 'returns false when off the top edge' do
      p = TestProjectile.new(window, 320, -4, 0)
      expect(p.onscreen?).to be false
    end

    it 'returns false when off the bottom edge' do
      p = TestProjectile.new(window, 320, 484, 0)
      expect(p.onscreen?).to be false
    end

    it 'returns true when within the radius buffer at the edge' do
      p = TestProjectile.new(window, -2, 240, 0)  # -radius < -2 < 0
      expect(p.onscreen?).to be true
    end
  end
end
