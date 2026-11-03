module CocinaDisplay
  module Concerns
    # Methods for the human-readable rights statements in an object's access metadata:
    # copyright, license, and use and reproduction.
    # @see Rights for who can view and download the object.
    module RightsStatements
      # Display data for the use and reproduction statement.
      # Exhibits and EarthWorks handle useAndReproductionStatement like descriptive metadata.
      # @return [Array<CocinaDisplay::DisplayData>]
      def use_and_reproduction_display_data
        CocinaDisplay::DisplayData.from_strings([use_and_reproduction],
          label: I18n.t("cocina_display.field_label.use_and_reproduction"))
      end

      # Display data for the copyright statement.
      # Exhibits and EarthWorks handle copyright like descriptive metadata.
      # @return [Array<CocinaDisplay::DisplayData>]
      def copyright_display_data
        CocinaDisplay::DisplayData.from_strings([copyright],
          label: I18n.t("cocina_display.field_label.copyright"))
      end

      # Display data for the license.
      # @return [Array<CocinaDisplay::DisplayData>]
      def license_display_data
        CocinaDisplay::DisplayData.from_strings([license_description],
          label: I18n.t("cocina_display.field_label.license"))
      end

      # Display data for access restrictions.
      # @return [Array<CocinaDisplay::DisplayData>]
      def access_restriction_display_data
        CocinaDisplay::DisplayData.from_strings([access_restriction],
          label: I18n.t("cocina_display.field_label.access_restriction"))
      end

      # Copyright statement from Cocina access metadata.
      # @return [String, nil]
      def copyright
        cocina.dig("access", "copyright")
      end

      # Use and reproduction statement from Cocina access metadata.
      # @return [String, nil]
      def use_and_reproduction
        cocina.dig("access", "useAndReproductionStatement")
      end

      # Restriction on access from Cocina access metadata.
      # @return [String, nil]
      def access_restriction
        cocina_doc.dig("access", "restrictionOnAccess")
      end

      # Description of the license
      # @return [String, nil]
      def license_description
        @license_description ||=
          license ? License.new(url: license).description : nil
      end

      # License URI
      # @return [String, nil]
      def license
        cocina.dig("access", "license")
      end
    end
  end
end
