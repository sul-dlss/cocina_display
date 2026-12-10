require "spec_helper"

RSpec.describe CocinaDisplay::ObjectAccess do
  subject(:access) { described_class.new(cocina) }

  describe "collection rights" do
    context "world-viewable collection" do
      let(:cocina) { {"view" => "world"} }

      it { is_expected.to be_viewable }
      it { is_expected.to be_world_viewable }
      it { is_expected.not_to be_world_downloadable }
      it { is_expected.to be_world_access }
      it { is_expected.to be_stanford_viewable }
      it { is_expected.not_to be_stanford_downloadable }
      it { is_expected.to be_stanford_access }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_dark_access }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
    end

    context "dark collection" do
      let(:cocina) { {"view" => "dark"} }

      it { is_expected.not_to be_viewable }
      it { is_expected.not_to be_world_access }
      it { is_expected.not_to be_stanford_access }
      it { is_expected.not_to be_stanford_only_access }
      it { is_expected.not_to be_location_only_access }
      it { is_expected.not_to be_citation_only_access }
      it { is_expected.to be_dark_access }
    end
  end

  it "leaves download decisions to files" do
    expect(described_class.new({"view" => "world", "download" => "world"}))
      .not_to respond_to(:downloadable?, :downloadable_by?, :download_requirement)
  end

  describe "item rights" do
    let(:cocina) { {"view" => "world", "download" => "stanford"} }

    it { is_expected.not_to be_world_access }
    it { is_expected.to be_stanford_access }
  end

  describe "embargo" do
    context "with a release date in the future" do
      let(:cocina) { {"view" => "dark", "embargo" => {"releaseDate" => 1.year.from_now.iso8601}} }

      it { is_expected.to be_embargoed }
      it { expect(access.embargo_release_date).to eq 1.year.from_now.to_date }
    end

    context "with a release date in the past" do
      let(:cocina) { {"view" => "world", "embargo" => {"releaseDate" => "2020-01-01T00:00:00.000+00:00"}} }

      it { is_expected.not_to be_embargoed }
      it { expect(access.embargo_release_date).to eq Date.new(2020, 1, 1) }
    end

    context "without an embargo" do
      let(:cocina) { {"view" => "world"} }

      it { is_expected.not_to be_embargoed }
      it { expect(access.embargo_release_date).to be_nil }
    end
  end
end
