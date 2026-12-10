module CocinaDisplay
  module Events
    # A single note represented in a Cocina event, like an issuance or edition note.
    class NoteValue < ParallelValue
      # Contents of the note.
      # @note Issuance and frequency notes are lowercased for consistency.
      # @return [String, nil]
      def to_s
        case type
        when "issuance", "frequency"
          value&.downcase
        else
          value
        end
      end
    end
  end
end
