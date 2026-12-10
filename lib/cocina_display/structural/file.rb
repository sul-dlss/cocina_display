module CocinaDisplay
  module Structural
    # Represents a single file in a Cocina object.
    class File
      # Underlying hash parsed from Cocina JSON.
      attr_reader :cocina

      # URL to Stacks environment that will serve this file.
      attr_reader :base_url

      # Initialize the File with Cocina file data.
      # @param cocina [Hash] Cocina structured data for a single file
      # @param druid [String] DRUID (without "druid:" prefix) of the object this file belongs to
      # @note Staging objects can't infer their DRUID and need it passed in explicitly.
      def initialize(cocina, druid:, base_url: "https://stacks.stanford.edu")
        @cocina = cocina
        @base_url = base_url
        @druid = druid
      end

      # The name of the file on disk, including file extension.
      # @return [String, nil]
      # @example "bc798xr9549_30C_Kalsang_Yulgial_thumb.jp2"
      def filename
        cocina["filename"]
      end

      # The MIME type of the file.
      # @return [String, nil]
      # @example "image/jp2"
      def mime_type
        cocina["hasMimeType"]
      end

      # The relation of the file to the object.
      # @return [String, nil]
      # @example "thumbnail"
      def use
        cocina["use"]
      end

      # The size in bytes of the file.
      # @return [Integer, nil]
      # @example 204800
      def size
        cocina["size"]
      end

      # Language of the file's content, such as for captions or transcripts.
      # @return [String, nil] BCP 47 language tag
      # @example "en", "es-MX"
      def language_tag
        cocina["languageTag"]
      end

      # True if SDR generated the file's text, such as automatic captions or OCR.
      # @return [Boolean]
      def sdr_generated_text?
        cocina.fetch("sdrGeneratedText", false)
      end

      # True if the file's text was corrected to make it accessible.
      # @return [Boolean]
      def corrected_for_accessibility?
        cocina.fetch("correctedForAccessibility", false)
      end

      # True if this file was marked as a thumbnail and has nonzero dimensions.
      # @return [Boolean]
      def thumbnail?
        use == "thumbnail" && nonzero_dimensions?
      end

      # True if this file is a JP2 image and has nonzero dimensions.
      # @return [Boolean]
      def jp2_image?
        mime_type == "image/jp2" && nonzero_dimensions?
      end

      # True if file is an image with nonzero height and width.
      # @return [Boolean]
      def nonzero_dimensions?
        height&.positive? && width&.positive?
      end

      # The height of the image in pixels, if applicable.
      # @return [Integer, nil]
      def height
        cocina.dig("presentation", "height").to_i
      end

      # The width of the image in pixels, if applicable.
      # @return [Integer, nil]
      def width
        cocina.dig("presentation", "width").to_i
      end

      # Generate a IIIF image URL for this file.
      # @param region [String] Desired region of the image (e.g., "full", "square", "x,y,w,h", "pct:x,y,w,h").
      # @param width [String] Desired width of the image in pixels (use "!" prefix to preserve aspect ratio).
      # @param height [String] Desired height of the image in pixels.
      # @return [String, nil]
      # @example "https://stacks.stanford.edu/image/iiif/ts786ny5936%2FPC0170_s1_E_0204.jp2/full/!400,400/0/default.jpg"
      def iiif_url(region: "full", width: "!400", height: "400")
        return unless iiif_id.present?

        "#{base_url}/image/iiif/#{iiif_id}/#{region}/#{width},#{height}/0/default.jpg"
      end

      # For images served over IIIF, we use the encoded file ID minus the extension.
      # @return [String, nil]
      # @example "ts786ny5936%2FPC0170_s1_E_0204"
      def iiif_id
        ERB::Util.url_encode(file_id.delete_suffix(".jp2")) if jp2_image?
      end

      # Access rights for this file, and the decisions they lead to for a requester.
      # @return [CocinaDisplay::Structural::FileAccess]
      def access
        @access ||= FileAccess.new(cocina["access"])
      end

      # Generate a download URL for this file from stacks.
      # @return [String]
      def download_url
        "#{base_url}/file/druid:#{druid}/#{ERB::Util.url_encode(filename)}"
      end

      private

      attr_reader :druid

      # Combination of the DRUID and filename to uniquely identify the file.
      # @return [String]
      # @example "ts786ny5936/PC0170_s1_E_0204.jp2"
      def file_id
        "#{druid}/#{filename}"
      end
    end
  end
end
