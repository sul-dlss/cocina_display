# frozen_string_literal: true

require "spec_helper"

RSpec.describe CocinaDisplay::Source do
  subject { described_class.new(cocina) }

  # Source of a Dewey classification subject; MODS <classification authority="ddc" edition="11">
  let(:cocina) { {"code" => "ddc", "version" => "11"} }

  describe "#version" do
    it "returns the version of the source" do
      expect(subject.version).to eq("11")
    end
  end
end
