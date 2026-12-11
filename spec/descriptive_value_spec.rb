# frozen_string_literal: true

require "spec_helper"

RSpec.describe CocinaDisplay::DescriptiveValue do
  subject { described_class.new(cocina) }

  # Bounding box subject from druid:bb223nv3920 (structuredValue omitted)
  let(:cocina) do
    {
      "type" => "bounding box coordinates",
      "standard" => {"code" => "EPSG:4326"},
      "encoding" => {"value" => "decimal"}
    }
  end

  describe "#standard" do
    it "returns the standard the value conforms to" do
      expect(subject.standard).to be_a(CocinaDisplay::Standard).and(have_attributes(code: "EPSG:4326"))
    end
  end

  describe "#encoding" do
    it "returns the encoding of the value" do
      expect(subject.encoding).to be_a(CocinaDisplay::Encoding).and(have_attributes(value: "decimal"))
    end
  end

  describe "#parallel_values" do
    # Title from druid:yr183sf1341
    let(:cocina) do
      {
        "parallelValue" => [
          {"value" => "Dalāʼil al-khayrāt , 1228 H. : manuscript codex", "status" => "primary"},
          {"value" => "دلائل الخيرات"}
        ]
      }
    end

    it "returns the parallel values" do
      expect(subject.parallel_values).to contain_exactly(
        be_a(described_class).and(have_attributes(value: "Dalāʼil al-khayrāt , 1228 H. : manuscript codex", primary?: true)),
        be_a(described_class).and(have_attributes(value: "دلائل الخيرات", primary?: false))
      )
    end
  end

  describe "#structured_values" do
    # Contributor name from druid:cd150dn5012
    let(:cocina) { {"structuredValue" => [{"value" => "Hopkins Marine Station"}]} }

    it "returns the structured values" do
      expect(subject.structured_values).to contain_exactly(be_a(described_class).and(have_attributes(value: "Hopkins Marine Station")))
    end

    context "without structured values" do
      let(:cocina) { {"value" => "Hopkins Marine Station"} }

      it "returns an empty array" do
        expect(subject.structured_values).to eq([])
      end
    end
  end

  describe "#grouped_values" do
    # Physical description form from druid:sw705fr7011
    let(:cocina) do
      {
        "groupedValue" => [
          {"value" => "access", "type" => "reformatting quality", "source" => {"value" => "MODS reformatting quality terms"}},
          {"value" => "1 transcript", "type" => "extent"},
          {"value" => "born digital", "type" => "digital origin", "source" => {"value" => "MODS digital origin terms"}}
        ]
      }
    end

    it "returns the grouped values" do
      expect(subject.grouped_values.map(&:type)).to eq(["reformatting quality", "extent", "digital origin"])
    end
  end

  describe "#language" do
    # Title from druid:bb000qr5025
    let(:cocina) do
      {
        "value" => "Jesse Jackson in Hunters Point, San Francisco (88-5A-50_LS026.tif)",
        "valueLanguage" => {
          "code" => "eng",
          "source" => {"code" => "iso639-2b"},
          "valueScript" => {"code" => "Latn", "source" => {"code" => "iso15924"}}
        }
      }
    end

    it "returns the language and script of the value" do
      expect(subject.language).to have_attributes(code: "eng", script: have_attributes(code: "Latn"))
    end
  end

  describe "#notes" do
    # Form from druid:bf973rp9392
    let(:cocina) { {"note" => [{"value" => "Papyrus", "displayLabel" => "Material"}]} }

    it "returns the notes" do
      expect(subject.notes).to contain_exactly(have_attributes(value: "Papyrus", display_label: "Material"))
    end
  end

  describe "#identifiers" do
    # Affiliation part from druid:cz537wr8540
    let(:cocina) do
      {
        "value" => "Cornell University",
        "identifier" => [{"type" => "ROR", "uri" => "https://ror.org/05bnh6r87", "source" => {"code" => "ror"}}]
      }
    end

    it "returns the identifiers" do
      expect(subject.identifiers).to contain_exactly(
        be_a(CocinaDisplay::Identifier).and(have_attributes(type: "ROR", uri: "https://ror.org/05bnh6r87", value: nil, identifier: "05bnh6r87"))
      )
    end
  end

  describe "#applies_to" do
    # Language from druid:kf879tn8532
    let(:cocina) { {"code" => "ota", "source" => {"code" => "iso639-2b"}, "appliesTo" => [{"value" => "translation"}]} }

    it "returns what the value applies to" do
      expect(subject.applies_to.map(&:value)).to eq(["translation"])
    end
  end
end
