require "spec_helper"

RSpec.describe CocinaDisplay::AccessRights do
  subject(:access) { described_class.new(cocina) }

  describe "raw values" do
    let(:cocina) { {"view" => "location-based", "download" => "none", "location" => "spec"} }

    it "reads the rights" do
      expect(access).to have_attributes(view: "location-based", download: "none", location: "spec",
        location_label: "Special Collections reading room")
    end
  end

  describe "rights predicates" do
    context "dark" do
      let(:cocina) do
        {
          "view" => "dark",
          "download" => "none"
        }
      end

      it { is_expected.not_to be_viewable }
      it { is_expected.not_to be_world_access }
      it { is_expected.not_to be_stanford_access }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
      it { is_expected.to be_dark_access }
    end

    context "world view and download" do
      let(:cocina) do
        {
          "view" => "world",
          "download" => "world"
        }
      end

      it { is_expected.to be_viewable }
      it { is_expected.to be_world_viewable }
      it { is_expected.to be_world_downloadable }
      it { is_expected.to be_world_access }
      it { is_expected.to be_stanford_access }
      it { is_expected.to be_stanford_viewable }
      it { is_expected.to be_stanford_downloadable }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
    end

    context "world view, stanford only download" do
      let(:cocina) do
        {
          "view" => "world",
          "download" => "stanford"
        }
      end

      it { is_expected.to be_viewable }
      it { is_expected.to be_world_viewable }
      it { is_expected.not_to be_world_downloadable }
      it { is_expected.not_to be_world_access }
      it { is_expected.to be_stanford_viewable }
      it { is_expected.to be_stanford_downloadable }
      it { is_expected.to be_stanford_access }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
    end

    context "stanford only view and download" do
      let(:cocina) do
        {
          "view" => "stanford",
          "download" => "stanford"
        }
      end

      it { is_expected.to be_viewable }
      it { is_expected.not_to be_world_viewable }
      it { is_expected.not_to be_world_downloadable }
      it { is_expected.not_to be_world_access }
      it { is_expected.to be_stanford_viewable }
      it { is_expected.to be_stanford_downloadable }
      it { is_expected.to be_stanford_access }
      it { is_expected.to be_stanford_only_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
    end

    context "view and download at ars only" do
      let(:cocina) do
        {
          "view" => "location-based",
          "download" => "location-based",
          "location" => "ars"
        }
      end

      it { is_expected.to be_viewable }
      it { is_expected.not_to be_world_viewable }
      it { is_expected.not_to be_world_downloadable }
      it { is_expected.not_to be_world_access }
      it { is_expected.not_to be_stanford_viewable }
      it { is_expected.not_to be_stanford_downloadable }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_stanford_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.not_to be_citation_only_access }
      it { is_expected.to be_location_only_viewable }
      it { is_expected.to be_location_only_downloadable }
      it { is_expected.to be_location_only_access }
      it { is_expected.to be_viewable_at_location("ars") }
      it { is_expected.not_to be_viewable_at_location("spec") }
    end

    context "view at spec only, no download" do
      let(:cocina) do
        {
          "view" => "location-based",
          "download" => "none",
          "location" => "spec"
        }
      end

      it { is_expected.to be_viewable }
      it { is_expected.not_to be_world_viewable }
      it { is_expected.not_to be_world_downloadable }
      it { is_expected.not_to be_world_access }
      it { is_expected.not_to be_stanford_viewable }
      it { is_expected.not_to be_stanford_downloadable }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_stanford_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.to be_location_only_viewable }
      it { is_expected.not_to be_location_only_downloadable }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
      it { is_expected.to be_viewable_at_location("spec") }
      it { is_expected.not_to be_viewable_at_location("ars") }
    end

    context "citation only" do
      let(:cocina) do
        {
          "view" => "citation-only",
          "download" => "none"
        }
      end

      it { is_expected.to be_viewable }
      it { is_expected.not_to be_world_viewable }
      it { is_expected.not_to be_world_downloadable }
      it { is_expected.not_to be_world_access }
      it { is_expected.not_to be_stanford_viewable }
      it { is_expected.not_to be_stanford_downloadable }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.not_to be_stanford_access }
      it { is_expected.not_to be_location_only_viewable }
      it { is_expected.not_to be_location_only_downloadable }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.to be_citation_only_access }
    end
  end

  describe "#location_label" do
    context "with a known location" do
      let(:cocina) { {"view" => "location-based", "download" => "location-based", "location" => "spec"} }

      it { expect(access.location_label).to eq "Special Collections reading room" }
    end

    context "with an unknown location" do
      let(:cocina) { {"view" => "location-based", "download" => "location-based", "location" => "spork"} }

      it { expect(access.location_label).to be_nil }
    end

    context "without a location" do
      let(:cocina) { {"view" => "world", "download" => "world"} }

      it { expect(access.location_label).to be_nil }
    end
  end
end
