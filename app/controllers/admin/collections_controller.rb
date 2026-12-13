# A group's set name, source and ages. Its slug and letter are fixed: links and seeds depend on them.
class Admin::CollectionsController < Admin::BaseController
  before_action :set_collection

  def edit
  end

  def update
    if @collection.update(collection_params)
      redirect_to admin_routines_path, notice: t("admin.collections.saved", name: @collection.name_zh)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_collection
    @collection = Collection.find(params[:id])
  end

  def collection_params
    params.expect(collection: %i[name_en name_id source ages])
  end
end
