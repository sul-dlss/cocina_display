require "spec_helper"

RSpec.describe CocinaDisplay::Structural::FileAccess do
  subject(:access) { described_class.new(cocina) }

  requesters = {
    anonymous: CocinaDisplay::Requester.anonymous,
    stanford: CocinaDisplay::Requester.stanford,
    at_spec: CocinaDisplay::Requester.new(stanford: false, locations: ["spec"]),
    at_music: CocinaDisplay::Requester.new(stanford: false, locations: ["music"]),
    stanford_at_spec: CocinaDisplay::Requester.new(stanford: true, locations: ["spec"])
  }

  # Each rights combination Cocina allows, with the requesters who are granted each right.
  # The rules follow stacks' CocinaAbility.
  [
    {view: "world", download: "world", view_requirement: :none, download_requirement: :none,
     viewable_by: requesters.keys, downloadable_by: requesters.keys},
    {view: "world", download: "stanford", view_requirement: :none, download_requirement: :stanford_login,
     viewable_by: requesters.keys, downloadable_by: [:stanford, :stanford_at_spec]},
    {view: "world", download: "location-based", location: "spec", view_requirement: :none, download_requirement: :location,
     viewable_by: requesters.keys, downloadable_by: [:at_spec, :stanford_at_spec]},
    {view: "world", download: "none", view_requirement: :none, download_requirement: :unavailable,
     viewable_by: requesters.keys, downloadable_by: []},
    {view: "stanford", download: "stanford", view_requirement: :stanford_login, download_requirement: :stanford_login,
     viewable_by: [:stanford, :stanford_at_spec], downloadable_by: [:stanford, :stanford_at_spec]},
    {view: "stanford", download: "location-based", location: "spec", view_requirement: :stanford_login, download_requirement: :location,
     viewable_by: [:stanford, :stanford_at_spec], downloadable_by: [:at_spec, :stanford_at_spec]},
    {view: "stanford", download: "none", view_requirement: :stanford_login, download_requirement: :unavailable,
     viewable_by: [:stanford, :stanford_at_spec], downloadable_by: []},
    {view: "location-based", download: "location-based", location: "spec", view_requirement: :location, download_requirement: :location,
     viewable_by: [:at_spec, :stanford_at_spec], downloadable_by: [:at_spec, :stanford_at_spec]},
    {view: "location-based", download: "none", location: "spec", view_requirement: :location, download_requirement: :unavailable,
     viewable_by: [:at_spec, :stanford_at_spec], downloadable_by: []},
    {view: "citation-only", download: "none", view_requirement: :unavailable, download_requirement: :unavailable,
     viewable_by: [], downloadable_by: []},
    {view: "dark", download: "none", view_requirement: :unavailable, download_requirement: :unavailable,
     viewable_by: [], downloadable_by: []}
  ].each do |row|
    context "with view #{row[:view]} and download #{row[:download]}" do
      let(:cocina) { {"view" => row[:view], "download" => row[:download], "location" => row[:location]} }

      it "has the expected requirements" do
        expect(access.view_requirement).to eq row[:view_requirement]
        expect(access.download_requirement).to eq row[:download_requirement]
      end

      requesters.each do |name, requester|
        it "is #{"not " unless row[:viewable_by].include?(name)}viewable and " \
           "#{"not " unless row[:downloadable_by].include?(name)}downloadable by #{name}" do
          expect(access.viewable_by?(requester)).to eq row[:viewable_by].include?(name)
          expect(access.downloadable_by?(requester)).to eq row[:downloadable_by].include?(name)
        end
      end
    end
  end

  describe "raw values" do
    let(:cocina) do
      {"view" => "location-based", "download" => "none", "location" => "spec"}
    end

    it "reads the file's rights" do
      expect(access).to have_attributes(view: "location-based", download: "none", location: "spec",
        location_label: "Special Collections reading room")
    end
  end

  describe "#location_label" do
    let(:cocina) { {"view" => "world", "download" => "world"} }

    it "is nil without a location" do
      expect(access.location_label).to be_nil
    end

    context "with an unknown location code" do
      let(:cocina) { {"view" => "location-based", "download" => "none", "location" => "spork"} }

      it "is nil" do
        expect(access.location_label).to be_nil
      end
    end
  end
end
