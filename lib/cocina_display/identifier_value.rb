module CocinaDisplay
  # An identifier for an object or a descriptive value in a single language/script.
  class IdentifierValue < ParallelValue
    # String representation of the identifier.
    # Prefers the URI representation where present.
    # @return [String]
    def to_s
      uri || value
    end

    # The raw value from the Cocina structured data.
    # Prefers the URI representation where present.
    # @return [String, nil]
    def value
      cocina["uri"] || super
    end

    # The "identifying" part of the identifier.
    # Tries to parse from the end of the URI.
    # @example DOI
    #   10.1234/doi
    # @return [String, nil]
    def identifier
      # the uri property is a valid uri, but the value isn't necessarily a valid uri
      uri = if cocina["uri"]
        URI(cocina["uri"])
      elsif cocina["value"]
        begin
          URI(cocina["value"])
        rescue URI::InvalidURIError
          nil
        end
      end

      uri&.path&.delete_prefix("/")
    end

    # The identifier as a URI, if available.
    # Tries to construct a URI if the parts are available to do so.
    # @example DOI
    #   https://doi.org/10.1234/doi
    # @return [String, nil]
    def uri
      cocina["uri"].presence || ([scheme_uri.delete_suffix("/"), identifier].join("/") if scheme_uri && identifier)
    end

    # The type of the identifier, e.g. "DOI".
    # Can be inherited from the main sibling or parent identifier.
    # @return [String, nil]
    def type
      ("DOI" if doi?) || ("ORCID" if orcid_uri?) || super
    end

    # The declared encoding of the identifier, if any.
    # @return [String, nil]
    def code
      cocina.dig("source", "code").presence
    end

    # The base URI used to resolve the identifier, if any.
    # @example DOI
    #  https://doi.org/
    # @return [String, nil]
    def scheme_uri
      cocina.dig("source", "uri") || Identifier::SOURCE_URIS[type]
    end

    # Check if the identifier is a DOI.
    # There are several indicators that could suggest this.
    # @return [Boolean]
    def doi?
      cocina["type"]&.match?(/doi/i) || code == "doi" || cocina["uri"]&.include?("://doi.org")
    end

    private

    # Identifer is an ORCID if the URI contains "orcid.org".
    # (in other cases this is indicated by type)
    # @return [Boolean]
    def orcid_uri?
      cocina["uri"]&.include?("orcid.org")
    end
  end
end
