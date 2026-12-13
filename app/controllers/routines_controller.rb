class RoutinesController < ApplicationController
  allow_unauthenticated_access
  before_action :set_routine, only: %i[show movements]

  # The library of one group (/junior-c). The home page opens the group the visitor last chose or
  # studied, so a Junior C learner lands on Junior C. Search covers every group.
  def index
    @collections = Collection.ordered.to_a
    @collection = library_collection
    cookies.permanent[:group] = @collection.slug if params[:collection_id]
    @routines = @collection ? @collection.routines.includes(:movements).group_by(&:style) : {}
    @query = params[:q].to_s.strip
    @results = MovementSearch.new(@query).results if @query.present?
  end

  # Learn tab: video, carpet path and movement list in sync. ?m=12 opens movement 12.
  def show
    @movements = @routine.movements.to_a
    @selected = @movements.find { |m| m.number == params[:m].to_i }
    @revision_counts = Revision.published.where(movement: @movements).group(:movement_id).count
    @can_edit = authenticated? && Current.user.can_contribute?
  end

  # Movements tab (动作名称): the full list by section, each linking into Learn
  def movements
    @movements = @routine.movements.to_a
  end

  private

  # nil only before the seeds have run
  def library_collection
    if params[:collection_id]
      @collections.find { |c| c.slug == params[:collection_id] } || raise(ActiveRecord::RecordNotFound)
    else
      @collections.find { |c| c.slug == cookies[:group] } || @collections.first
    end
  end

  # Opening a routine also makes its group the one the library opens on
  def set_routine
    @routine = Collection.find_by!(slug: params[:collection_id]).routines.published.find_by!(slug: params[:id])
    cookies.permanent[:group] = @routine.collection.slug
  end
end
