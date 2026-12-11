# frozen_string_literal: true

module CocinaDisplay
  # Base class for a parent record formed from a Cocina JSON document.
  class Record
    include JsonBacked

    # @deprecated Use {#cocina} instead.
    alias_method :cocina_doc, :cocina

    # Evaluate a JSONPath expression against the Cocina document.
    # @return [Enumerator] An enumerator that yields results matching the expression.
    # @param path_expression [String] The JSONPath expression to evaluate.
    # @see https://www.rubydoc.info/gems/janeway-jsonpath/0.6.0/file/README.md
    # @example Name values for contributors
    #  record.path("$.description.contributor.*.name.*.value").search #=> ["Smith, John", "ACME Corp."]
    # @example Filtering nodes using a condition
    #  record.path("$.description.contributor[?(@.type == 'person')].name.*.value").search #=> ["Smith, John"]
    def path(path_expression)
      Janeway.enum_for(path_expression, cocina)
    end

    # Flattened, normalized aggregation of all node texts in the Cocina document.
    # @note Used for 'all search' fields in indexing.
    # @return [String]
    def text
      node_texts.compact.join(" ").gsub(/\s+/, " ").strip
    end

    private

    # Array of all node values/codes except those under "source" keys.
    # Used to build flattened text representation.
    # @note Source values are omitted because they usually indicate ontologies/vocabularies.
    # @return [Array<String>]
    def node_texts
      path("$..['code', 'value']").map { |node, _p, _i, path| node unless path.to_s.include?("['source']") }
    end
  end
end
