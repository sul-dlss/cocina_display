module CocinaDisplay
  module Forms
    # A Resource Type form associated with part or all of a Cocina object.
    class ResourceType < Form
      # Is this a Stanford self-deposit resource type?
      # @note These are handled separately when displayed.
      # @return [Boolean]
      def stanford_self_deposit?
        source&.value == "Stanford self-deposit resource types"
      end

      # Is this a MODS resource type?
      # @return [Boolean]
      def mods?
        source&.value == "MODS resource types"
      end

      private

      # Stanford self-deposit resource types are labeled "Genre".
      # @return [String]
      def type_label
        (I18n.t("cocina_display.field_label.form.genre") if stanford_self_deposit?) || super
      end

      # The class to use for parallel values.
      # @return [Class]
      def parallel_value_class
        ResourceTypeValue
      end
    end
  end
end
