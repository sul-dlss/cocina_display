module CocinaDisplay
  module Structural
    # Access rights for a single file, and the decisions they lead to for a requester.
    # @example
    #  access = record.files.first.access
    #  access.viewable_by?(CocinaDisplay::Requester.anonymous) #=> true
    #  access.download_requirement #=> :stanford_login
    class FileAccess < AccessRights
      # Can the requester download it?
      # @param requester [CocinaDisplay::Requester]
      # @return [Boolean]
      def downloadable_by?(requester)
        granted?(download, requester)
      end

      # What a requester needs in order to download it.
      # @return [Symbol] :none, :stanford_login, :location or :unavailable
      def download_requirement
        REQUIREMENTS.fetch(download, :unavailable)
      end

      # Is it downloadable in some capacity?
      # @return [Boolean]
      def downloadable?
        download.present? && download != "none"
      end
    end
  end
end
