module CocinaDisplay
  # An identifier for an object or a descriptive value.
  # Can be expressed as several {IdentifierValue}s in different languages/scripts.
  class Identifier
    include Parallel

    # Source URI values for common identifiers
    # If you have the bare ID, you can always add it to these to make a valid URL
    SOURCE_URIS = {
      "ORCID" => "https://orcid.org/",
      "ROR" => "https://ror.org/",
      "DOI" => "https://doi.org/",
      "ISNI" => "https://isni.org/"
    }.freeze

    # Display methods reference the main identifier value. For parallel values,
    # see #translated_value and #transliterated_value.
    delegate :to_s, :value, :identifier, :uri, :type, :code, :scheme_uri, :doi?, to: :main_value

    def ==(other)
      other.is_a?(Identifier) && other.cocina == cocina
    end

    # Label used to render the identifier for display.
    # Uses a displayLabel if available, otherwise tries to look up via type.
    # Falls back to a generic label for any unknown identifier types.
    # @return [String]
    def label
      cocina["displayLabel"].presence ||
        I18n.t(label_key, default: default_label, scope: "cocina_display.field_label.identifier")
    end

    private

    # Default label for an identifier, based on its type.
    # @return [String]
    def default_label
      type&.capitalize || :identifier
    end

    # Key used for i18n lookup of the label, based on the type.
    # @return [String, nil]
    def label_key
      type&.parameterize&.underscore
    end

    # The class to use for parallel values.
    # @return [Class]
    def parallel_value_class
      IdentifierValue
    end
  end
end
