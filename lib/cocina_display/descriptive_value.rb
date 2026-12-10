# frozen_string_literal: true

module CocinaDisplay
  # A Cocina node that describes an object.
  # @see https://consul.stanford.edu/spaces/DIGMETADATA/pages/1638467196/Complete+guide+to+Cocina+properties+and+spreadsheet+headers
  # @see https://github.com/sul-dlss/cocina-models
  class DescriptiveValue < Node
    # Preferred display label for access systems.
    # @return [String, nil]
    def display_label = cocina["displayLabel"].presence

    # Type of value provided by the descriptive element.
    # @return [String, nil]
    # @note Some values have more specific vocabularies for this field.
    # @see https://github.com/sul-dlss/cocina-models/blob/main/docs/description_types.md
    def type = cocina["type"].presence

    # Status of the descriptive element value relative to other instances.
    # @return [String, nil]
    # @example "primary" for a primary title, as compared to an alternative title
    # @note We treat this the same as "role".
    def status = cocina["status"].presence

    # Is this value marked as primary?
    # @return [Boolean]
    def primary? = status == "primary"

    # A URL or other pointer to the value.
    # @return [String, nil]
    def value_at = cocina["valueAt"].presence

    # Qualification of this value.
    # @return [String, nil]
    # @example "approximate" for an approximate date
    def qualifier = cocina["qualifier"].presence

    # Does this value have a qualifier? E.g. "approximate", "inferred", etc.
    # @return [Boolean]
    def qualified? = qualifier.present?

    # Child values that represent parallel versions of this value.
    # @return [Array<CocinaDisplay::DescriptiveValue>]
    def parallel_values
      @parallel_values ||= descriptive_values("parallelValue")
    end

    # True if there are child values that represent parallel versions of this value.
    # @return [Boolean]
    # @note Usually used for the same value in different languages.
    def parallel? = cocina["parallelValue"].present?

    # Child values that represent distinct ordered parts of this value.
    # @return [Array<CocinaDisplay::DescriptiveValue>]
    def structured_values
      @structured_values ||= descriptive_values("structuredValue")
    end

    # True if there are child values that represent distinct ordered parts of this value.
    # @return [Boolean]
    # @note Often used for complex personal names and titles.
    def structured? = structured_values.any?

    # Child values that represent distinct parts of this value.
    # @return [Array<CocinaDisplay::DescriptiveValue>]
    def grouped_values
      @grouped_values ||= descriptive_values("groupedValue")
    end

    # True if there are child values that represent distinct parts of this value.
    # @return [Boolean]
    # @note Used for interoperability with MODS.
    def grouped? = grouped_values.any?

    # String representation when rendering the value for display.
    # @return [String, nil]
    def to_s = value

    # Label used to render the value for display.
    # @return [String, nil]
    def label = display_label

    # The vocabulary, authority, or other origin for the value.
    # @return [CocinaDisplay::Source, nil]
    def source
      @source ||= Source.new(cocina["source"]) if cocina["source"].present?
    end

    # Descriptive or content standard to which the value conforms.
    # @return [CocinaDisplay::Standard, nil]
    def standard
      @standard ||= Standard.new(cocina["standard"]) if cocina["standard"].present?
    end

    # Encoding schema, standard, or syntax to which the value conforms.
    # @return [CocinaDisplay::Encoding, nil]
    def encoding
      @encoding ||= Encoding.new(cocina["encoding"]) if cocina["encoding"].present?
    end

    # Was an encoding declared for this value?
    # @return [Boolean]
    def encoded? = encoding.present?

    # The language and script of the value, if specified.
    # @return [CocinaDisplay::Languages::Language, nil]
    def language
      @language ||= Languages::Language.new(cocina["valueLanguage"]) if cocina["valueLanguage"].present?
    end

    # Notes about the value.
    # @return [Array<CocinaDisplay::DescriptiveValue>]
    def notes
      @notes ||= descriptive_values("note")
    end

    # Identifiers for the value.
    # @return [Array<CocinaDisplay::Identifier>]
    def identifiers
      @identifiers ||= Array(cocina["identifier"]).map { |identifier| Identifier.new(identifier) }
    end

    # Values describing the part of the object this value applies to.
    # @return [Array<CocinaDisplay::DescriptiveValue>]
    def applies_to
      @applies_to ||= descriptive_values("appliesTo")
    end

    private

    # Wrap the child nodes under a Cocina property as plain {DescriptiveValue}s.
    # @param property [String]
    # @return [Array<CocinaDisplay::DescriptiveValue>]
    def descriptive_values(property)
      Array(cocina[property].presence).map { |node| DescriptiveValue.new(node) }
    end
  end
end
