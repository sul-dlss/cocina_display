module CocinaDisplay
  module Forms
    # A Resource Type form in a single language/script.
    class ResourceTypeValue < FormValue
      # Self-deposit resource types are recorded on the parent form.
      delegate :stanford_self_deposit?, to: :parent

      # Resource types are lowercased for display, except self-deposit types.
      # @return [String]
      def to_s
        stanford_self_deposit? ? flat_value : flat_value.downcase
      end

      # For self-deposit resource types, the flat value comprises primary and any subtypes.
      # @return [String]
      def flat_value
        return super unless stanford_self_deposit? && structured?
        return primary_type unless subtypes.any?

        "#{primary_type} (#{subtypes.join(", ")})"
      end

      private

      # Is this a structured resource type?
      # @return [Boolean]
      def structured?
        cocina.key?("structuredValue")
      end

      # The primary type, if this is a structured self-deposit resource type.
      # @return [String, nil]
      def primary_type
        type_components["type"].first if structured?
      end

      # The subtypes, if this is a structured self-deposit resource type.
      # @return [Array<String>]
      def subtypes
        type_components["subtype"] || []
      end

      # A hash containing the destructured resource type and subtypes, if any.
      # @return [Hash<String, Array<String>>]
      # @see https://github.com/sul-dlss/cocina-models/blob/main/docs/description_types.md#form-part-types-for-structured-value
      # @note Only used by self-deposit resource types.
      def type_components
        Utils.flatten_nested_values(cocina).each_with_object({}) do |node, hash|
          type = node["type"]
          hash[type] ||= []
          hash[type] << node["value"]
        end.compact_blank
      end
    end
  end
end
