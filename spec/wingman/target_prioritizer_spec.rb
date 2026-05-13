require 'wingman/target_prioritizer'

RSpec.describe TargetPrioritizer do
  # Lightweight stand-in — no Gosu required
  EnemyDouble = Struct.new(:x, :y, :velocity_x, :velocity_y)

  let(:player_x) { 400 }
  let(:player_y) { 540 }

  describe '.rank' do
    it 'returns an empty array when there are no enemies' do
      expect(TargetPrioritizer.rank([], player_x, player_y)).to eq([])
    end

    it 'returns the single enemy when there is only one' do
      enemy = EnemyDouble.new(400, 100, 0, 5)
      expect(TargetPrioritizer.rank([enemy], player_x, player_y)).to eq([enemy])
    end

    context 'proximity' do
      it 'ranks a closer enemy above a farther one when trajectories are equal' do
        near = EnemyDouble.new(400, 300, 0, 5)  # 240px away
        far  = EnemyDouble.new(400, 100, 0, 5)  # 440px away
        ranked = TargetPrioritizer.rank([far, near], player_x, player_y)
        expect(ranked.first).to eq(near)
      end
    end

    context 'trajectory' do
      it 'ranks an enemy heading toward the player above one heading away' do
        toward = EnemyDouble.new(400, 200, 0,  7)   # moving down toward player
        away   = EnemyDouble.new(400, 200, 0, -7)   # moving up away from player
        ranked = TargetPrioritizer.rank([away, toward], player_x, player_y)
        expect(ranked.first).to eq(toward)
      end

      it 'ranks an enemy on a direct collision course highest' do
        on_course  = EnemyDouble.new(400, 200, 0,  7)  # straight down, same x as player
        off_course = EnemyDouble.new(200, 200, 7,  0)  # moving right, away from player
        ranked = TargetPrioritizer.rank([off_course, on_course], player_x, player_y)
        expect(ranked.first).to eq(on_course)
      end
    end
  end
end
