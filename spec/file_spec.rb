require "spec_helper"

RSpec.describe CocinaDisplay::Structural::File do
  subject { described_class.new(cocina, druid:) }
  let(:druid) { "bc798xr9549" }

  describe "#access" do
    let(:cocina) do
      {"filename" => "image.jp2", "access" => {"view" => "world", "download" => "stanford"}}
    end

    it "returns the file's access rights" do
      expect(subject.access).to be_a(CocinaDisplay::Structural::FileAccess)
        .and(have_attributes(view: "world", download: "stanford"))
    end
  end

  describe "text attributes" do
    context "with SDR-generated captions" do
      let(:cocina) do
        {"filename" => "video.vtt", "languageTag" => "en", "sdrGeneratedText" => true, "correctedForAccessibility" => false}
      end

      it { is_expected.to have_attributes(language_tag: "en", sdr_generated_text?: true, corrected_for_accessibility?: false) }
    end

    context "with captions corrected for accessibility" do
      let(:cocina) { {"filename" => "video.vtt", "correctedForAccessibility" => true} }

      it { is_expected.to be_corrected_for_accessibility }
    end

    context "when the attributes were compacted away" do
      let(:cocina) { {"filename" => "video.vtt"} }

      it { is_expected.to have_attributes(language_tag: nil, sdr_generated_text?: false, corrected_for_accessibility?: false) }
    end
  end

  describe "#download_url" do
    context "when file has a space" do
      let(:cocina) do
        {
          "externalIdentifier" => "https://cocina.sul.stanford.edu/file/bc798xr9549-bc798xr9549_3/bc798xr9549_30C_Kalsang_Yulgial_img.jp2",
          "filename" => "bc798xr9549_30C_Kalsang Yulgial_img.jp2"
        }
      end

      it "generates a download URL for the file" do
        expect(subject.download_url).to eq("https://stacks.stanford.edu/file/druid:bc798xr9549/bc798xr9549_30C_Kalsang%20Yulgial_img.jp2")
      end
    end
  end

  describe "#iiif_url" do
    context "with a jp2 image with height and width" do
      let(:cocina) do
        {
          "type" => "https://cocina.sul.stanford.edu/models/file",
          "externalIdentifier" => "https://cocina.sul.stanford.edu/file/bc798xr9549-bc798xr9549_3/bc798xr9549_30C_Kalsang_Yulgial_img.jp2",
          "hasMimeType" => "image/jp2",
          "filename" => "bc798xr9549_30C_Kalsang_Yulgial_img.jp2",
          "presentation" => {
            "height" => 2100,
            "width" => 1500
          }
        }
      end

      it "generates a IIIF image URL for the file" do
        expect(subject.iiif_url).to eq("https://stacks.stanford.edu/image/iiif/bc798xr9549%2Fbc798xr9549_30C_Kalsang_Yulgial_img/full/!400,400/0/default.jpg")
      end
    end

    context "with a non-jp2 file" do
      let(:cocina) do
        {
          "type" => "https://cocina.sul.stanford.edu/models/file",
          "externalIdentifier" => "https://cocina.sul.stanford.edu/file/bc798xr9549-bc798xr9549_3/bc798xr9549_30C_Kalsang_Yulgial_img.jpg",
          "filename" => "bc798xr9549_30C_Kalsang_Yulgial_img.jpg",
          "hasMimeType" => "image/jpeg",
          "presentation" => {
            "height" => 2100,
            "width" => 1500
          }
        }
      end

      it "returns nil" do
        expect(subject.iiif_url).to be_nil
      end
    end

    context "with an image without height or width" do
      let(:cocina) do
        {
          "type" => "https://cocina.sul.stanford.edu/models/file",
          "externalIdentifier" => "https://cocina.sul.stanford.edu/file/bc798xr9549-bc798xr9549_3/bc798xr9549_30C_Kalsang_Yulgial_img.jp2",
          "filename" => "bc798xr9549_30C_Kalsang_Yulgial_img.jp2",
          "hasMimeType" => "image/jp2"
        }
      end

      it "returns nil" do
        expect(subject.iiif_url).to be_nil
      end
    end
  end
end
