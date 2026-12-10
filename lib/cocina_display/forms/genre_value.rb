module CocinaDisplay
  module Forms
    # A Genre form in a single language/script.
    class GenreValue < FormValue
      # Genres are capitalized for display.
      # @return [String]
      def to_s
        super&.upcase_first
      end
    end
  end
end
