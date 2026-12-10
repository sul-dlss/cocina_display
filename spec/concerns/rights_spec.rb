require "spec_helper"

RSpec.describe CocinaDisplay::CocinaRecord do
  let(:cocina_access) { {} }
  let(:cocina_json) { {"access" => cocina_access}.to_json }
  subject(:record) { described_class.from_json(cocina_json) }

  describe "#access" do
    let(:cocina_access) { {"view" => "location-based", "download" => "none", "location" => "spec"} }

    it "returns the object's access rights" do
      expect(record.access).to be_a(CocinaDisplay::ObjectAccess).and(have_attributes(
        view: "location-based", download: "none", location: "spec"
      ))
    end

    it "delegates the deprecated rights methods" do
      expect(record).to have_attributes(view_rights: "location-based", download_rights: "none",
        location_rights: "spec", location_label: "Special Collections reading room")
      expect(record).to be_location_only_viewable
    end
  end
end
