module CocinaDisplay
  module Languages
    # A script used to write a Language.
    class Script < Node
      # True if the script is Latin.
      # @return [Boolean]
      def latin?
        code == "Latn"
      end
    end
  end
end
