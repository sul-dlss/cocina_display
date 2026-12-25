require "spec_helper"

RSpec.describe CocinaDisplay::CocinaRecord do
  let(:cocina_access) { {} }
  let(:cocina_json) { {"access" => cocina_access}.to_json }
  subject(:record) { described_class.from_json(cocina_json) }

  describe "#use_and_reproduction_display_data" do
    let(:cocina_access) do
      {
        "useAndReproductionStatement" => "Available for use in research, teaching, and private study."
      }
    end

    it "returns the use and reproduction display data" do
      expect(record.use_and_reproduction_display_data).to contain_exactly(
        be_a(CocinaDisplay::DisplayData).and(have_attributes(
          values: ["Available for use in research, teaching, and private study."],
          label: "Use and reproduction"
        ))
      )
    end

    context "when the use and reproduction statement is empty" do
      let(:cocina_access) do
        {
          "useAndReproductionStatement" => ""
        }
      end

      it "returns an empty array" do
        expect(record.use_and_reproduction_display_data).to be_empty
      end
    end

    context "when there is no use and reproduction statement" do
      let(:cocina_access) { {} }

      it "returns an empty array" do
        expect(record.use_and_reproduction_display_data).to be_empty
      end
    end
  end

  describe "#copyright_display_data" do
    let(:cocina_access) do
      {
        "copyright" => "Copyright 2022 Stanford University."
      }
    end

    it "returns the copyright display data" do
      expect(record.copyright_display_data).to contain_exactly(
        be_a(CocinaDisplay::DisplayData).and(have_attributes(
          values: ["Copyright 2022 Stanford University."],
          label: "Copyright"
        ))
      )
    end

    context "when the copyright statement is empty" do
      let(:cocina_access) do
        {
          "copyright" => ""
        }
      end

      it "returns an empty array" do
        expect(record.copyright_display_data).to be_empty
      end
    end

    context "when there is no copyright statement" do
      let(:cocina_access) { {} }

      it "returns an empty array" do
        expect(record.copyright_display_data).to be_empty
      end
    end
  end

  describe "#license_display_data" do
    let(:cocina_access) do
      {
        "license" => "https://www.apache.org/licenses/LICENSE-2.0"
      }
    end

    it "returns the license display data" do
      expect(record.license_display_data).to contain_exactly(
        be_a(CocinaDisplay::DisplayData).and(have_attributes(
          values: ["This work is licensed under an Apache License 2.0."],
          label: "License"
        ))
      )
    end
  end

  describe "#access_restriction_display_data" do
    let(:cocina_access) do
      {
        "restrictionOnAccess" => "Available to Stanford researchers only."
      }
    end

    it "returns the restrictions on access" do
      expect(record.access_restriction_display_data).to contain_exactly(
        be_a(CocinaDisplay::DisplayData).and(have_attributes(
          values: ["Available to Stanford researchers only."],
          label: "Access restriction"
        ))
      )
    end
  end
end
