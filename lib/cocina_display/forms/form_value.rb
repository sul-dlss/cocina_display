module CocinaDisplay
  module Forms
    # A form associated with part or all of a Cocina object in a single language/script.
    class FormValue < ParallelValue
      # The delimiter to use when flattening for display.
      delegate :delimiter, to: :parent

      # The value to use for display.
      # @return [String]
      def to_s
        flat_value
      end

      # Single concatenated string value for the form.
      # @return [String]
      def flat_value
        Utils.compact_and_join(values, delimiter: delimiter)
      end

      # The raw values from the Cocina data, flattened if nested.
      # @return [Array<String>]
      def values
        Utils.flatten_nested_values(cocina).pluck("value").compact_blank
      end
    end
  end
end
