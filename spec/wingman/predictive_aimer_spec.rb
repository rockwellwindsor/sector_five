require 'wingman/predictive_aimer'

RSpec.describe PredictiveAimer do
  describe '.lead_angle' do
    context 'stationary target' do
      it 'returns 0 degrees for a target directly above' do
        angle = PredictiveAimer.lead_angle(
          shooter_x: 400, shooter_y: 400,
          target_x: 400, target_y: 200,
          target_vx: 0,  target_vy: 0,
          projectile_speed: 10
        )
        expect(angle).to be_within(0.01).of(0.0)
      end

      it 'returns 90 degrees for a target directly to the right' do
        angle = PredictiveAimer.lead_angle(
          shooter_x: 0, shooter_y: 0,
          target_x: 100, target_y: 0,
          target_vx: 0,  target_vy: 0,
          projectile_speed: 10
        )
        expect(angle).to be_within(0.01).of(90.0)
      end

      it 'returns 180 degrees for a target directly below' do
        angle = PredictiveAimer.lead_angle(
          shooter_x: 0, shooter_y: 0,
          target_x: 0,   target_y: 200,
          target_vx: 0,  target_vy: 0,
          projectile_speed: 10
        )
        expect(angle).to be_within(0.01).of(180.0)
      end
    end

    context 'moving target' do
      it 'leads a target moving right — fires right of the targets current position' do
        # Target straight below, moving right → intercept point is below-and-right → angle < 180
        angle = PredictiveAimer.lead_angle(
          shooter_x: 0, shooter_y: 0,
          target_x: 0,  target_y: 200,
          target_vx: 5, target_vy: 0,
          projectile_speed: 20
        )
        expect(angle).to be < 180.0
        expect(angle).to be > 90.0
      end

      it 'intercepts a horizontally moving target at the correct angle' do
        # Shooter at origin, target at (100, 0) moving right at 10, projectile speed 50
        # Intercept at (125, 0) in t=2.5 → still angle 90 (to the right)
        angle = PredictiveAimer.lead_angle(
          shooter_x: 0,   shooter_y: 0,
          target_x: 100,  target_y: 0,
          target_vx: 10,  target_vy: 0,
          projectile_speed: 50
        )
        expect(angle).to be_within(0.01).of(90.0)
      end
    end

    context 'no solution' do
      it 'returns nil when the target is moving faster than the projectile can intercept' do
        angle = PredictiveAimer.lead_angle(
          shooter_x: 0,    shooter_y: 0,
          target_x: 1000,  target_y: 0,
          target_vx: 100,  target_vy: 0,
          projectile_speed: 5
        )
        expect(angle).to be_nil
      end
    end
  end
end
