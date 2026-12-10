module CocinaDisplay
  # View and download rights from a Cocina "access" hash, shared by objects ({ObjectAccess})
  # and files ({Structural::FileAccess}).
  # @note Only files answer download questions for a requester, because stacks enforces
  #   download rights per file. An object's download rights are a summary of its files' defaults.
  # @note The rules follow stacks' CocinaAbility, which enforces them.
  class AccessRights
    # What a requester needs in order to be granted each kind of right.
    REQUIREMENTS = {
      "world" => :none,
      "stanford" => :stanford_login,
      "location-based" => :location
    }.freeze

    # Underlying access hash from the Cocina JSON.
    attr_reader :cocina

    # @param cocina [Hash] a Cocina "access" hash
    def initialize(cocina)
      @cocina = cocina
    end

    # View rights.
    # @return [String, nil]
    # @example "world", "stanford", "location-based", "citation-only", "dark"
    def view
      cocina["view"]
    end

    # Download rights.
    # @return [String, nil]
    # @example "world", "stanford", "location-based", "none"
    def download
      cocina["download"]
    end

    # The location that has access when view or download is location-based.
    # @return [String, nil]
    # @example "spec", "music", "ars", "art", "hoover", "m&m"
    def location
      cocina["location"]
    end

    # Human-readable name of the location.
    # @return [String, nil] nil if there is no location or the code is unknown
    # @example "Special Collections reading room"
    def location_label
      Utils.location_label(location) if location
    end

    # Can the requester view it?
    # @param requester [CocinaDisplay::Requester]
    # @return [Boolean]
    def viewable_by?(requester)
      granted?(view, requester)
    end

    # What a requester needs in order to view it.
    # @return [Symbol] :none, :stanford_login, :location or :unavailable
    def view_requirement
      REQUIREMENTS.fetch(view, :unavailable)
    end

    # Is it viewable in some capacity?
    # @return [Boolean]
    def viewable?
      view != "dark"
    end

    # Is it viewable by anyone?
    # @return [Boolean]
    def world_viewable?
      view == "world"
    end

    # Is it downloadable by anyone?
    # @return [Boolean]
    def world_downloadable?
      download == "world"
    end

    # Is it both viewable and downloadable by anyone?
    # @return [Boolean]
    def world_access?
      world_viewable? && world_downloadable?
    end

    # Is it only viewable by Stanford affiliates?
    # @return [Boolean]
    def stanford_only_viewable?
      view == "stanford"
    end

    # Is it only downloadable by Stanford affiliates?
    # @return [Boolean]
    def stanford_only_downloadable?
      download == "stanford"
    end

    # Is it only viewable and downloadable by Stanford affiliates?
    # @return [Boolean]
    def stanford_only_access?
      stanford_only_viewable? && stanford_only_downloadable?
    end

    # Is it viewable by Stanford affiliates?
    # @return [Boolean]
    def stanford_viewable?
      world_viewable? || stanford_only_viewable?
    end

    # Is it downloadable by Stanford affiliates?
    # @return [Boolean]
    def stanford_downloadable?
      world_downloadable? || stanford_only_downloadable?
    end

    # Is it both viewable and downloadable by Stanford affiliates?
    # @return [Boolean]
    def stanford_access?
      stanford_viewable? && stanford_downloadable?
    end

    # Is it "dark" (not viewable or downloadable by anyone)?
    # @return [Boolean]
    def dark_access?
      !viewable? && [nil, "none"].include?(download)
    end

    # Is it viewable only if in a location?
    # @return [Boolean]
    def location_only_viewable?
      view == "location-based"
    end

    # Is it downloadable only if in a location?
    # @return [Boolean]
    def location_only_downloadable?
      download == "location-based"
    end

    # Is it only viewable and downloadable if in a location?
    # @return [Boolean]
    def location_only_access?
      location_only_viewable? && location_only_downloadable?
    end

    # Is it viewable at the given location?
    # @param location [String] The location to check
    # @return [Boolean]
    def viewable_at_location?(location)
      stanford_viewable? || self.location == location
    end

    # Is it only viewable for citation purposes?
    # @return [Boolean]
    def citation_only_access?
      view == "citation-only"
    end

    private

    def granted?(right, requester)
      case right
      when "world" then true
      when "stanford" then requester.stanford?
      when "location-based" then requester.at_location?(location)
      else false
      end
    end
  end
end
