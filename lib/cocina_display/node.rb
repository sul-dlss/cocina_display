# frozen_string_literal: true

module CocinaDisplay
  # Base class for child nodes in a Cocina JSON document.
  class Node
    include JsonBacked

    # String value of the node.
    # @return [String, nil]
    def value = cocina["value"].presence

    # URI value of the node.
    # @return [String, nil]
    # @example "http://id.loc.gov/authorities/genreForms/gf2011026387" for 'Maps'
    def uri = cocina["uri"].presence

    # Code value of the node.
    # @return [String, nil]
    # @example "en" for English language
    def code = cocina["code"].presence
  end
end
