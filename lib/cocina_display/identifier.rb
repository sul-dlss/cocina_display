module CocinaDisplay
  # An identifier for an object or a descriptive value.
  class Identifier < DescriptiveValue
    # Source URI values for common identifiers
    # If you have the bare ID, you can always add it to these to make a valid URL
    SOURCE_URIS = {
      "ORCID" => "https://orcid.org/",
      "ROR" => "https://ror.org/",
      "DOI" => "https://doi.org/",
      "ISNI" => "https://isni.org/"
    }.freeze

    # String representation of the identifier.
    # Prefers the resolvable URL where available.
    # @return [String, nil]
    def to_s
      url || value
    end

    # Label used to render the identifier for display.
    # Uses a displayLabel if available, otherwise tries to look up via scheme.
    # Falls back to a generic label for any unknown identifier schemes.
    # @return [String]
    def label
      display_label || I18n.t(label_key, default: default_label, scope: "cocina_display.field_label.identifier")
    end

    # The "identifying" part of the identifier.
    # Tries to parse from the end of the URI.
    # @example DOI
    #   10.1234/doi
    # @return [String, nil]
    def identifier
      # the uri property is a valid uri, but the value isn't necessarily a valid uri
      parsed = if uri
        URI(uri)
      elsif value
        begin
          URI(value)
        rescue URI::InvalidURIError
          nil
        end
      end

      parsed&.path&.delete_prefix("/")
    end

    # The identifier as a resolvable URL, if available.
    # Uses the recorded URI, or constructs one from the scheme URI and identifier.
    # @example DOI
    #   https://doi.org/10.1234/doi
    # @return [String, nil]
    def url
      uri || ([scheme_uri.delete_suffix("/"), identifier].join("/") if scheme_uri && identifier)
    end

    # The identifier scheme, e.g. "DOI" or "ORCID".
    # Detects DOIs and ORCIDs from other properties if the type doesn't say so.
    # @return [String, nil]
    def scheme
      ("DOI" if doi?) || ("ORCID" if orcid_uri?) || type
    end

    # The base URI used to resolve the identifier, if any.
    # @example DOI
    #  https://doi.org/
    # @return [String, nil]
    def scheme_uri
      source&.uri || SOURCE_URIS[scheme]
    end

    # Check if the identifier is a DOI.
    # There are several indicators that could suggest this.
    # @return [Boolean]
    def doi?
      type&.match?(/doi/i) || source&.code == "doi" || uri&.include?("://doi.org")
    end

    private

    # Identifer is an ORCID if the URI contains "orcid.org".
    # (in other cases this is indicated by type)
    # @return [Boolean]
    def orcid_uri?
      uri&.include?("orcid.org")
    end

    # Default label for an identifier, based on its scheme.
    # @return [String]
    def default_label
      scheme&.capitalize || :identifier
    end

    # Key used for i18n lookup of the label, based on the scheme.
    # @return [String, nil]
    def label_key
      scheme&.parameterize&.underscore
    end
  end
end
