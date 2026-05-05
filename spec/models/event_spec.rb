require "rails_helper"

RSpec.describe Event, type: :model do
  it "validates required fields" do
    event = described_class.new

    expect(event).not_to be_valid
    expect(event.errors[:title]).to include("can't be blank")
    expect(event.errors[:date]).to include("can't be blank")
    expect(event.errors[:external_id]).to include("can't be blank")
  end
end
