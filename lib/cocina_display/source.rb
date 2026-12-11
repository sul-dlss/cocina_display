# frozen_string_literal: true

module CocinaDisplay
  # The vocabulary, authority, or other origin for a value.
  class Source < Node
    # The version of the source.
    # @return [String, nil]
    def version
      cocina["version"].presence
    end
  end
end
