require 'wingman/formation_keeper'

RSpec.describe FormationKeeper do
  let(:screen_width)  { 800 }
  let(:screen_height) { 600 }
  let(:radius)        { 20 }

  describe '.compute_target' do
    context 'player in open space' do
      it 'returns player position plus the offset' do
        x, y = FormationKeeper.compute_target(400, 300, -80, 0, screen_width, screen_height, radius)
        expect(x).to eq(320)
        expect(y).to eq(300)
      end

      it 'applies vertical offset correctly' do
        x, y = FormationKeeper.compute_target(400, 300, 0, 40, screen_width, screen_height, radius)
        expect(x).to eq(400)
        expect(y).to eq(340)
      end
    end

    context 'player near the left edge' do
      it 'clamps target x to radius' do
        x, _y = FormationKeeper.compute_target(50, 300, -80, 0, screen_width, screen_height, radius)
        expect(x).to eq(radius)
      end
    end

    context 'player near the right edge' do
      it 'clamps target x to screen_width - radius' do
        x, _y = FormationKeeper.compute_target(750, 300, 80, 0, screen_width, screen_height, radius)
        expect(x).to eq(screen_width - radius)
      end
    end

    context 'player near the top edge' do
      it 'clamps target y to radius' do
        _x, y = FormationKeeper.compute_target(400, 30, 0, -80, screen_width, screen_height, radius)
        expect(y).to eq(radius)
      end
    end

    context 'player near the bottom edge' do
      it 'clamps target y to screen_height - radius' do
        _x, y = FormationKeeper.compute_target(400, 570, 0, 80, screen_width, screen_height, radius)
        expect(y).to eq(screen_height - radius)
      end
    end
  end
end
