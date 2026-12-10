module CocinaDisplay
  module Description
    # Access information for a Cocina object.
    class Access < DescriptiveValue
      # The display label for the access metadata.
      # @return [String]
      def label
        display_label ||
          I18n.t(type&.parameterize&.underscore, default: :access, scope: "cocina_display.field_label.access")
      end

      # Whether the access info is a contact email.
      # Always false, see CocinaDisplay::Description::AccessContact
      # for cases when this is true
      # @return [Boolean]
      def contact_email?
        false
      end
    end
  end
end
