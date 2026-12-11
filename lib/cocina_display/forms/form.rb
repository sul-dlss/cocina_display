# frozen_string_literal: true

module CocinaDisplay
  # Classes for extracting format/genre information from a Cocina object.
  module Forms
    # A form associated with part or all of a Cocina object.
    # Can be expressed as several {FormValue}s in different languages/scripts.
    class Form < DescriptiveValue
      include Parallel

      attr_reader :delimiter

      # Display methods reference the main form value. For parallel values,
      # see #translated_value and #transliterated_value.
      delegate :to_s, :flat_value, :values, to: :main_value

      # Create a Form object from Cocina structured data.
      # Delegates to subclasses for specific types.
      # @param cocina [Hash]
      # @return [Form]
      def self.from_cocina(cocina)
        case cocina["type"]
        when "genre"
          Genre.new(cocina)
        when "resource type"
          ResourceType.new(cocina)
        else
          new(cocina)
        end
      end

      # Create a Form object from Cocina structured data.
      # @param cocina [Hash]
      # @param delimiter [String] The delimiter to use when flattening for display
      def initialize(cocina, delimiter: " > ")
        super(cocina)
        @delimiter = delimiter
      end

      # The label to use for display.
      # Uses a displayLabel if available, otherwise looks up via type.
      # @return [String]
      def label
        display_label || type_label
      end

      private

      # Type-specific label for this form value.
      # @return [String]
      def type_label
        I18n.t(type&.parameterize&.underscore, default: :form, scope: "cocina_display.field_label.form")
      end

      # The class to use for parallel values.
      # @return [Class]
      def parallel_value_class
        FormValue
      end
    end
  end
end
