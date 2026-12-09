module CocinaDisplay
  # The person asking to view or download a file, used to make access decisions.
  # @example A Stanford affiliate in the Special Collections reading room
  #  CocinaDisplay::Requester.new(stanford: true, locations: ["spec"])
  Requester = Data.define(:stanford, :locations) do
    # A requester who is not logged in and is not at any location.
    # @return [Requester]
    def self.anonymous
      new(stanford: false, locations: [])
    end

    # A logged in Stanford affiliate who is not at any location.
    # @return [Requester]
    def self.stanford
      new(stanford: true, locations: [])
    end

    # Is the requester a logged in Stanford affiliate?
    # @return [Boolean]
    def stanford?
      stanford
    end

    # Is the requester at the given location?
    # @param location [String] location code, like "spec"
    # @return [Boolean]
    def at_location?(location)
      locations.include?(location)
    end
  end
end
