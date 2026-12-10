module CocinaDisplay
  # Access rights for an object, and the decisions they lead to for a requester.
  # @note Individual files may have differing rights; see {Structural::File#access}.
  # @note Collections have no download rights, so {#download} is always nil for them.
  # @example
  #  access = record.access
  #  access.viewable_by?(CocinaDisplay::Requester.stanford) #=> true
  #  access.embargoed? #=> false
  class ObjectAccess < AccessRights
    # Is it both viewable and downloadable by anyone?
    # @note Collections have no download rights, so only view rights are considered.
    # @return [Boolean]
    def world_access?
      return world_viewable? if download.nil?

      super
    end

    # Is it both viewable and downloadable by Stanford affiliates?
    # @note Collections have no download rights, so only view rights are considered.
    # @return [Boolean]
    def stanford_access?
      return stanford_viewable? if download.nil?

      super
    end

    # The date the object's embargo is lifted, if it has one.
    # @return [Date, nil]
    def embargo_release_date
      release_date = cocina.dig("embargo", "releaseDate")
      Date.parse(release_date) if release_date
    end

    # Is the object under an embargo that has not yet been lifted?
    # @return [Boolean]
    def embargoed?
      embargo_release_date.present? && embargo_release_date.future?
    end
  end
end
