require "spec_helper"

RSpec.describe CocinaDisplay::Requester do
  it "builds an anonymous requester" do
    expect(described_class.anonymous).to have_attributes(stanford?: false, locations: [])
  end

  it "builds a Stanford requester" do
    expect(described_class.stanford).to have_attributes(stanford?: true, locations: [])
  end

  it "knows which locations the requester is at" do
    requester = described_class.new(stanford: false, locations: ["spec"])
    expect(requester.at_location?("spec")).to be true
    expect(requester.at_location?("music")).to be false
  end
end
