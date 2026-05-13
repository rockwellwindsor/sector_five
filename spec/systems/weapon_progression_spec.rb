require 'systems/weapon_progression'

RSpec.describe WeaponProgression do
  subject(:progression) { WeaponProgression.new }

  describe 'bullet availability' do
    it 'is always available' do
      expect(progression.bullet_available?).to be true
    end
  end

  describe 'laser availability' do
    it 'is not available at 0 kills' do
      expect(progression.laser_available?).to be false
    end

    it 'is not available at exactly 50 kills' do
      50.times { progression.record_kill }
      expect(progression.laser_available?).to be false
    end

    it 'is available after 51 kills' do
      51.times { progression.record_kill }
      expect(progression.laser_available?).to be true
    end
  end

  describe 'blaster availability' do
    it 'is not available at exactly 150 kills' do
      150.times { progression.record_kill }
      expect(progression.blaster_available?).to be false
    end

    it 'is available after 151 kills' do
      151.times { progression.record_kill }
      expect(progression.blaster_available?).to be true
    end
  end

  describe '#record_kill' do
    it 'increments enemies_destroyed' do
      3.times { progression.record_kill }
      expect(progression.enemies_destroyed).to eq(3)
    end
  end

  describe '#newly_unlocked' do
    it 'returns empty when nothing has unlocked' do
      10.times { progression.record_kill }
      expect(progression.newly_unlocked).to be_empty
    end

    it 'returns :laser the first time the laser threshold is crossed' do
      51.times { progression.record_kill }
      expect(progression.newly_unlocked).to include(:laser)
    end

    it 'does not return :laser again on subsequent calls' do
      51.times { progression.record_kill }
      progression.newly_unlocked
      expect(progression.newly_unlocked).not_to include(:laser)
    end

    it 'returns :blaster the first time the blaster threshold is crossed' do
      151.times { progression.record_kill }
      expect(progression.newly_unlocked).to include(:blaster)
    end

    it 'does not return :blaster again on subsequent calls' do
      151.times { progression.record_kill }
      progression.newly_unlocked
      expect(progression.newly_unlocked).not_to include(:blaster)
    end
  end
end
