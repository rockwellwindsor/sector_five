require 'systems/collision_detector'

RSpec.describe CollisionDetector do
  describe '.overlap?' do
    it 'returns true when circles clearly overlap' do
      expect(CollisionDetector.overlap?(0, 0, 10, 5, 0, 10)).to be true
    end

    it 'returns false when circles are clearly apart' do
      expect(CollisionDetector.overlap?(0, 0, 5, 20, 0, 5)).to be false
    end

    it 'returns false when circles touch exactly (original uses strict less-than)' do
      expect(CollisionDetector.overlap?(0, 0, 5, 10, 0, 5)).to be false
    end

    it 'returns true when one circle is fully inside the other' do
      expect(CollisionDetector.overlap?(0, 0, 20, 1, 0, 3)).to be true
    end

    it 'works across both axes' do
      expect(CollisionDetector.overlap?(0, 0, 5, 3, 4, 5)).to be true   # distance = 5, sum = 10
      expect(CollisionDetector.overlap?(0, 0, 2, 3, 4, 2)).to be false  # distance = 5, sum = 4
    end

    it 'returns true when circles are at the same position' do
      expect(CollisionDetector.overlap?(10, 20, 5, 10, 20, 5)).to be true
    end
  end
end
