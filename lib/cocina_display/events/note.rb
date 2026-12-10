module CocinaDisplay
  module Events
    # Notes represented in a Cocina event, like issuance or edition notes.
    class Note < DescriptiveValue
      include Parallel

      # Display methods reference the main note value. For parallel values,
      # see #translated_value and #transliterated_value.
      delegate :to_s, :value, to: :main_value

      # The display label for the note.
      # @return [String]
      def label
        display_label ||
          I18n.t(type&.parameterize&.underscore, default: :default, scope: "cocina_display.field_label.event.note")
      end

      private

      # The class to use for parallel values.
      # @return [Class]
      def parallel_value_class
        Events::NoteValue
      end
    end
  end
end
