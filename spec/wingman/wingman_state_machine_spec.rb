require 'wingman/wingman_state_machine'

RSpec.describe WingmanStateMachine do
  EnemyStub = Struct.new(:x, :y, :velocity_x, :velocity_y)

  let(:sm) { WingmanStateMachine.new }

  # Wingman starts at its formation slot (player_x - 80, player_y)
  let(:wingman_x)    { 400 }
  let(:wingman_y)    { 400 }
  let(:player_x)     { 480 }
  let(:player_y)     { 400 }
  let(:formation_x)  { 400 }
  let(:formation_y)  { 400 }

  def tick(enemies: [], wx: wingman_x, wy: wingman_y, fx: formation_x, fy: formation_y)
    sm.tick(
      wingman_x: wx, wingman_y: wy,
      player_x: player_x, player_y: player_y,
      formation_x: fx, formation_y: fy,
      enemies: enemies
    )
  end

  describe 'initial state' do
    it 'starts in :escorting' do
      expect(sm.state).to eq(:escorting)
    end
  end

  describe 'ESCORTING → ENGAGING' do
    it 'transitions when an enemy is within engagement range' do
      enemy = EnemyStub.new(550, 400, 0, 5) # 150px away — within 200px range
      tick(enemies: [enemy])
      expect(sm.state).to eq(:engaging)
    end

    it 'stays escorting when all enemies are out of range' do
      enemy = EnemyStub.new(100, 0, 0, 5) # ~500px away — outside range
      tick(enemies: [enemy])
      expect(sm.state).to eq(:escorting)
    end

    it 'stays escorting with no enemies' do
      tick
      expect(sm.state).to eq(:escorting)
    end
  end

  describe 'ENGAGING → ESCORTING' do
    it 'transitions back when no enemies remain in range' do
      tick(enemies: [EnemyStub.new(550, 400, 0, 5)])
      expect(sm.state).to eq(:engaging)

      tick(enemies: [])
      expect(sm.state).to eq(:escorting)
    end
  end

  describe 'ANY STATE → EVADING (collision threat takes priority)' do
    it 'jumps to evading from escorting when an enemy is within collision range' do
      imminent = EnemyStub.new(430, 400, 0, 5) # 30px away — within 60px collision range
      tick(enemies: [imminent])
      expect(sm.state).to eq(:evading)
    end

    it 'jumps to evading from engaging when a collision threat appears' do
      tick(enemies: [EnemyStub.new(550, 400, 0, 5)])
      expect(sm.state).to eq(:engaging)

      tick(enemies: [EnemyStub.new(430, 400, 0, 5)])
      expect(sm.state).to eq(:evading)
    end
  end

  describe 'EVADING → RETURNING' do
    it 'transitions to returning when the collision threat clears' do
      tick(enemies: [EnemyStub.new(430, 400, 0, 5)])
      expect(sm.state).to eq(:evading)

      tick(enemies: [])
      expect(sm.state).to eq(:returning)
    end
  end

  describe 'RETURNING → ESCORTING' do
    before do
      tick(enemies: [EnemyStub.new(430, 400, 0, 5)]) # → evading
      tick(enemies: []) # → returning
      expect(sm.state).to eq(:returning)
    end

    it 'transitions to escorting when back in the formation slot' do
      tick(wx: formation_x, wy: formation_y) # wingman at formation position
      expect(sm.state).to eq(:escorting)
    end

    it 'stays returning when not yet back in formation' do
      tick(wx: formation_x + 100, wy: formation_y) # still far from slot
      expect(sm.state).to eq(:returning)
    end
  end
end
