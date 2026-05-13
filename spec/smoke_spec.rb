RSpec.describe 'smoke test' do
  it 'runs' do
    expect(1 + 1).to eq(2)
  end

  it 'provides a MockWindow for specs that need window dimensions' do
    window = MockWindow.new
    expect(window.width).to eq(640)
    expect(window.height).to eq(480)
  end
end
