module CocinaDisplay
  module Structural
    # Access rights for a single file, and the decisions they lead to for a requester.
    # @note The rules follow stacks' CocinaAbility, which enforces them.
    # @example
    #  access = record.files.first.access
    #  access.viewable_by?(CocinaDisplay::Requester.anonymous) #=> true
    #  access.download_requirement #=> :stanford_login
    class FileAccess
      # What a requester needs in order to be granted each kind of right.
      REQUIREMENTS = {
        "world" => :none,
        "stanford" => :stanford_login,
        "location-based" => :location
      }.freeze

      # Underlying access hash from the file's Cocina JSON.
      attr_reader :cocina

      # @param cocina [Hash] the "access" hash of a Cocina file
      def initialize(cocina)
        @cocina = cocina
      end

      # View rights for the file.
      # @return [String]
      # @example "world", "stanford", "location-based", "citation-only", "dark"
      def view
        cocina["view"]
      end

      # Download rights for the file.
      # @return [String]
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

      # Can the requester view the file?
      # @param requester [CocinaDisplay::Requester]
      # @return [Boolean]
      def viewable_by?(requester)
        granted?(view, requester)
      end

      # Can the requester download the file?
      # @param requester [CocinaDisplay::Requester]
      # @return [Boolean]
      def downloadable_by?(requester)
        granted?(download, requester)
      end

      # What a requester needs in order to view the file.
      # @return [Symbol] :none, :stanford_login, :location or :unavailable
      def view_requirement
        REQUIREMENTS.fetch(view, :unavailable)
      end

      # What a requester needs in order to download the file.
      # @return [Symbol] :none, :stanford_login, :location or :unavailable
      def download_requirement
        REQUIREMENTS.fetch(download, :unavailable)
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
end
