# frozen_string_literal: true

module CocinaDisplay
  # Mixin for objects constructed from Cocina JSON hashes.
  module JsonBacked
    # :nodoc:
    def self.included(base)
      base.extend(ClassMethods)
    end

    # Class methods for inclusion.
    module ClassMethods
      # Construct via passing a JSON string.
      # @param cocina_json [String]
      # @param deep_compact [Boolean] Compact the JSON to remove blank values
      def from_json(cocina_json, deep_compact: false)
        cocina = JSON.parse(cocina_json)
        deep_compact ? new(Utils.deep_compact_blank(cocina)) : new(cocina)
      end
    end

    # Underlying hash data.
    attr_reader :cocina

    # @param [Hash] cocina
    def initialize(cocina)
      @cocina = cocina
    end

    # Check equality based on the underlying Cocina data.
    # @param other [Object]
    # @return [Boolean]
    def ==(other)
      other.respond_to?(:cocina) && other.cocina == cocina
    end
  end
end
