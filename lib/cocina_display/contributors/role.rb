# frozen_string_literal: true

module CocinaDisplay
  module Contributors
    # A role associated with a contributor.
    class Role < DescriptiveValue
      MARC_RELATORS_FILE_PATH = CocinaDisplay.root / "config" / "marc_relators.yml"

      # A hash mapping MARC relator codes to their names.
      # @return [Hash{String => String}]
      def self.marc_relators
        @marc_relators ||= YAML.safe_load_file(MARC_RELATORS_FILE_PATH)
      end

      # The name of the role.
      # Translates the MARC relator code if no value was present.
      # @return [String, nil] A nil role is typically displayed in the UI as an "Associated with" relationship
      def to_s
        value || marc_value
      end

      # Does this role indicate the contributor is an author?
      # @return [Boolean]
      def author?
        /^(author|creator|primary investigator)/i.match? to_s
      end

      # Does this role indicate the contributor is a publisher?
      # @return [Boolean]
      def publisher?
        /^publisher/i.match? to_s
      end

      # Does this role indicate the contributor is a funder?
      # @return [Boolean]
      def funder?
        /^funder/i.match? to_s
      end

      # The name of the MARC relator role
      # @raises [KeyError] if the role is not valid
      # @return [String, nil]
      def marc_value
        return unless marc_relator?

        Role.marc_relators.fetch(code)
      rescue
        CocinaDisplay.notifier&.notify("Invalid marc relator.", context: {code: code})
        nil
      end

      # Does this role have a MARC relator code?
      # @return [Boolean]
      def marc_relator?
        source&.code == "marcrelator"
      end
    end
  end
end
