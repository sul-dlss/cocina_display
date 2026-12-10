module CocinaDisplay
  module Forms
    # A Genre form associated with part or all of a Cocina object.
    class Genre < Form
      private

      # The class to use for parallel values.
      # @return [Class]
      def parallel_value_class
        GenreValue
      end
    end
  end
end
