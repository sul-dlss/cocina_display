module CocinaDisplay
  module Concerns
    # Methods for the object's access rights: who can view and download it.
    # @see RightsStatements for the human-readable statements about its use.
    module Rights
      # Access rights for the object, and the decisions they lead to for a requester.
      # @return [CocinaDisplay::ObjectAccess]
      def access
        @access ||= CocinaDisplay::ObjectAccess.new(cocina_doc["access"])
      end

      # @deprecated Use {#access} and {ObjectAccess#view} instead.
      # @return [String, nil]
      def view_rights
        access.view
      end

      # @deprecated Use {#access} and {ObjectAccess#download} instead.
      # @return [String, nil]
      def download_rights
        access.download
      end

      # @deprecated Use {#access} and {ObjectAccess#location} instead.
      # @return [String, nil]
      def location_rights
        access.location
      end

      # @!method location_label
      #   @deprecated Use {#access} and {ObjectAccess#location_label} instead.
      # @!method viewable?
      #   @deprecated Use {#access} and {ObjectAccess#viewable?} instead.
      # @!method world_viewable?
      #   @deprecated Use {#access} and {ObjectAccess#world_viewable?} instead.
      # @!method world_downloadable?
      #   @deprecated Use {#access} and {ObjectAccess#world_downloadable?} instead.
      # @!method world_access?
      #   @deprecated Use {#access} and {ObjectAccess#world_access?} instead.
      # @!method stanford_only_viewable?
      #   @deprecated Use {#access} and {ObjectAccess#stanford_only_viewable?} instead.
      # @!method stanford_only_downloadable?
      #   @deprecated Use {#access} and {ObjectAccess#stanford_only_downloadable?} instead.
      # @!method stanford_only_access?
      #   @deprecated Use {#access} and {ObjectAccess#stanford_only_access?} instead.
      # @!method stanford_viewable?
      #   @deprecated Use {#access} and {ObjectAccess#stanford_viewable?} instead.
      # @!method stanford_downloadable?
      #   @deprecated Use {#access} and {ObjectAccess#stanford_downloadable?} instead.
      # @!method stanford_access?
      #   @deprecated Use {#access} and {ObjectAccess#stanford_access?} instead.
      # @!method dark_access?
      #   @deprecated Use {#access} and {ObjectAccess#dark_access?} instead.
      # @!method location_only_viewable?
      #   @deprecated Use {#access} and {ObjectAccess#location_only_viewable?} instead.
      # @!method location_only_downloadable?
      #   @deprecated Use {#access} and {ObjectAccess#location_only_downloadable?} instead.
      # @!method location_only_access?
      #   @deprecated Use {#access} and {ObjectAccess#location_only_access?} instead.
      # @!method viewable_at_location?(location)
      #   @deprecated Use {#access} and {ObjectAccess#viewable_at_location?} instead.
      # @!method citation_only_access?
      #   @deprecated Use {#access} and {ObjectAccess#citation_only_access?} instead.
      # @!method embargo_release_date
      #   @deprecated Use {#access} and {ObjectAccess#embargo_release_date} instead.
      # @!method embargoed?
      #   @deprecated Use {#access} and {ObjectAccess#embargoed?} instead.
      delegate :location_label, :viewable?,
        :world_viewable?, :world_downloadable?, :world_access?,
        :stanford_only_viewable?, :stanford_only_downloadable?, :stanford_only_access?,
        :stanford_viewable?, :stanford_downloadable?, :stanford_access?,
        :dark_access?, :location_only_viewable?, :location_only_downloadable?, :location_only_access?,
        :viewable_at_location?, :citation_only_access?, :embargo_release_date, :embargoed?,
        to: :access
    end
  end
end
